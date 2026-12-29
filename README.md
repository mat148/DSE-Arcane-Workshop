# The Arcane Workshop

Use Add ZIP in DSE 0.38 alpha, enable this mod alone and start monitoring at the main menu. Use a disposable character in windowed 1× mode with three empty spell slots. Enable combat details for attribution. Wait for native casting before summoning.

1. Walk three tiles to fill the rune meter. Select Raise Ward on the spell bar and right-click in the dungeon. Recharge and repeat with Forge Iron Sword. Pick up and equip the sword for two extra points of protection on your next ward.
2. Land the killing blow yourself for a permanent three-point ward bonus. Spend three runes on Extend ward to increase the time to absorb one hit from 12 to 20 turns. Protection tops out at 10 with your sword equipped. Try Rune Aura for one rune.
3. Click the pulsing gate from an adjacent tile with an empty hand. Walk through, step off and close it. Watch Activity on leaving and returning. Save while connected, wait for mod data to save, then reload to check quest and gate state.
4. Summon a guardian on a free neighboring tile. The same button can mend your injured slime in range. With a qualifying stack of 2–98 servings, request one extra serving once. The button records the request immediately to avoid repeated grants. Check Activity for the result.

## Reading main.lua

Start with power and render for the three hotbar actions and HUD. The action.result handler spends runes after confirmation. The death handler checks kill attribution. The doorway section registers external PNGs, collision, proximity events and persistence. The last section handles HUD clicks and adaptive pursuit. Disable Smarter Monsters while testing this policy.

The workshop uses stock spells and items. The gate can interrupt movement, so keep an adjacent tile free to reopen it. This demo does not edit terrain. See the separate Pocket Bookcases project for native XML recipes and storage.
