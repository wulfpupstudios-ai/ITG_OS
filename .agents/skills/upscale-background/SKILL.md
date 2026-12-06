---
name: upscale-background
description: Resolve, assess, faithfully restore, upscale, outpaint, preview, and safely install a static ITGMania or StepMania song background in an explicitly specified folder. Use when asked to repair, regenerate, enlarge, replace, or improve a song background, compare Before and After presentation details, approve a staged result, or process a pack-scoped queue selection. Accept empty BGCHANGES metadata while excluding active changes, missing or conflicting references, video, animation, and unconfirmed legacy artwork.
---

# Restore a static song background

Load `thraxos` and follow its operating contract. Keep preview and installation separate.

## Resolve and assess

1. Select the installed pack and a dedicated local queue file.

2. Run `scripts/Inspect-Background.ps1 -Simfile <path>`. Across all `.sm`/`.ssc` files, require one consistent, explicit, contained `#BACKGROUND` static image; a missing or blank `#BACKGROUND` in any companion simfile fails automatic eligibility. Treat `#BGCHANGES:;` containing only whitespace as empty metadata.
3. Exclude populated or malformed `BGCHANGES`, disagreement, video/unsupported extensions, traversal, undecodable content, and animation. Classify plausible `*-bg`/`background` images behind missing references or implicit `.dwi` content as `review-only`; never select, generate from, or install those candidates without a later owner-confirmed source-resolution workflow.
4. Visually inspect the source. Process broken/tiny, aspect-mismatched, SD-or-smaller, and sub-HD tiers even when the source is otherwise clean. A clean near-16:9 image may be skipped solely for adequate runtime quality only in the `soft-review` tier (at least 1280 x 720); record the factual reason.

## Generate previews

1. Stage outside the live song folder. Target opaque, static 1920 x 1080 output when the verified display target is 1920 × 1080.
2. Default to faithful restoration: preserve subjects, characters, logos, text, composition, palette, and style. Prefer outpainting over stretching for aspect-ratio repair. Prefer deterministic scaling for sound 16:9 art that only lacks resolution.
3. Make at most two faithful AI restoration attempts. After two genuine model failures, offer deterministic fallback only with approval. Do not return an attempt-exhausted fingerprint to `eligible`: keep it `pending` with `pendingAction=awaiting-fallback-approval` so scheduled selection can continue past it. Recoverable forwarding/staging errors do not consume an attempt.
4. Always render `Before`, including failures, and every viable `After` (`After A`, `After B`, etc.). Run `scripts/Get-ImagePresentation.ps1 -Path <image>` and list each image's decoded dimensions and aspect ratio as both reduced `W:H` and decimal `W/H:1` (for example, `640 x 480 — 4:3 (1.3333:1)`). Generate each inline response block with `scripts/Format-BackgroundPreviewMarkdown.ps1 -Label <label> -Path <exact-file>` and use its `Markdown` value verbatim. The formatter emits a forward-slash, percent-encoded Windows inline destination plus a native-file link; never hand-write `![After](<C:\...>)`, because that path can remain clickable while its inline image shows a broken placeholder. If the client still fails to render, revalidate the exact file/hash, make a short-path byte-identical workspace display copy, verify its SHA-256 equals the exact candidate, and render that copy through the formatter or `view_image`; label its presentation separately and keep the exact staged file as the queue binding. Treat this as recoverable response-rendering failure, not a model attempt or queue transition. Bind each installable candidate to its exact file and SHA-256. When exactly one installable candidate is displayed, ask for `Install` and also accept its explicit label such as `Install A`; bare `install` resolves only to that sole task-local candidate. When several candidates are displayed, enumerate and require `Install A`, `Install B`, and so on; bare `install` is ambiguous and must not authorize a write.
5. Make every approval or owner-decision message immediately identifiable. Read canonical metadata from the exact simfile and lead with the full nonblank `#ARTIST — #TITLE`, appending `#SUBTITLE` when present. Include the pack, song folder, quality tier, Before dimensions/aspect ratio, each candidate label with output dimensions/aspect ratio, and other useful nonblank simfile fields such as transliterations, genre, and credit. Never infer missing metadata from artwork or folder names. Carry artist and title into the inbox item title or summary.
6. New owner-supplied source material after a denial authorizes another attempt and may support a from-scratch composition, while preserving recognizable song identity and exact-preview approval.

## Use the durable queue

