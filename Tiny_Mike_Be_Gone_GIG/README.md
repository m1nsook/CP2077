# Tiny Mike Be Gone (GIG)

Standalone narrative gig for Cyberpunk 2077 2.50. Development only: no playable gig or release package yet. The original Tiny Mike Be Gone remains unchanged and is incompatible with the intended gig.

## Design

After Concrete Cage Trap, V speaks to Tiny Mike in the Afterlife using the original dialogue. Once the relevant conversation is complete and V leaves the club, Mike departs. Returning later reveals a collectible farewell shard (working title: One Last Drink; Seattle is the proposed destination). The native journal should track the objectives. No map/sector extraction, no voice replacement, no M1 Arc. CET is for diagnostics only, not a planned runtime requirement.

The departure delay is undecided. Preserve optional Big Pete dialogue where practical. Do not treat proximity, a dialogue UI event, or a guessed vanilla fact as proof of completion. Use a confirmed scene/fact condition and an actual exit boundary. Existing saves that already finished the dialogue require a verified migration strategy. Never destroy the gig NPC or a copy outside the confirmed Afterlife seat.

## Development

- [Diagnostic test](docs/diagnostics.md) — first in-game test; no original game assets or release workflow changes.
- [Codeware entity API](https://github.com/psiberx/cp2077-codeware/wiki)
- [Custom shards guide](https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/quest/creating-custom-shards)
- [Native gig reference](https://github.com/andreaolivato/cyberpunk-codes/blob/main/docs/new-gig.md)

Runtime shard creation, instance data initialization, dialogue completion and exit boundary are unverified. Do not ship until verified. No vanilla bundles are distributed.

## Localization

[All 19 subtitle languages](docs/localization.md) are a release requirement for new written content.
