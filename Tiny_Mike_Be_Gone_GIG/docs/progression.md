# Gig progression — agreed sequence

The author specified the following sequence. No extra closing message or objective after replying.

| Stage | Objective / transition |
| --- | --- |
| 1 | Talk to Tiny Mike at the Afterlife. |
| 2 | Finish original conversation. |
| 3 | Leave the Afterlife. |
| 4 | Wait 3 hours. |
| 5 | Receive a message from Tiny Mike. |
| 6 | Reply to Tiny Mike. |
| 7 | Gig completed. |

## Persistent runtime requirements (not implemented)

- Start only when the confirmed Afterlife version of Tiny Mike is available. Preserve existing dialogue.
- Treat conversation start and completion as distinct events. Native scene/choice identifiers must be language-independent and verified; the existing CET UI observer is evidence, not the production trigger.
- Begin the wait only after a confirmed exit following completion of the conversation. Remove Mike using the tested Afterlife-only guard, never during the conversation. Do not reset the timer on subsequent visits.
- Interpret three hours as 10,800 **game-world** seconds, not real-time seconds. Persist the absolute game-clock deadline in save-backed state. Sleeping, waiting, ordinary gameplay and loading a save must work without restarting the countdown. Do not advance it while the game clock is paused.
- Once the deadline passes, deliver the SMS when the native phone can accept it. Retain the pending state if delivery is blocked. Use the persisted native journal entry state to reconcile retries and prevent duplicate messages across save/load.
- Complete the wait and receive objectives on successful delivery, then activate the reply objective. Finish the quest only on confirmed native reply selection. No additional response is needed from Mike.
- Keep vanilla quest facts, characters outside the confirmed Afterlife seat and the original mod untouched. No world-sector editing.
- All six objectives and new SMS text require all 19 subtitle languages.

## Validation

Test a premature exit before completing the dialogue; re-entry during the waiting period; 2h59m vs 3h; skipping time and sleeping; save/load during waiting and after SMS; phone unavailable at deadline; repeated exit and reply; existing completed saves. The current CR2W sources contain the six objectives; the CET SMS diagnostic only tests delivery/reply independently. Timer, automatic quest state changes and final redscript integration are still pending. No new build requested by this change.
