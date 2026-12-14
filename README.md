# Wowscape prototype

Open the project in Godot 4.8 and press F6 or F5 to run the main scene.

You start in a small port town. The bank and shop sit by the road, the pier leads out over the water, and goblins live beyond town to the south. The houses and moored boat are scenery for now.

- WASD: move relative to the camera
- Q / E: rotate the camera left / right
- Hold the middle mouse button and move the mouse to rotate the camera horizontally or vertically.
- Space: jump on land; swim upward underwater
- Ctrl: dive
- At the surface, release and press Space to jump out of the water.
- The cursor is always visible. Left-click objects in the world to interact; Escape closes the bank or shop.
- Use the interface tabs for Combat Options, Skills, Quests, Bag, and Equipment. The quest journal is a placeholder; quests and combat-style choices have not been added yet.
- The north-up minimap above the tabs follows your character, marked by a gold square.
- Click a nearby tree trunk to chop.
- Chopping stops if you move, jump, leave range, or fill your 28-slot inventory.
- Each log gives 25 Woodcutting XP. Trees deplete after four logs and regrow after eight seconds.
- Use **Drop all logs** in the Bag tab when the inventory is full.
- Click the nearby chest marked **BANK** to open it. Deposit your carried items or withdraw logs, fish, coins, swords, and nets as space allows. Equipped weapons stay equipped.
- Click the tinderbox in your inventory, then click a log to light it on dry ground for 40 Firemaking XP. Click the tinderbox again to deselect it. Fires last 30 seconds; move away from existing fires to light another.
- The permanent tinderbox occupies one slot and cannot be banked or dropped. Other items each occupy a slot, except that all carried coins share one slot, shown as a coin stack with its quantity. Large stacks are abbreviated; hover over them for the exact count. Equipped weapons have a separate slot.
- Drag items between inventory slots to move or swap them. Their positions save automatically.
- Stand on the shore and click a spot marked **FISH** to catch fish. Each catch gives 10 Fishing XP; moving, jumping, or filling the inventory stops fishing. No tool is required, but carrying a fishing net reduces the catch interval from 2 seconds to 1.2 seconds.
- Select a raw fish, then click a nearby fire to cook it for 30 Cooking XP. Click the fish again to cancel. Cooking is instant and always succeeds.
- Stand near a goblin and left-click it to fight. Attacks repeat automatically; moving or jumping stops your attacks, but the goblin continues pursuing and attacking until you escape its home area. It then returns home and heals. Defeated goblins respawn after eight seconds.
- Click the dropped loot nearby to collect five coins and a raw fish. If your inventory is full, any items you cannot carry remain on the ground.
- Click the **SHOP** to buy a bronze sword for 10 coins or a fishing net for 5 coins. Coins must be carried, not banked. The bank and shop cannot be opened while a goblin is pursuing you.
- Click a bronze sword in your bag to equip it. Click the weapon slot in the Equipment tab to unequip it; this requires a free inventory slot. An equipped sword hits for up to 6 damage instead of 3 unarmed.
- Click cooked fish in the inventory to restore up to 3 health, including during combat. Fish is not consumed at full health.
- Each point of damage dealt earns 4 Attack XP, and each point received earns 4 Defence XP. Higher Attack increases your chance to hit; higher Defence reduces the goblin's chance to hit. If defeated, you respawn at full health with your inventory and equipped weapon, and pursuing goblins reset.

Inventory items, coins, equipped weapon, bank contents, health, and skill XP save automatically to `user://progress.cfg` after each change and load when the game starts. Older saves start new skills and balances at zero and health at full. If loading fails or the save is invalid, saving is disabled to protect the existing file; the on-screen status reports errors. Ground loot, fires, enemy and tree state, and player position are not saved.

On upgrading a save with 28 inventory logs, one log is automatically moved to the bank to make space for the tinderbox.

To run the checks:

- `godot --headless --path . --script res://tests/movement_test.gd`
- `godot --headless --path . --script res://tests/woodcutting_test.gd`
- `godot --headless --path . --script res://tests/banking_test.gd`
- `godot --headless --path . --script res://tests/firemaking_test.gd`
- `godot --headless --path . --script res://tests/inventory_test.gd`
- `godot --headless --path . --script res://tests/fishing_cooking_test.gd`
- `godot --headless --path . --script res://tests/combat_test.gd`
- `godot --headless --path . --script res://tests/adventure_test.gd`
- `godot --headless --path . --script res://tests/ui_test.gd`
- `godot --path . --script res://tests/mouse_capture_test.gd` (camera controls; requires a graphical display)

Some persistence tests deliberately load invalid saves and print expected errors.
