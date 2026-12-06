[CmdletBinding()]
param(
    [string]$InstallPath = 'C:\Games\ITGmania',
    [string]$UserDataPath = (Join-Path $env:APPDATA 'ITGmania'),
    [string[]]$AdditionalSongRoots = @(),
    [ValidateRange(1, 3650)][int]$WindowDays = 90,
    [ValidateRange(1, 100)][int]$MinimumClearsAtMeter = 2
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$output = Join-Path $repo 'out'
$encoding = [Text.UTF8Encoding]::new($false)
$strictUtf8 = [Text.UTF8Encoding]::new($false, $true)
$legacyEncoding = [Text.Encoding]::GetEncoding(1252)

function Read-GameText([string]$Path) {
    try { return [IO.File]::ReadAllText($Path, $strictUtf8) }
    catch [Text.DecoderFallbackException] { return [IO.File]::ReadAllText($Path, $legacyEncoding) }
}

function Read-IniValues([string]$Path) {
    $values = @{}
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        foreach ($line in [IO.File]::ReadLines($Path)) {
            if ($line -match '^\s*([^;#\[=][^=]*?)\s*=(.*)$') {
                $values[$Matches[1].Trim()] = $Matches[2].Trim()
            }
        }
    }
    return $values
}

function Get-SimfileTag([string]$Text, [string]$Name) {
    $tag = [regex]::Match($Text, '(?im)^\s*#' + $Name + '\s*:\s*((?:\\.|[^;\\])*)')
    return $tag.Groups[1].Value.Trim()
}

function Read-Charts([string]$Text, [string]$Extension) {
    if ($Extension -ieq '.dwi') {
        $difficulties = @{ BEGINNER='Beginner'; BASIC='Easy'; ANOTHER='Medium'; MANIAC='Hard'; SMANIAC='Challenge' }
        foreach ($chart in [regex]::Matches($Text, '(?im)^\s*#(SINGLE|DOUBLE|COUPLE|SOLO):\s*([^:;]+):\s*(\d{1,4})\s*:')) {
            $label = $chart.Groups[2].Value.Trim()
            $difficulty = if ($difficulties.ContainsKey($label)) { $difficulties[$label] } else { $label }
            [pscustomobject]@{ style=('dance-' + $chart.Groups[1].Value.ToLowerInvariant()); difficulty=$difficulty; meter=[int]$chart.Groups[3].Value; description='' }
        }
        return
    }
    if ($Extension -ieq '.ssc') {
        foreach ($block in [regex]::Split($Text, '(?im)^\s*#NOTEDATA\s*:[^;]*;') | Select-Object -Skip 1) {
            $style = Get-SimfileTag $block 'STEPSTYPE'
            $difficulty = Get-SimfileTag $block 'DIFFICULTY'
            $meter = Get-SimfileTag $block 'METER'
            if ($style -and $difficulty -and $meter -match '^\d{1,4}$') {
                [pscustomobject]@{ style=$style; difficulty=$difficulty; meter=[int]$meter; description=(Get-SimfileTag $block 'DESCRIPTION') }
            }
        }
        return
    }
    foreach ($chart in [regex]::Matches($Text, '(?im)^\s*#NOTES\s*:\s*([^:;]*):\s*([^:;]*):\s*([^:;]*):\s*(\d{1,4})\s*:')) {
        [pscustomobject]@{ style=$chart.Groups[1].Value.Trim(); difficulty=$chart.Groups[3].Value.Trim(); meter=[int]$chart.Groups[4].Value; description=$chart.Groups[2].Value.Trim() }
    }
}