- Maintain `out/background-upscale-queue.local.json` with `scripts/Update-BackgroundQueue.ps1`.
- Use a distinct queue ledger for every pack. For any non-default pack, pass the exact `-PackPath` and `-QueuePath` to every update, learning, and completion helper call; never repurpose another pack's ledger.
- Queue helpers must read and write the ledger explicitly as UTF-8 without a BOM and serialize every read/modify/write cycle with the per-queue cross-process mutex. Do not use Windows PowerShell's implicit `Get-Content` decoding or direct JSON edits; repeated rewrites can corrupt non-ASCII history, inflate the ledger, or lose a concurrent transition.
- Refresh/select with `-Refresh -SelectNext`. Rank broken/tiny, aspect-mismatched, SD-or-smaller, sub-HD, then soft-review candidates; preserve never-attempted-before-returned and least-recently-attempted rotation within each tier. Stage at most one candidate per scheduled run. Pending and `review-only` records do not block or enter selection.
- Preserve status, attempt history, and decision history when assessment-rule changes alter a fingerprint but the explicit reference, source hash, and simfile hashes are unchanged. Treat genuinely different content as a fresh assessment; preserve installed state when the live source exactly matches its approved preview hash.
- Reserve with `-SetStatus pending -SongPath <path> -Fingerprint <hash>`, then bind `-PreviewPath`.
- When the two-attempt ceiling is exhausted and the next safe action requires owner approval, run `-AwaitOwnerInput -SongPath <path> -Fingerprint <hash> -AttemptOutcome generation-failed -AttemptNote <factual note>`. This atomically retains the candidate as pending, records why it cannot proceed, clears any unusable preview binding, and sets `pendingAction=awaiting-fallback-approval`. Never use `-ReturnToQueue` for this condition: severity-first selection can otherwise reselect it every hour and starve all lower tiers. Resume only in the interactive task after the owner approves fallback or supplies new source material.
- Return ordinary denials, corrections, generation failures, and output errors with `-ReturnToQueue`, `-AttemptOutcome`, and a factual note. Record explicit good-as-is feedback with `-SetStatus skipped` and a `-DecisionNote`; it is terminal only for that fingerprint and needs no preview. Terminal `denied` means only an explicit never-again instruction for that fingerprint. `installed`, `denied`, and `skipped` require `-DecisionNote`.

## Install after approval

1. Install only after the owner approves an exact displayed candidate in the same task. If exactly one installable candidate was displayed and hash-bound, `install` or its explicit label such as `Install A` approves that sole candidate. If several were displayed, require its label (`Install A`, `Install B`, and so on) and reject bare `install`. Never resolve approval from global pending order or an unlabeled artifact. A later explicit labeled choice may override the latest candidate or a prior rejection only after rebinding and rechecking that exact file. Recheck current backup evidence before any live write.
2. Prefer one proof-gated call to `scripts/Complete-ApprovedBackgroundInstall.ps1 -Simfile <path> -SongPath <relative path> -Fingerprint <hash> -Approved -BackupVerified -DecisionNote <owner approval>`. It holds the queue mutex, consumes the exact pending preview/source/simfile hashes, invokes the guarded installer, records the installed proof without shell-quoting the decision, refreshes the fingerprint, and validates one terminal `installed` record.
   For a non-default pack, also pass its exact `-PackPath` and `-QueuePath`.
3. Use `scripts/Install-ApprovedBackground.ps1` only as the lower-level installer. Pass expected preview, live-source, and simfile SHA-256 values. It refuses an open game or hash drift, rechecks immediately before the write, verifies a unique sibling rollback, preserves target encoding, and returns structured hashes plus Before/After dimensions and aspect ratios. A matching opaque 1920 x 1080 preview uses a byte-exact same-format fast path; other formats use deterministic normalization and the completion wrapper binds an exact installed proof copy.
4. Leave ITGMania closed. Never edit simfiles, BGCHANGES, audio, charts, scores, profiles, timestamps, signatures, or GrooveStats data.

## Learn carefully

1. End every preview, failure, skip, denial, and installation interaction with a retrospective over the prompt, artifacts, validation, queue transition, and owner feedback actually received.
2. Retain fingerprint-specific prompts, corrections, hashes, decisions, outcomes, and supplied reasoning in that song's queue history. Promote durable guidance only from explicit owner generalization or repeated evidence.
3. Run `scripts/Record-BackgroundLearning.ps1` exactly once per completed interaction. Record `none` when no lesson exists, `fingerprint` when evidence belongs only to one source, or `reusable` when a general workflow improvement was implemented.
4. For `reusable`, make the smallest justified edit to this skill and its matching `docs/skills/` and `docs/scheduled-tasks/` guides; update the live automation prompt when scheduled behavior changes. Validate the skill, then supply every changed file and the successful validation result to the learning helper. The helper rejects a reusable entry without both.
5. Never invent feedback, generalize one denial, weaken static-only rules, bypass approval, or change the skill merely to claim self-improvement. A `none` retrospective is a valid outcome.

Read `references/background-conventions.md` before choosing crop, outpaint, format, or quality thresholds.

Run `scripts/Test-BackgroundQueue.ps1` after changing discovery, eligibility, state migration, or selection behavior. Run `scripts/Test-BackgroundInstallWorkflow.ps1` after changing presentation reporting, locking, approval resolution, installation, rollback, hash proof, or installed-state migration.
