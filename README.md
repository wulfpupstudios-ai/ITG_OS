# ITG_OS

ITG_OS documents and supports the Windows ITGmania installation on this machine. It includes a local arcade dashboard, song and chart inventory, player-level analysis, and reusable maintenance workflows.

## Inspect this installation

From the repository root, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Export-ITGInventory.ps1
```

The command reads the installed game, its per-user settings, configured song roots, simfiles, and local profile statistics. The populated inventory is written to `out/inventory.local.json`. See [the machine context](docs/context/machine.md), [library and chart fields](docs/context/itgmania.md), and [player evidence and preference fields](docs/context/play-data.md).

The public repository starts with [an empty inventory](config/inventory.template.json), [an empty alias map](config/profile-common-name-map.json), and empty artwork queues. The generated inventory and machine-specific overrides are local files. The export leaves the game and its saves untouched.

## Operate the installation

- [Start the local dashboard](dashboard/README.md).
- [Browse maintenance tools](docs/skills/README.md) and [scheduled-task setup](docs/scheduled-tasks/README.md).
- [Install a pack](docs/runbooks/song-pack-install.md) or [review backup health](docs/runbooks/backup-health.md).
- [Record a verified finding](memory/README.md) or [propose a change](future-work/README.md).
