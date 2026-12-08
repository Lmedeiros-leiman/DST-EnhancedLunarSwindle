# Enhanced Lunar Swindle: spec

## Why

Wortox's two affinities pay the same cost per trigger: one free Soul Hop from a Soul Echo (`TryToPortalHop(1, false)`), so at most one per hop, or two with Reverberation. They pay out very differently:

- **Shadow Harvester** splashes each Shadow Reaper hit to every enemy within 2.5 of the target (`voidcloth_scythe.lua`). Weapon AOE stands in for skill points Wortox would otherwise spend on Soul Pierce or Soul Decoys.
- **Lunar Swindler** blocks one incoming hit while wearing a Brightshade Helm or Armor (`SetupLunarResists` in `skilltree_wortox.lua`). Wortox can already teleport out of hits, so it replaces nothing.

This mod gives Lunar a payoff for the same cost and leaves Shadow alone.

## Lunar burst (v0.1)

Every hit Lunar Swindler blocks releases a burst around Wortox.

| | Value | Why |
|---|---|---|
| Trigger | The `damageresisted` event on `armor_lunarplant` or `lunarplanthat`, pushed after each vanilla block | The cost, the gear requirement and the once-per-hit limit stay vanilla (the inventory stops at the first item that resists) |
| Area | Radius 3 around Wortox | Shadow centers on its target; here the enemies come to Wortox |
| Damage | 51 planar to each target (`wilson_attack * 1.5`, like Soul Decoy III's explosion), times Wortox's damage type bonus (Lunar Swindler's 1.1× vs shadow aligned) | Fires only when an enemy chooses to hit him, so a little above a Shadow Reaper splash (about 38 physical + 18 planar) |
| Soul scaling | With Covetous Collector (`wortox_souljar_3`): times up to 1.25× at 100 held souls, jars included, linear below that (63.75 at 100 souls). The same rule and tuning values vanilla uses for Soul Pierce and Soul Decoy thorns and explosion | The burst is soul damage like the Decoy III explosion it matches, and it gives Lunar a reason to take the Soul Jar branch |
| Targets | Shadow's splash rules: `_combat`, not `INLIMBO`, `playerghost`, `FX`, `NOCLICK`, `DECOR`, `notarget`, `companion`, `decoy`; also not `player` or `wall` unless PvP is on; never allies or dead targets | Same behavior as Shadow, including nearby neutral mobs |
| Non-combat blocks | The burst fires on them too (quake and hail debris, cave-ins, traps, rock trees: Klei's `LunarResists`) | It costs the same echo, and filtering needs a copy of Klei's list. Like any burst, it can hit neutral mobs standing next to Wortox |
| Lines | Only on a blocked hit whose burst hits something (never when a Soul Echo simply runs out): 10% chance, at most once per 60 s, Wortox says one of five rhymes | Flavor without spam: each block needs a Soul Hop's echo, so even hopping nonstop in a fight he speaks at most once a minute, usually less |
| Skill text | Vanilla's Lunar Swindler description plus "and burst out at close enemies", phrased like Shadow Harvester's, with no numbers | Patched on the skill definition after the game starts, so translations of other skills stay intact |

### Options

| Option | Values | Default |
|---|---|---|
| `lunar_burst` | on / off (off: no burst, burst lines or description change; the Shadow Harvester lines have their own option) | on |
| `lunar_burst_damage` | 34 / 51 / 68 (1×, 1.5×, 2× `wilson_attack`) | 51 |
| `lunar_burst_souls` | on / off (off: flat burst damage) | on |
| `lunar_burst_quips` | on / off | on |
| `scythe_wortox_lines` | on / off | on |

### Languages

English, Portuguese (`pt`), Spanish (`es`, also used for Latin American `mex`), Simplified Chinese (`zh`, also `zhr`), Traditional Chinese (`zht`) and Russian (`ru`). Other locales get English. The descriptions start from Klei's own translation of the vanilla text. The description and the Shadow Reaper's lines follow the client's language. Wortox's lines are spoken by the server, so they follow the server's language, like vanilla character speech.

## Lines on Shadow Harvester

The Lunar side speaks when a block bursts; the Shadow side gets the same. When Shadow Harvester spends a Soul Echo on a Shadow Reaper splash, with the same 10% chance and 60 s cooldown as the burst lines, one of five lines is said: three by Wortox, two by the scythe (which already talks to a shadow-aligned wielder in vanilla). The scythe speaks through vanilla's `SayRandomLine`, so its next idle line is pushed back 30 s. Vanilla's idle and harvest lines are unchanged. Wortox's rhymes follow the server's language, the scythe's the client's.

The scythe networks only a list and line number, and each client looks the text up in its own `STRINGS.VOIDCLOTH_SCYTHE_TALK`, so the mod adds the list on the server and every client before prefabs load, with the same number of lines in each language.

## Later (off by default when they come)

- **Soul Compression:** Soul Jars hold 80 souls and add +10 to the soul cap with Overflowing Greed.
- **Soul refund on block:** needs a cap first: with Reverberation, one hop (1 soul) gives two echoes, so two blocked hits would refund 2 souls and farm them off weak mobs.

## Links

None. The mod depends only on the vanilla game.

## Tests

`lua5.1 tests/run.lua` runs the burst and `modmain.lua` against stubs of the game pieces they touch: range, target rules with and without PvP, the damage type bonus, soul scaling with Covetous Collector, the quip chance and cooldown, the Shadow Harvester lines (who speaks, chance, cooldown), both Brightshade items, every option, equal line counts per language, and the description in English, Portuguese and an unknown locale.

## Releases

- `version` in `modinfo.lua` is the only version. Bump it before every upload, test uploads included.
- `workshop.ids` holds the `test` and `live` Workshop item ids.
- `tools/pack.sh` builds `build/enhanced-lunar-swindle/` from a clean, tested tree. After uploading it, `tools/pack.sh --record test|live` adds the upload to `releases.txt`; a live record also tags the commit `v<version>`.
- `releases.txt` lists every upload, newest last; the newest line per channel is what that item has.
- `tools/status.sh` checks the ledger against Steam (`GetPublishedFileDetails`): it flags an upload newer than its record, and shipped files changed without a version bump.
