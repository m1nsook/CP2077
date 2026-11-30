# Diagnostic test 0.4.0

The initial coordinate survey is complete; see [world findings](world-findings.md). You do not need to repeat manual coordinate measurements.

## Install

Disable the original Tiny Mike Be Gone. Use a manual backup and a disposable test save; don't overwrite your normal save. Install CET and Codeware. Copy the folder `dev/bin` from this project into the game root so the file is at `bin/x64/plugins/cyber_engine_tweaks/mods/TinyMikeGigProbe/init.lua`. Restart the game. This probe does not modify quest facts or destroy vanilla NPCs. No map tools required.

## Run

In CET console, before talking to Mike:

```lua
GetMod("TinyMikeGigProbe").start()
GetMod("TinyMikeGigProbe").mark("BEFORE_DIALOGUE")
```

Talk normally, selecting each available original dialogue option and allowing spoken lines to finish. The probe now attempts to decode dialogue hub titles, choices, active hub IDs, selected indexes and ChoiceApply button presses. These are candidates, not proof of scene completion. If a method fails, send the error too. Then:

```lua
GetMod("TinyMikeGigProbe").mark("AFTER_DIALOGUE")
```

Walk out through the main entrance, then return normally. The probe should log `DOOR candidate INSIDE -> OUTSIDE` and the reverse. Also approach the door and back away without crossing, if convenient. No extra console commands at the door are necessary.

When finished:

```lua
GetMod("TinyMikeGigProbe").stop()
```

The two default fact names are candidates only; zero is not proof of an incomplete gig. If possible run [Fact Finder](https://www.nexusmods.com/cyberpunk2077/mods/12735) simultaneously to discover additional facts. The probe can monitor a discovered name using `GetMod("TinyMikeGigProbe").watchFact("actual_fact_name")`. Dialogue UI updates are clues only. Send the TinyMikeGigProbe log (in its CET mod folder if generated) or matching console lines and any Fact Finder output.

## Optional physical spawn test — separate disposable save

Find a vanilla uncollected physical shard, aim directly at it and run:

```lua
GetMod("TinyMikeGigProbe").inspect()
GetMod("TinyMikeGigProbe").captureShard()
```

If no target or no ShardCaseContainer is reported, stop and send the log; this targeting approach might not resolve shard containers. Do not guess asset paths. If captured, go to a clear space, mark the position, then call `GetMod("TinyMikeGigProbe").spawn(x,y,z)` with explicit coordinates within 8m of V (not inside V or the floor). Close CET, look for the case, then run:

```lua
GetMod("TinyMikeGigProbe").status()
GetMod("TinyMikeGigProbe").cleanup()
```

Report whether the case is visible and whether it has a loot prompt. Do not collect an unidentified test shard or save during the test. The probe intentionally does not write itemTDBID, since vanilla shard initialization normally uses world instance data. A visible case alone is not proof of a functioning shard. Cleanup removes only the probe's managed entity. Reload the backup if cleanup fails. Remove the TinyMikeGigProbe folder after testing.

No CI/release workflow added: this is a runtime diagnostic and no compiled game assets are shipped.

## Direct template test (completed saves)

The previous dialogue and main-door tests succeeded. Do not repeat them.

1. In WolvenKit Asset Browser search `shard_case_container.ent`. Copy the exact depot path(s) only. No project extraction, map view, or World Builder. If multiple matches, report all before selecting.
2. Reload the updated CET probe. On a disposable save, next to Mike's table, set the exact copied path (Lua long brackets preserve backslashes):

```lua
GetMod("TinyMikeGigProbe").setShardTemplate([[PASTE_EXACT_DEPOT_PATH]])
```

3. Test the provisional table collision origin plus 0.05m vertically:

```lua
GetMod("TinyMikeGigProbe").spawn(-1436.674,1015.674,17.545)
```

4. Close CET, check whether a case exists and where it appears, then:

```lua
GetMod("TinyMikeGigProbe").status()
GetMod("TinyMikeGigProbe").cleanup()
```

Report status and visibility/loot prompt even if there is no interaction. Do not collect or save. This only tests a nonpersistent template, not custom contents. String-to-ResRef conversion and instance initialization remain runtime tests. The height is a provisional coordinate, not verified tabletop height. If anything errors, send the error and reload the backup save; do not modify vanilla assets.
