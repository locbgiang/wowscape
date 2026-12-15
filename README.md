# Wowscape prototype

Open `project.godot` in Godot 4.8 and press **F5** to run `scenes/main.tscn`.

Game scripts are grouped under `scripts/characters/`, `scripts/gameplay/`, `scripts/world/` and `scripts/ui/`. Reusable scenes live in `scenes/`, visual assets and rendering code in `art/`, and automated checks in `tests/`.

![Arriving on the pier in Godot](docs/harbor/arrival.png)

This build is a single-player starting area with local saves. Use **B** or the arrow at the edge of the map to [collapse](docs/harbor/open.png) and restore the sidebar. **J** opens the [journal](docs/harbor/journal.png) and **K** opens the [spellbook](docs/harbor/spells.png).

Hover over the six sidebar icons or the five spell school icons to see their names. The [Skills tab](docs/harbor/skills.png) shows the ten trainable skills. Each tile displays the current value above the slash and the base level below it. Hover or click to see the skill name, current XP and XP to the next level. Total level uses base levels, so taking damage leaves it unchanged. The Quests tab is empty and reserved for future content.

## Exploring on foot and by air

[Watch the 17-second traversal clip](docs/harbor/traversal.mp4). The first shot follows the traveler from the pier into the market. The second starts at Windward Crag on the way to the mine. Both use the gameplay camera with the HUD hidden.

![Gliding above the harbor](docs/harbor/glide.png)

Follow the west road past the smithy. Before the first pair of miners’ cottages, turn north toward the rock with the striped pennant. Walk against [Windward Crag](docs/harbor/climb.png) and hold **Space** to climb. Release to drop or keep holding to pull up onto the summit. Only the crag supports climbing.

Turn toward the harbor, run forward and jump. Release **Space**, then press it again near the top of the jump or during the fall to spread the wing. Steer with **WASD**. Press **Space** again to fold it early. The wing closes on landing or wall contact. Short hops near the ground keep the next jump queued instead.

## Sunwake Harbor

![Morning light over the fish market and castle](docs/harbor/landing.png)

Start at the fish stall on the main pier. Four more wharves line the waterfront, and you can swim across the bay. Look uphill past the lanterns to see the [castle and ramparts](docs/harbor/foothill.png).

Walk north off the pier to the market. The bank is on the left. Follow the west road past the bank to the [smithy](docs/harbor/smith.png). Turn east at the market for the general store, the well, the purple mage tower and the waterfront inn.

**Click a door or press F nearby** to open or close it. The [double doors](docs/harbor/front.png) stay where you leave them during play. Step clear of the swing to close them. Inside a shop, the front wall and roof cut away to keep the [shopkeeper in view](docs/harbor/playBank.png). Walk up to the counter and **click the worker or press F** when the prompt appears above the hotbar.

Click [Nessa at the fish stall](docs/harbor/nessa.png) for fishing tips. [Alden](docs/harbor/alden.png) tends a produce stall in the east market and tells you about the [barley fields and mill](docs/harbor/farmwest.png). Follow the ore carts west to find [Oren at the mine](docs/harbor/oren.png). These three residents offer local directions and stories. The crops are scenery.

| Resident | Where to find them | Service |
| --- | --- | --- |
| Aster | [Tideway Bank](docs/harbor/bank.png) | Deposit and withdraw items |
| Bram | [Blacksmith](docs/harbor/forge.png) | Smelt copper and tin, then visit again to forge a bronze sword. If you already carry a bar, Bram uses it first. |
| Pip | [General Store](docs/harbor/general.png) | Buy equipment or rune packs |
| Vesper | [Mage Shop](docs/harbor/magic.png) | Buy rune packs |
| Maris | [The Sailor’s Rest](docs/harbor/inn.png) | Press **F** to rest for free or **G** to sell one cooked fish for 2 coins |

