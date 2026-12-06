# ITGmania library

The inventory scans the installation's `Songs` folder, the per-user `Songs` folder, and additional song roots configured in `Preferences.ini`. To inspect another root, provide `-AdditionalSongRoots` to the inventory script. Missing roots are listed in the output.

Each pack records its root, name, and count of song folders containing a simfile. Each song records its folder, simfile title, subtitle, artist, and file names. Charts record step type, difficulty, numeric meter, and description where present. The catalog reads SSC, SM, and legacy DWI, in that order, so a release in multiple formats contributes a single chart list.

This is an inventory of files on disk. The in-game wheel also reflects game settings and current cache state. Regenerate the [local inventory](../../README.md#inspect-this-installation) after changing packs or charts.
