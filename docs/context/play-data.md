# Player profiles and play evidence

The [inventory exporter](../../README.md#inspect-this-installation) reads the local ITGmania profiles and retained song high scores. It summarizes each profile by game mode and chart step type, including Standard, Casual, or ECFA when those stats exist. Profile labels and play summaries are written to `out/inventory.local.json`.

The default level estimate uses the 90 days ending at each profile's latest saved play. The stretch level is the highest chart meter with at least two recorded, non-disqualified clears for that mode and style. A chart meter is counted when the current pack, song, step type, and difficulty identify a single meter. Unknown levels remain empty. These summaries describe saved high scores and available charts. They cannot establish total play time, current ability, or favorite songs.

The checked-in alias map is empty. For the player-level helper, optionally copy it to `config/local.profile-common-name-map.json` and add aliases that should be grouped under each chosen label. Record [confirmed musical preferences](family-music-taste.md) separately.
