# Native SMS prototype

The shard route is discontinued by author decision after successful runtime registration but unsuccessful visible/lootable shard tests. Do not retry physical placement.

## Build (no game extraction)

The new CR2W JSON resources are authored from native journal schemas, with no copied vanilla assets. Use WolvenKit CLI 10.x (or compatible version); from the project directory run:

```powershell
.\tools\build-sms-probe.ps1 -WolvenKitCli "C:\path\to\WolvenKit.CLI.exe"
```

This converts two JSON resources and packages an archive plus ArchiveXL manifest and CET diagnostic. No GUI or map. The script has not run yet; do not install if packaging fails. The output is a development ZIP only, not a Nexus release. Requires ArchiveXL and CET (CET only for the test). Clean up old shard probe and reload the original backup before installing. Restart the game to register journal resources. Use a disposable save and don't overwrite the regular save.

```lua
GetMod("TinyMikeSMSProbe").status()
GetMod("TinyMikeSMSProbe").send()
```

Open the native phone, reply, then:

```lua
GetMod("TinyMikeSMSProbe").status()
GetMod("TinyMikeSMSProbe").finish()
```

Expect contact, opening message and reply choice. The finish command only checks the observed reply state. No additional closing SMS is required. Test repeat send/finish and native phone display. The manual send command intentionally bypasses the three-hour gate for isolated SMS testing; it is not the final gameplay implementation. No NPC removal, automatic quest triggers or custom fact writes in this test. Quest journal resources are authored but not activated. Actual reply state and notification behavior need runtime verification.

Uses a mod-owned text-only contact (unknown portrait) to avoid altering existing contacts. Check whether a vanilla Tiny Mike contact exists before finalizing. English dialogue is a provisional original draft; all 19 locales required before release. No external phone UI dependency.

References:
- https://hlky.github.io/cyberpunk-quest-authoring/patterns/messages-calls-and-conversations.html
- https://edgemodders.github.io/REDnode/game/t/gameJournalManager.html
- https://wiki.redmodding.org/cyberpunk-2077-modding/modding-guides/quest/how-to-add-new-text-messages-thread-to-cyberpunk-2077
- https://github.com/andreaolivato/cyberpunk-codes/tree/main/gig01_negative_balance/source/raw/mod/negative_balance (schema reference)