At the [interaction prompt](docs/harbor/playMagicStore.png), press **F** to open the [bank](docs/harbor/vault.png), [general store](docs/harbor/tradeGeneralStore.png) or [rune shop](docs/harbor/tradeMagicStore.png). Trading keeps the camera in place. The window appears beside your bag if the sidebar is open. A collapsed sidebar stays collapsed. Select an item to purchase it, or select a bank stack to withdraw as much as you can carry. **Deposit inventory** stores eligible items. Click **×**, press **Escape** or walk away to close the window and restore the previous tab and sidebar state.

The north road winds uphill to the [duke’s castle](docs/harbor/keep.png). Walk into the hall and click the duke nearby to speak. The west road branches northwest to the [goblin cave](docs/harbor/combat.png). You can enter all fifteen cottages and both farmhouses. Windmills and boats remain scenery.

## Gear and gathering

Visit Pip at the [general store](docs/harbor/tradeGeneralStore.png). You can claim a free axe and pickaxe on the Supplies page. Carry the tool in your bag to use it. Depositing it at the bank means you must withdraw it before gathering again.

Select [Bronze](docs/harbor/bronze.png), [Iron](docs/harbor/iron.png) or [Steel](docs/harbor/steel.png) at the [shop](docs/harbor/gearstore.png). Each tier offers a helmet, chestplate, platelegs, shield and sword. The [sword sits in the right hand and the shield on the left arm](docs/harbor/steelFront.png) in both the world and the Equipment preview. Click an item in your bag to wear it or swap it for the current piece. Click its icon under the rotating Equipment preview to remove it. You need an empty slot to remove a piece. While gathering, your tools temporarily take the place of your sword and shield in the world view.

![Steel armor on the character and in Equipment](docs/harbor/steel.png)

| Tier | Sword damage | Defence per armor piece | Full set cost |
| --- | ---: | ---: | ---: |
| Bronze | 6 | 2 | 54 coins |
| Iron | 9 | 4 | 108 coins |
| Steel | 12 | 6 | 162 coins |

Unarmed hits deal up to 3 damage. Each point of gear defence lowers the goblin's hit chance by one percentage point, down to a minimum chance of 25%. Equipment meshes are generated in `art/equipment.gd` and bound to the traveler's skeleton in both views.

Click a fishing ring from dry ground. The three spots run west to east along the southern shore. A net costs 5 coins and a pole costs 8. Each bait or feather costs 1 coin and takes one bag slot. A successful pole catch replaces one bait or feather with the fish. Canceling a cast costs nothing.

| Catch | Required supplies | Fishing XP | Health when cooked |
| --- | --- | ---: | ---: |
| [Shrimp](docs/harbor/fishing.png) | Fishing net | 10 | 3 |
| Herring | Fishing pole and bait | 20 | 5 |
| [Trout](docs/harbor/trout.png) | Fishing pole and feather | 30 | 7 |

## Character models

Open [Equipment](docs/harbor/outfit.png) and drag the [traveler](docs/harbor/sunlit.png) to rotate the preview. The five shopkeepers, Nessa, Alden, Oren, the [duke](docs/harbor/regent.png), the goblin scout and the traveler each have a separate mesh on a shared skeleton. NPCs hold fixed poses. Goblins still chase the player and return home without playing movement animations. The traveler keeps the same stride phase between a stroll, run and sprint. A simulated scarf trails the shoulder wrap as the traveler turns. The rig flexes the ankles at [foot contact](docs/harbor/stride0.png) and [push-off](docs/harbor/stride4.png).

Open `art/source/sunwake_cast.blend` in Blender 5.3. The traveler is visible by default. Use the Outliner to hide the traveler and show another character. Select CharacterRig to browse animations in the Action Editor. To regenerate the entire cast from the project root, run the following command. It overwrites the Blender scene and `art/sunwake_cast.glb`, including any manual edits to those files.

```sh
blender --background --factory-startup --python art/create_cast.py
```

Godot selects the mesh and pose in `art/cast.gd`. The cel shading and outlines are in `art/linen.gdshader` and `art/ink.gdshader`, the preview in `art/portrait.gd` and the gathering props in `scripts/characters/gathering_kit.gd`.

## Controls and progression

