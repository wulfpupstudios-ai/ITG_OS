# Manage StepManiaX Animations

The [skill](../../.agents/skills/manage-smx-animations/SKILL.md) manages the two LED GIF slots and the selected playback mode. For solid press colors and underglow, use [Set StepManiaX Colors](set-smx-colors.md).

## Dependencies and migration

Copy the skill directory, including `assets/`, onto a host with the manufacturer's SMXConfig, computer-use access, and a connected pad. Install Python 3 and Pillow for the offline helper. Discover the utility, firmware capability, selected pad, and LED layout on the destination host. The app workflow was verified with SMXConfig `2020-04-03-01` on a Gen4 pad. [Official Gen4 stage manual](https://www.stepmaniax.com/docs/Stage%20-%20Gen4%2B%20Manual.pdf#page=6)

The legacy app saves imported files to `%APPDATA%\StepManiaX\Animations\Pad1` or `Pad2` as `released.gif` and `pressed.gif`. A hardware idle loop may have no local copy. The app's factory resource can differ from the animation already on a pad. Keep local copies of any existing files and settings exports. Use the manufacturer's supported workflow for the installed app version. [Legacy settings and animation source](https://github.com/steprevolution/stepmaniax-sdk/blob/2020-04-03-01/smx-config/Helpers.cs)

## Presets and helper

- `assets/blue-idle-pink-arrows.gif` is a reusable dark-blue idle loop with pink moving highlights on the four arrow panels. `assets/all-blue-idle.gif` is the matching rollback preset. Each uses 24 frames at `23×24` and totals 1,580 ms in the GIF. The files contain LED values and timing only.
- The small raster maps LEDs directly. In 25-LED mode, each panel uses a staggered grid in a 7×7 region with an 8-pixel panel stride. The 16-LED layout uses a 4×4 region and a 5-pixel stride. The bottom-left pixel is the hardware loop marker, separate from panel pixels. [Legacy LED mapping and timing source](https://github.com/steprevolution/stepmaniax-sdk/blob/2020-04-03-01/sdk/Windows/SMXPanelAnimation.cpp)

```powershell
$skill = '.agents/skills/manage-smx-animations'
$helper = "$skill/scripts/smx_animation.py"
python $helper validate "$skill/assets/blue-idle-pink-arrows.gif"
python $helper recolor "$skill/assets/all-blue-idle.gif" .tmp/idle-accent.gif --panel up --panel left --panel right --panel down --accent '#CD2370'
python "$skill/scripts/smx_starburst.py" .tmp/starbursts.gif --preview .tmp/starbursts-preview.gif
```

### Centered starbursts

The owner tested and approved a radial pulse after moving arrow highlights appeared as off-center blobs on the physical pad. The generator starts at the exact center LED of each 25-LED panel, expands through concentric rings, then fades at the outer LEDs. A dark-blue base stays visible throughout. Pink highlights distinguish Up, Down, Left, and Right, and the other five panels pulse blue. The generated device GIF and enlarged preview are separate files. Both use the same decoded 1,580 ms timeline, even if identical frames combine during GIF encoding.

Pass `--base`, `--pulse`, and `--accent` as `'#RRGGBB'` to change the palette. Repeat `--accent-panel` for a different panel group, using names such as `up-left` or `center`. The default creates the bundled example pattern without the source video or an existing GIF. For a new effect, check the preview for a distinct center, visible outward movement, and a clean fade into the next loop. The starburst generator never touches hardware or changes press feedback.

## Safety and verification

Review the preview at integer scale and record the candidate hash before upload. Keep a byte-for-byte backup of available pad GIFs under an ignored directory. Check the other slot as well, since legacy firmware uploads can send both loaded animations. When an on-pad original cannot be recovered, get the owner's authorization to replace it before that upload.

During installation, wait for the device upload to finish. Match the saved GIF hash and verify the final mode. Gen4 can use the idle animation with solid press feedback in Panel Colors mode. A pressed GIF requires GIF mode. Distinguish the saved file and completed upload from the owner's physical view of the pad. Restore by loading the backup into the same slot and verifying the prior mode.
