# In-game findings — first coordinate survey

Author supplied World Inspector screenshots and CET output.

- `Game.GetDynamicEntitySystem():IsReady()` returned true.
- `sts_wat_kab_01_done` returned 0 while Mike was present with Afterlife dialogue available. It is not a verified prerequisite; do not write it or depend on it.
- Character record: `Character.sts_wat_kab_01_tiny_mike`
- Template: `base\\open_world\\street_stories\\watson\\kabuki\\sts_wat_kab_01\\characters\\sts_wat_kab_01_tiny_mike.ent`
- Community ID: `9824584298969207847`; entry `tiny_mike`, phase `default`, debug name `{kab_01_com_tiny_mike}`. The observed NPC entity ID `9003735` is session-specific; never hardcode it.
- Visible choices: Sit, "If you ever need any help, let me kn..." (truncated in screenshot), "How's the arm?"

## Survey

| Reference | X | Y | Z |
| --- | ---: | ---: | ---: |
| Tiny Mike | -1436.340 | 1014.117 | 16.550 |
| V at table | -1437.6708984375 | 1013.2778930664 | 16.5 |
| Table collision node | -1436.674 | 1015.674 | 17.495 |
| Main door | -1458.489 | 1025.615 | 16.896 |
| V inside | -1458.5711669922 | 1024.4254150391 | 16.635955810547 |
| V outside | -1458.1998291016 | 1028.5324707031 | 16.825035095215 |
| Bar right door | -1455.859 | 1004.718 | 16.553 |

Main door: node/entity ID `14258415450983740328`, reference suffix `#q103_dvc_door_afterlife_main`, record `Devices.Door`, template `base\\gameplay\\devices\\doors\\final\\double_door.ent`.

Bar right door: node/entity ID `6866784829508250178`, reference suffix `#q103_dvc_door_afterlife_bar_right`. Do not assume it exits the club.

The table outline is a worldCookedCollisionNode. Its node origin is not a confirmed surface coordinate. Test placement visually before committing to a shard transform. No sector extraction needed.

## Probe 0.2.0

A local doorway projection uses the main door origin and normalized inside-to-outside sample direction. It samples at roughly 10 Hz while armed, checks a small corridor, applies a 0.5m deadband and rejects large position jumps. Logs candidate crossings only; no quest progression is triggered. Corridor extents are provisional; test normal exit, reentry, approaching and backing away. Other exits and save/load behavior still need research. The quest should not rely on door opening alone.
