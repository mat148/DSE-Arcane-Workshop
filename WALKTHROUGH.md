# Follow the Workshop through main.lua

Read [the script](main.lua) alongside [the manifest](dse.json). This is a playable integration example. To create your own mod from a two-file template, use [DSE Starter](https://github.com/mat148/DSE-Starter).

## 1. Register the interface

The power table associates each ability with a cost, an engine action and the result that confirms success. On session.start the render function declares three powers. It refreshes their existing IDs on moves, equipment changes and other relevant events. The HUD uses the same state to display charges and quest progress.

| Spell-bar power | Runes | Confirmation | What to verify |
| --- | --- | --- | --- |
| Raise Ward | 2 | shield armed | One qualifying hit can be absorbed during the active window |
| Forge Iron Sword | 3 | drop_item placed | An Iron Sword appears at your feet. Move away and return |
| Rune Aura | 1 | cast_self dispatched | Check the native Radiant Aura status in the game |

A move restores one rune up to three. The result handler matches the ability ID and action before charging. If the result is uncertain, inspect the floor or active effects before retrying.

## 2. Complete the quest

Raise a ward, then forge a sword, then land a killing blow yourself. A companion kill does not satisfy the final step. The monster.death handler needs a damage sequence and player attribution. The completion bonus stays with the matching checkpoint.

Protection starts at five. Equipping an Iron Sword in either hand adds two once. Master Smith adds three. With both bonuses the next ward has strength ten, the API limit. Extend ward costs three runes once and increases the window from 12 to 20 turns. An already armed ward retains its original settings.

## 3. Use the HUD

Summon guardian looks for an eligible neighboring tile. Mend guardian targets an injured player-owned slime in range. The busy flag prevents another request until a spell result arrives and resets on reconnect. A dispatch is evidence of a cast. Check the ally’s actual HP separately.

Add serving selects the first eligible kind-5 stack of 2–98 items. A queued request consumes the once-per-checkpoint opportunity immediately. Check Activity for the final result. This differs from the hotbar cost rule and prevents repeat requests during processing.

## 4. Inspect the gate

The manifest declares three PNG files. The script registers them and tries to place the object next to the player. Closed frames alternate. Opening replaces the same object with its passable frame. Approach and leave to test the proximity hint. Click from a neighboring tile with an empty hand. Step off before closing. The adaptive pursuit policy can redirect an active chase around an obstruction. A hidden or unaware monster may never start chasing.

## 5. Verify persistence

Save with the gate closed. Wait for mod data confirmation, disconnect, restart and load the same character. Check the use count, closed collision, provision flag, equipment, upgrade and quest stage. Open the gate and walk through. Compare your results with the [CrossOver playthrough](https://github.com/mat148/DSE/blob/main/docs/WORKSHOP-PLAYTEST.md).

To remove the demo, save and stop DSE, then disable it. Native items and effects may remain. Restore a complete pre-test backup to undo gameplay changes.
