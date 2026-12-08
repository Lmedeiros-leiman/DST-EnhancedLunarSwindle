# Enhanced Lunar Swindle

A Don't Starve Together mod that makes Wortox's Lunar Swindler affinity worth as much as Shadow Harvester.

Shadow Harvester gives Wortox weapon AOE, which stands in for skill points he would otherwise spend on Soul Pierce or Soul Decoys. Lunar Swindler only negates hits, on a character who can already teleport out of them. With this mod, every hit Lunar Swindler blocks releases a lunar burst: 51 planar damage to enemies within range 3. Details and numbers: [SPEC.md](SPEC.md).

Rules: written from scratch (no code copied from other mods), changes vanilla behavior only (no new creatures, items, structures or world-gen), and every change sits behind its own server option.

| To | Run |
|---|---|
| Test | `lua5.1 tests/run.lua` |
| Build an upload | `tools/pack.sh`, upload `build/enhanced-lunar-swindle/` with `preview.png` as the Workshop preview, then `tools/pack.sh --record test` (or `live`) |
| Check uploads against Steam | `tools/status.sh` |