- Tab selects the nearest living goblin with clear line of sight within 12 units. Press Tab again to cycle, or Shift+Tab to cycle backward. The gold ring marks your selection. Selecting with Tab leaves enemies peaceful until you attack.
- R starts auto-attacking in melee range. Press Escape to clear your target and stop attacking. Enemies already pursuing you keep chasing. The existing click controls also work.
- **WASD** moves relative to the camera. Hold **Shift** to sprint or **Ctrl** to walk.
- **Q** and **E** turn the camera left and right.
- Hold the middle mouse button and move the mouse to rotate the camera horizontally or vertically.
- Tap **Space** for a short hop or hold it for a higher jump.
- While [swimming](docs/harbor/swim.png), press **Space** to ascend and **Ctrl** to dive.
- At the surface, release and press Space to jump out of the water.
- The cursor is always visible. Left-click objects in the world to interact; Escape closes the bank or shop.
- The sidebar takes up 30% of the screen when open. Closing it recenters the view. Trading preserves its state.
- Use the six tabs for Combat Options, [Skills](docs/harbor/skills.png), Quests, Bag, Equipment and Spells. Hover over a skill for XP remaining. Each Fishing or Mining level above 1 shortens its gathering interval by 2.5% of the base time, up to 35% for Fishing and 40% for Mining.
- Drag a spell icon onto a slot and press **1**, **2** or **3** to cast. Drag between slots to swap. Right-click to clear a slot. All spells share a two-second cooldown. Offensive spells need line of sight and a target within eight metres.

| School | Spell | Unlock | Air / Mind / Fire | Effect |
| --- | --- | --- | --- | --- |
| Power | Ember Dart | Magic 1 | 2 / 1 / 1 | Up to 8 damage |
| Body | Tide Ward | Magic 1 | 1 / 1 / 0 | Block one incoming blow within 8 seconds |
| Mind | Rime | Magic 2 | 1 / 2 / 0 | Up to 5 damage and a 1.5-second root |
| Life | Bloom | Magic 1 | 0 / 2 / 1 | Restore up to 4 health |
| Soul | Homeward | Magic 1 | 1 / 0 / 0 | Return to the pier outside combat |

- Buy a rune pack from the magic store or general store for 5 coins: it contains 10 each of air, mind, and fire runes, in three stackable inventory slots. Defeating a goblin and collecting its loot gives 5 coins. Ember Dart requires Magic level 1, consumes two air, one mind, and one fire rune, and hits up to 8. Successful casts award Magic XP. Damage also awards Hitpoints XP. Rune stacks and hotbar assignments save with your progress. Wind Dart has been removed; old hotbar slots containing it become empty.
- Carry a pickaxe and click a nearby copper or tin rock in the goblin cave. Each ore gives 17 Mining XP. Rocks respawn after eight seconds.
- Carry one copper ore and one tin ore to the town furnace and click it to smelt a bronze bar for 6 Smithing XP. Click the nearby anvil to turn a bronze bar into an equipable bronze sword for 12 Smithing XP. Select a stack in the bank grid to withdraw stored runes, ores or bars.
- The north-up minimap above the tabs follows your character, marked by a gold arrow that points in the camera’s direction.
- Carry an axe and click a nearby trunk. The 504 harvestable trees yield ash, [oak](docs/harbor/oak.png) and willow logs. Look for willows near the shore and oaks and ash on the castle hill.
- Chopping stops if you move, jump, leave range, or fill your 28-slot inventory.
- Each ash log gives 25 Woodcutting XP, oak gives 35 and willow gives 45. Trees become [stumps](docs/harbor/stump.png) after four logs and regrow after eight seconds.
- Use **Drop all logs** in the Bag tab when the inventory is full.
- Visit the bank to deposit bag contents or withdraw stored items. Worn gear stays equipped.
- Click the tinderbox in your inventory, then click a log to light it on dry ground for 40 Firemaking XP. Click the tinderbox again to deselect it. Fires last 30 seconds; move away from existing fires to light another.
- The permanent tinderbox occupies one slot and stays in your bag. Coins and each type of rune stack. Other carried items each use one slot.
- Drag items between inventory slots to move or swap them. Their positions save automatically.
- Moving or jumping stops fishing. At level 1 a net catch takes 1.2 seconds and a pole catch takes 2 seconds.
- Select a raw fish, then click a nearby fire to cook it for 30 Cooking XP. Click the fish again to cancel. Cooking is instant and always succeeds.
- Stand near a goblin and left-click it to fight. Attacks repeat automatically; moving or jumping stops your attacks, but the goblin continues pursuing and attacking until you escape its home area. It then returns home and heals. Defeated goblins respawn after eight seconds.
- Click the dropped loot nearby to collect five coins and raw shrimp. If your inventory is full, any items you cannot carry remain on the ground.
- Carry coins in your bag for purchases. You must escape pursuing goblins before opening shops or the bank.
- Click cooked seafood to restore health, including during combat. Food is preserved at full health.
- Each point of damage dealt earns 4 Attack XP, and each point received earns 4 Defence XP. Higher Attack increases your chance to hit; higher Defence reduces the goblin's chance to hit. If defeated, you respawn at full health with your inventory and equipped gear, and pursuing goblins reset.
- Hitpoints starts at level 10 and gains 4/3 XP per point of damage dealt. The Skills tab shows XP remaining to the next Hitpoints level; each level increases maximum and current health by one and displays a notification. Health bars appear above your character and each goblin fighting or pursuing you.
- Recover 1 Hitpoint every 60 seconds of play, including in combat, up to your maximum. The regeneration timer runs while at full health, restarts when the game loads, and does not heal while offline.

