# Add Song

Use this tool for an explicitly selected, publisher-sourced single-song archive. Choose an existing pack folder on the active installation.

1. Resolve the publisher archive and verify that it contains one song.
2. Invoke `.agents/skills/add-song/scripts/Install-SingleSong.ps1` with its `-SongRoot` set to the selected pack folder. Follow its staging, validation, and collision checks.
3. Verify the song in ITGmania and refresh the [local inventory](../../README.md#inspect-this-installation).

Use [Add Pack](add-pack.md) for a complete pack.
