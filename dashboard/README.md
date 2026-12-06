# ITG_OS Arcade Console

Start the dashboard from the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File dashboard/Start-ThraxDashboard.ps1
```

Open `http://127.0.0.1:8765/`. The dashboard indexes playable audio from the installation's primary Songs folder. The Sessions page reads retained standard-mode score records from the local profiles. It groups records with up to two hours between plays, displays two groups per profile, and shows up to three scores per group. These are estimates based on retained scores. See [the inventory](../docs/context/play-data.md) for per-mode and per-style levels.

The dashboard stages requests for review and keeps its schedules and runtime records in ignored files. Private LAN access requires `-AllowLan`, an explicit private IPv4 address, and a random access token of at least 32 characters. Keep household data on a trusted network.

Run `dashboard/Test-ThraxDashboard.ps1` to validate the capability catalog and routes.
