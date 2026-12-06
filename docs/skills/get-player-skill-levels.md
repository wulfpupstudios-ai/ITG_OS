# Get Player Skill Levels

Run the [local inventory exporter](../../README.md#inspect-this-installation) for per-profile estimates by mode and step type, current chart meters, and evidence counts. See [the play-data context](../context/play-data.md) for the calculation and limitations.

For the mapped-name PowerShell helper, copy `config/profile-common-name-map.json` to `config/local.profile-common-name-map.json` and add the intended display-name mappings. Pass the active roots using `-SongRoot` if the game uses additional folders. The helper reads Standard-mode scores only and reports unmapped names separately.
