# Dialogue survey — probe 0.2.0

Author supplied screenshots showing successful start, BEFORE_DIALOGUE and AFTER_DIALOGUE.
Codeware ready=true; repeated InteractionUIBase.OnDialogsData updates near Mike; both candidate facts stayed 0 before/after. No exit/reentry logs supplied yet.

Do not infer completion from the UI updates or from the two zero facts. A missing fact also reads as zero.

## Probe 0.3.0

Read-only experimental observers for typed dialogue data, active hub, index and ChoiceApply; deduplicate hub listings and callback errors. Log candidate choices only. Existing door probe retained. Runtime hook signatures and variant conversion must still be verified on 2.50. Native scene completion remains the preferred final trigger.

Reference: https://www.nexusmods.com/cyberpunk2077/articles/413 (CET dialogue UI sample; read-only adaptation, not injecting UI).
Fact discovery: https://www.nexusmods.com/cyberpunk2077/mods/12735
