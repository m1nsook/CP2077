# Dialogue survey — probe 0.2.0

Author supplied screenshots showing successful start, BEFORE_DIALOGUE and AFTER_DIALOGUE.
Codeware ready=true; repeated InteractionUIBase.OnDialogsData updates near Mike; both candidate facts stayed 0 before/after. No exit/reentry logs supplied yet.

Do not infer completion from the UI updates or from the two zero facts. A missing fact also reads as zero.

## Probe 0.3.0

Read-only experimental observers for typed dialogue data, active hub, index and ChoiceApply; deduplicate hub listings and callback errors. Log candidate choices only. Existing door probe retained. Runtime hook signatures and variant conversion must still be verified on 2.50. Native scene completion remains the preferred final trigger.

Reference: https://www.nexusmods.com/cyberpunk2077/articles/413 (CET dialogue UI sample; read-only adaptation, not injecting UI).
Fact discovery: https://www.nexusmods.com/cyberpunk2077/mods/12735

## Author test — probe 0.3.0, 100% completed save

Confirmed via CET screenshots:

- Codeware ready.
- Main entrance OUTSIDE -> INSIDE, INSIDE -> OUTSIDE, then OUTSIDE -> INSIDE recorded during normal travel.
- Tiny Mike hubs 103, 106, 108, 109, 110 observed. IDs are transient.
- Hub 103 index 1: "If you ever need any help, let me know."
- Hub 106 index 2: "How's the arm?"
- Hubs 108 and 109 index 0: empty localizedName, possibly an icon/action choice; do not infer identity.
- Hub 110 choices changed from one empty label to two empty labels plus the two spoken choices at indexes 2 and 3.
- Hubs became empty after choice confirmations. Both candidate facts stayed 0.
- Input confirmation and hub transitions are confirmed; actual spoken-line completion, stable choice identity and localization independence remain unverified.

Do not require a new playthrough from the author. Existing-save support must not require resetting the original gig. Fresh-playthrough behavior needs a separate later test.

Next priority: physical shard spawn test using an existing uncollected vanilla shard's template. No additional repeat of this dialogue test needed now. If targeting fails, inspect the shard with World Inspector and capture its exact Entity Template, Entity Type and appearance. Do not edit sectors or guess the asset depot path. Verify entity visibility and interaction separately; the default spawned case may lack itemTDBID instance data. See diagnostics.md.
