# Tiny Mike Be Gone (GIG)

Standalone narrative gig for Cyberpunk 2077 2.50. Development only; no playable release yet. Original Tiny Mike Be Gone is unchanged and incompatible with this gig.

V speaks with Tiny Mike in the Afterlife using original dialogue. After the conversation finishes and V leaves the club, Mike departs. After three in-game hours, Mike sends V a native SMS. V replies to complete the gig. Seattle is the proposed destination. No shard, world-sector editing, voice replacement, M1 Arc or custom phone UI.

Preserve original dialogue, including optional branches where practical. Do not hardcode localized UI labels or transient hub IDs. Do not use the unverified vanilla facts. Confirm conversation completion and exit before removing only the exact Afterlife NPC. Support completed saves. CET is development-only; final logic should use redscript and native journal resources.

## Progression

1. Talk to Tiny Mike at the Afterlife.
2. Finish original conversation.
3. Leave the Afterlife.
4. Wait 3 hours.
5. Receive a message from Tiny Mike.
6. Reply to Tiny Mike.
7. Gig completed.

[Progression contract](docs/progression.md): persistent in-game deadline and exactly-once SMS delivery.

## Development

- [SMS prototype](docs/sms-prototype.md) — authored journal and localization, command-line build and manual native SMS activation.
- [Dialogue findings](docs/dialogue-findings.md) and [world survey](docs/world-findings.md).
- [Shard findings](docs/shard-findings.md) — discontinued route; no further tests.
- [Localization](docs/localization.md) — all 19 subtitle languages required.

Native SMS prototype not yet compiled or tested. No release workflow changes.
