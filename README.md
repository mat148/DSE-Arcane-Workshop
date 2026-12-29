# The Arcane Workshop 1.0.2

The Arcane Workshop is a playable example for DSE mod developers. In this short quest, you charge runes, raise a ward and forge a sword to become a Master Smith. You can also summon a guardian and open a magical gate.

This example can change inventory, combat, spell slots, pursuit and dungeon objects. Read [the permissions](dse.json) first. Use a disposable character and back up saves and DSE Data together.

## Get the mod

Use **Add ZIP** with the package built below. Review **Details**, then enable the mod. The refresh icon beside the version checks GitHub tags, including prereleases.

See [DSE safety and reporting](https://github.com/mat148/DSE/blob/main/SECURITY.md).

Play through the quest, then follow the [code walkthrough](WALKTHROUGH.md) to see how one Lua script connects the HUD, hotbar, combat events and saved progress.

## Play the quest

Enable this mod alone and start monitoring at the main menu. Use a disposable character in windowed 1× mode with three empty spell slots. Enable combat details for attribution. Wait for native casting before summoning.

1. Walk three tiles to fill the rune meter. Select Raise Ward on the spell bar and right-click in the dungeon. Recharge and repeat with Forge Iron Sword. Pick up and equip the sword for two extra points of protection on your next ward.
2. Land the killing blow yourself for a permanent three-point ward bonus. Spend three runes on Extend ward to increase the time to absorb one hit from 12 to 20 turns. Protection tops out at 10 with your sword equipped. Try Rune Aura for one rune.
3. Click the pulsing gate from an adjacent tile with an empty hand. Walk through, step off and close it. Save while connected, wait for mod data to save, then reload to check quest and gate state.
4. Summon a guardian on a free neighboring tile. The same button can mend your injured slime in range. With a qualifying stack of 2–98 servings, request one extra serving once. The button records the request immediately to avoid repeated grants. Check the stack count.

## Reading main.lua

Start with power and render for the three hotbar actions and HUD. The action.result handler spends runes after confirmation. The death handler checks kill attribution. The doorway section registers external PNGs, collision, proximity events and persistence. The last section handles HUD clicks and adaptive pursuit. Disable Smarter Monsters while testing this policy.

The workshop uses stock spells and items. The gate can interrupt movement, so keep an adjacent tile free to reopen it. This demo does not edit terrain. See the separate Pocket Bookcases project for native XML recipes and storage.

## Troubleshooting

- **No new powers** — Free three spell slots. Reconnect with the mod enabled at the main menu.
- **No gate** — Move into open space. Look for a placement message and check that all three PNGs accompany main.lua.
- **No quest credit** — Check the current objective. Enable combat details and make the final hit yourself.
- **No summon or heal** — Check native casting readiness, a free nearby tile or an injured companion in range.

[Developer walkthrough](WALKTHROUGH.md) · [Lua API](https://github.com/mat148/DSE/blob/main/docs/MODDING.md)

## Package from source

Use [DSE 0.39.1 alpha](https://github.com/mat148/DSE) with an independent backup and a disposable character. From this repository's root, create a ZIP with the following files at its top level. Use a fresh output file to avoid retaining old entries.

**Windows PowerShell**

```powershell
Compress-Archive -Path dse.json, main.lua, README.md, LICENSE, bright.png, dim.png, open.png -DestinationPath Arcane-Workshop-1.0.2.zip
```

**macOS or Linux**

```sh
zip -X Arcane-Workshop-1.0.2.zip dse.json main.lua README.md LICENSE bright.png dim.png open.png
```

In DSE select **Add ZIP**, choose `Arcane-Workshop-1.0.2.zip`, inspect **Details** and enable the package. Start monitoring at the main menu. To work from source instead, copy those same files into `Mods/arcane-workshop` and refresh. Keep just one installation per ID.

## Contributing

Keep changes scoped to this mod. Explain any new permission in your pull request. Test a fresh installation and a save/reload cycle. Report the DSE and game versions, DLC, platform and observed behavior. Keep personal data and game files out of the repository. For problems shared by multiple mods, see the [DSE contribution guide](https://github.com/mat148/DSE/blob/main/CONTRIBUTING.md).

## License

Original code and documentation are available under the [MIT License](LICENSE). Keep the copyright and license notice with copies or substantial portions of the software. Artwork is excluded from this grant. Confirm permission before redistributing it. Dungeons of Dredmor and third-party materials remain subject to their own terms.
