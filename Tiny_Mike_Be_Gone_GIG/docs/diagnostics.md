# Diagnostic test 0.3.0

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
