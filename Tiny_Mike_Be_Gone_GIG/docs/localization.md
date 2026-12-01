# Localization release requirement

All 19 official PC subtitle languages must have translated new SMS messages, reply options, contact and conversation text, quest title, description and objectives before public release. Preserve original game dialogue and VO unchanged. Do not match English UI labels in production.

English, French, Italian, German, Spanish (Spain), Arabic, Czech, Hungarian, Japanese, Korean, Polish, Portuguese (Brazil), Russian, Simplified Chinese, Spanish (Latin America), Thai, Traditional Chinese, Turkish, Ukrainian.

Sources:
- https://steamdb.info/app/1091500/info/ (supported-language matrix)
- https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/everything-else/how-to-translate-a-mod
- https://hlky.github.io/cyberpunk-quest-authoring/reference/localization-reference.html

Use ArchiveXL onscreens resources for original mod strings; verify exact game locale codes before registration. One stable set of localization keys across languages. Keep a single final English source before translating; verify no empty entries, preserve line breaks and lore terminology, test glyph display and fallback. English draft is authored for the SMS prototype; the other 18 translations will follow finalized dialogue. No custom spoken lines planned.
