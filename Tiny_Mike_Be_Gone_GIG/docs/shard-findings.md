# Shard runtime test findings

Confirmed by the author's CET logs on game 2.50 with Codeware:
- Exact resource: base/gameplay/loot/shard_cases/shard_case_container.ent
- Dynamic entity registers and spawns; correct world transform. Default itemTDBID zero.
- No mesh, loot prompt or marker visible at Z 17.545, 18.0, 18.5 or 20.5. Stop height trials.
- Probe 0.5.0: before empty=true, logic=true, loot initialized=true, shardMesh=nil.
- Assigning Items.generic_silly_crime_novel_shard succeeded; transaction quantity=1.
- EvaluateLootQuality=false; after empty=true, logic=true, loot initialized=true, HUD eligibility=true, IsShardRead=true.
- RefereshInteraction is a void function; the reported tostring error was the probe logger, not proof of failure of the engine call. Corrected in 0.5.1.

The vanilla test item is reported as already read on the author's 100% save; this confounds the test. The mesh was nil before assigning the record. It is not yet established whether the absence of an explicit appearance, the component lifecycle, missing authored instance data, read-state filtering, or a combination explains invisibility. Don't force mesh visibility, reset journal state, or manually re-run lifecycle callbacks on vanilla objects. Need a new unique journal entry to eliminate read-state ambiguity.

Next: inspect only the exact vanilla entity template (CR2W JSON export of the single .ent), its appearance names, default appearance, components and referenced appearance assets. No world sector extraction or 3D rendering. Then construct a small standalone asset/instance with a unique readable record and journal entry before the next physical test. If pre-initialized dynamic entities are unsupported, use a mod-owned single-node sector generated offline, with verified quest-gated enablement; no vanilla sector modifications. Reference: https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/quest/creating-custom-shards

No build triggered; runtime proof still pending.
