# ITG_OS operating contract

ITG_OS manages this Windows ITGmania installation. Start with `memory/FACTS.md`, `memory/DECISIONS.md`, `memory/PREFERENCES.md`, and the relevant machine context or runbook. Check live state before relying on a snapshot and date observations.

- Treat the game, saves, installed songs, and private inventory as host data. Keep credentials, private paths, player details, artwork decisions, and raw play records in ignored local files.
- Keep inspection read-only. For requested live changes, identify the target, avoid changes while ITGmania is writing it, keep recoverable state, and verify the result.
- Keep controller, backup, and scheduling details scoped to the current device and operator-selected services. Configure a destination explicitly before sending backups or profile data.
- Stage and validate requested song archives before installation. Use an approved song root and preserve existing files.
- Update the relevant guides and indexes when changing a skill or scheduled workflow. Record durable non-sensitive facts and decisions in memory.