$save = Join-Path $UserDataPath 'Save'
$preferences = Read-IniValues (Join-Path $save 'Preferences.ini')
$candidates = @((Join-Path $InstallPath 'Songs'), (Join-Path $UserDataPath 'Songs')) + $AdditionalSongRoots
foreach ($key in 'AdditionalSongFoldersReadOnly', 'AdditionalSongFoldersWritable', 'AdditionalSongFolders') {
    $candidates += @(([string]$preferences[$key] -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}
$roots = @($candidates | ForEach-Object {
    if (-not [IO.Path]::IsPathRooted($_)) { Join-Path $InstallPath $_ } else { $_ }
} | ForEach-Object { [IO.Path]::GetFullPath($_).TrimEnd('\') } | Select-Object -Unique)
$missingRoots = @($roots | Where-Object { -not (Test-Path -LiteralPath $_ -PathType Container) })
$roots = @($roots | Where-Object { $_ -notin $missingRoots })
if (-not $roots.Count) { throw 'No ITGmania song roots were found. Check InstallPath and UserDataPath.' }

$metersByChart = @{}
$packs = @(foreach ($root in $roots) {
    foreach ($packDir in Get-ChildItem -LiteralPath $root -Directory | Sort-Object Name) {
        $songs = @(foreach ($songDir in Get-ChildItem -LiteralPath $packDir.FullName -Directory | Sort-Object Name) {
            $simfiles = @(Get-ChildItem -LiteralPath $songDir.FullName -File | Where-Object Extension -in '.ssc','.sm','.dwi' | Sort-Object @{Expression='Extension';Descending=$true},Name)
            if (-not $simfiles.Count) { continue }
            $primary = $simfiles[0]
            $text = Read-GameText $primary.FullName
            $charts = @(Read-Charts $text $primary.Extension)
            if (-not $charts.Count) {
                foreach ($alternative in $simfiles | Select-Object -Skip 1) {
                    $candidate = Read-GameText $alternative.FullName
                    $charts = @(Read-Charts $candidate $alternative.Extension)
                    if ($charts.Count) { $primary = $alternative; $text = $candidate; break }
                }
            }
            $title = Get-SimfileTag $text 'TITLE'
            foreach ($chart in $charts) {
                $chartKey = '{0}/{1}/{2}/{3}' -f $packDir.Name, $songDir.Name, $chart.style, $chart.difficulty
                if (-not $metersByChart.ContainsKey($chartKey)) {
                    $metersByChart[$chartKey] = [Collections.Generic.HashSet[int]]::new()
                }
                [void]$metersByChart[$chartKey].Add($chart.meter)
            }
            [ordered]@{
                folder=$songDir.Name
                title=if ($title) { $title } else { $songDir.Name }
                subtitle=(Get-SimfileTag $text 'SUBTITLE')
                artist=(Get-SimfileTag $text 'ARTIST')
                primarySimfile=$primary.Name
                simfiles=@($simfiles.Name)
                charts=$charts
            }
        })
        if ($songs.Count) {
            [ordered]@{ name=$packDir.Name; root=$root; songCount=$songs.Count; songs=$songs }
        }
    }
})

$profileRoot = Join-Path $save 'LocalProfiles'
if (-not (Test-Path -LiteralPath $profileRoot -PathType Container)) {
    throw 'LocalProfiles is unavailable. Check UserDataPath.'
}
$profiles = @(foreach ($profile in Get-ChildItem -LiteralPath $profileRoot -Directory | Sort-Object Name) {
    $editable = Read-IniValues (Join-Path $profile.FullName 'Editable.ini')
    $displayName = [string]$editable['DisplayName']
    $records = [Collections.Generic.List[object]]::new()
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $statsFiles = @(Get-ChildItem -LiteralPath $profile.FullName -File -Filter '*Stats.xml' | Sort-Object Name -Descending)
    foreach ($statsFile in $statsFiles) {
        $mode = if ($statsFile.Name -ieq 'Stats.xml') { 'Standard' } else { $statsFile.Name -replace '-Stats\.xml$','' }
        $xml = [xml]::new()
        $xml.XmlResolver = $null
        try { $xml.LoadXml((Read-GameText $statsFile.FullName)) } catch [Xml.XmlException] {
            throw "A local $mode stats file is malformed. Restore it before regenerating the inventory."
        }
        if (-not $displayName) {
            $nameNode = $xml.SelectSingleNode('/Stats/GeneralData/DisplayName')
            if ($nameNode) { $displayName = $nameNode.InnerText.Trim() }
        }
        foreach ($score in $xml.SelectNodes('/Stats/SongScores/Song/Steps/HighScoreList/HighScore')) {
            $playedAt = [datetime]::MinValue
            if (-not [datetime]::TryParseExact([string]$score.DateTime, 'yyyy-MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$playedAt)) { continue }
            $steps = $score.ParentNode.ParentNode
            $song = $steps.ParentNode
            $style = $steps.GetAttribute('StepsType')
            $difficulty = $steps.GetAttribute('Difficulty')
            if (-not $style) { continue }
            $parts = @(($song.GetAttribute('Dir') -split '[\\/]') | Where-Object { $_ })
            $meters = @()
            if ($parts.Count -ge 2) {
                $chartKey = '{0}/{1}/{2}/{3}' -f $parts[-2], $parts[-1], $style, $difficulty
                $meters = @($metersByChart[$chartKey] | Where-Object { $null -ne $_ })
            }
            $recordKey = '{0:o}|{1}|{2}|{3}|{4}|{5}' -f $playedAt, $mode, $song.GetAttribute('Dir'), $style, $difficulty, $score.PercentDP
            if (-not $seen.Add($recordKey)) { continue }
            $records.Add([pscustomobject]@{
                date=$playedAt; style=$style; mode=$mode
                meter=if ($meters.Count -eq 1) { $meters[0] } else { $null }
                clear=([string]$score.Disqualified -notin '1','true' -and [string]$score.Grade -match '^Tier\d+$')
            })
        }
    }
    $latest = $records | Sort-Object date -Descending | Select-Object -First 1
    $start = if ($latest) { $latest.date.AddDays(-$WindowDays) }
    $styles = @(foreach ($group in $records | Group-Object -Property mode,style | Sort-Object Name) {
        $window = @($group.Group | Where-Object { $_.date -ge $start })
        $clears = @($window | Where-Object clear)
        $resolved = @($clears | Where-Object { $null -ne $_.meter })
        $levels = @($resolved | Group-Object meter | ForEach-Object {
            [pscustomobject]@{ meter=[int]$_.Name; clears=$_.Count }
        } | Sort-Object meter -Descending)
        $stretch = $levels | Where-Object { $_.clears -ge $MinimumClearsAtMeter } | Select-Object -First 1
        [ordered]@{
            mode=$group.Group[0].mode; style=$group.Group[0].style
            recordedScores=$group.Count; windowScores=$window.Count
            unresolvedClears=($clears.Count - $resolved.Count); clearsByMeter=$levels
            stretchLevel=if ($stretch) { $stretch.meter } else { $null }
            supportingClears=if ($stretch) { $stretch.clears } else { 0 }
        }
    })
    [ordered]@{
        displayName=if ($displayName) { $displayName } else { 'Unnamed profile' }
        latestRecordedPlay=if ($latest) { $latest.date.ToString('s') } else { $null }
        windowStart=if ($start) { $start.ToString('s') } else { $null }
        styles=$styles
        musicPreferences=@()
    }
})

$exe = Get-Item -LiteralPath (Join-Path $InstallPath 'Program\ITGmania.exe') -ErrorAction SilentlyContinue
$version = if ($exe) { $exe.VersionInfo.ProductVersion }
$cpu = Get-ItemPropertyValue -LiteralPath 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0' -Name ProcessorNameString -ErrorAction SilentlyContinue
$songCount = ($packs | ForEach-Object { $_.songCount } | Measure-Object -Sum).Sum
$chartCount = ($packs | ForEach-Object { foreach ($song in $_.songs) { $song.charts.Count } } | Measure-Object -Sum).Sum
$snapshot = [ordered]@{
    formatVersion=1
    observedAt=[DateTimeOffset]::Now.ToString('o')
    machine=[ordered]@{
        windowsVersion=[Environment]::OSVersion.Version.ToString()
        processor=([string]$cpu).Trim()
        itgmaniaVersion=$version
        installPath=$InstallPath; userDataPath=$UserDataPath
        game=$preferences['CurrentGame']; theme=$preferences['Theme']
        displayWidth=$preferences['DisplayWidth']; displayHeight=$preferences['DisplayHeight']
        windowed=$preferences['Windowed']; songsPerPlay=$preferences['SongsPerPlay']
    }
    library=[ordered]@{
        songRoots=$roots; missingRoots=$missingRoots; packCount=$packs.Count
        songCount=[int]$songCount; chartCount=[int]$chartCount; packs=$packs
    }
    playData=[ordered]@{
        evidenceKind='Retained ITGmania high scores. Dates and styles describe saved scores.'
        windowDays=$WindowDays; minimumClearsAtMeter=$MinimumClearsAtMeter; profiles=$profiles
    }
}

[void](New-Item -ItemType Directory -Path $output -Force)
$destination = Join-Path $output 'inventory.local.json'
$staged = Join-Path $output ('inventory.' + [guid]::NewGuid().ToString('n') + '.tmp')
try {
    [IO.File]::WriteAllText($staged, (ConvertTo-Json -InputObject $snapshot -Depth 12), $encoding)
    if ([IO.File]::Exists($destination)) { [IO.File]::Replace($staged, $destination, [NullString]::Value) }
    else { [IO.File]::Move($staged, $destination) }
} finally {
    if ([IO.File]::Exists($staged)) { [IO.File]::Delete($staged) }
}

[pscustomobject]@{ output=$destination; packs=$packs.Count; songs=[int]$songCount; charts=[int]$chartCount; profiles=$profiles.Count; missingSongRoots=$missingRoots.Count }