Spell assignments, inventory items, coins, equipped gear, bank contents, health and skill XP save automatically to `user://progress.cfg` after each change and load when the game starts. Existing generic logs become ash logs and generic fish become shrimp, including banked items. Older saves retain their health and start Hitpoints at level 10; other new skills and balances start at zero, and missing health starts full. If loading fails or the save is invalid, saving is disabled to protect the existing file; the on-screen status reports errors. Ground loot, fires, enemy and tree state, and player position are not saved.

On upgrading a save with 28 inventory logs, one log is automatically moved to the bank to make space for the tinderbox.

## Tests

Run the checks from the project folder.

- `godot --headless --path . --script res://tests/movement_test.gd`
- `godot --headless --path . --script res://tests/woodcutting_test.gd`
- `godot --headless --path . --script res://tests/banking_test.gd`
- `godot --headless --path . --script res://tests/firemaking_test.gd`
- `godot --headless --path . --script res://tests/inventory_test.gd`
- `godot --headless --path . --fixed-fps 60 --script res://tests/gear_test.gd`
- `godot --headless --path . --script res://tests/fishing_cooking_test.gd`
- `godot --headless --path . --script res://tests/combat_test.gd`
- `godot --headless --path . --script res://tests/targeting_test.gd`
- `godot --headless --path . --script res://tests/adventure_test.gd`
- `godot --headless --path . --script res://tests/ui_test.gd`
- `godot --headless --path . --script res://tests/character_test.gd`
- `godot --headless --path . --script res://tests/hitpoints_test.gd`
- `godot --headless --path . --script res://tests/hitpoints_regeneration_test.gd`
- `godot --headless --path . --script res://tests/goblin_health_bar_test.gd`
- `godot --headless --path . --script res://tests/demo_systems_test.gd`
- `godot --headless --path . --script res://tests/harbor_test.gd`
- `godot --headless --path . --script res://tests/landmarks_test.gd`
- `godot --headless --path . --fixed-fps 60 --script res://tests/progression_test.gd`
- `godot --headless --path . --fixed-fps 60 --script res://tests/forest_test.gd`
- `godot --headless --path . --fixed-fps 60 --script res://tests/traversal_test.gd`
- `godot --path . --script res://tests/mouse_capture_test.gd` (camera controls; requires a graphical display)

Some persistence tests deliberately load invalid saves and print expected errors.
