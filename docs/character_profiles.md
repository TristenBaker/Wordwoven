# Character profiles

Click the small i button on a letter to open its character profile. Combat,
equipment, shop, and forge letters also support right-click. Combat, equipment,
shop, and forge letters retain press-and-hold access. The selected tavern
character display also has an i button. Close with Escape, the close button, or a click outside the panel.

Each LetterStats resource owns its appearance seed, accepted-use count, and best
word. Best means highest resolved cast damage (including encounter modifiers),
recorded only for participating hand letters; ties keep the earlier word.
Previews and undrawn letters do not receive history. Itemized letters retain
their existing fixed-level rules while accumulating uses and records.

Default colors are stable per item. Portraits show metal rank fittings at levels
1, 5, 10, and 20, and scars at 5, 10, and 15 uses. Hand tiles show corresponding
cloth accents, rank studs, and scratches; battle actors share the item tint.
Custom portrait and animation selections remain in use.

Profile fields are exported with the letter resource and travel with the item
within a run. This does not introduce run saving or transfer between runs.
Favorite-letter transfer is deferred.

Regression scene: res://tools/character_profile_test.tscn
Pass -- --preview in a graphical run to capture .godot/profile_preview.png.

For quick scar testing, press F12 and select a letter in the bottom row (equipped
and inventory letters are listed separately, including duplicate glyphs). Click
+1 use to test a threshold or +5 uses to advance one scar tier. The updated profile
opens automatically; close it and press F12 to repeat. These simulated uses call
the same history method as combat, recording DEBUG at zero damage, and mark the
run debug-assisted. Existing higher-damage records, levels, rewards, and encounter
progress are unchanged. Start a run first to populate the selector.

## Modular class portraits

Default character profiles and the tavern portrait use three independently
selectable bodies per class and all nine heads (81 combinations total). The existing
appearance seed chooses a stable pair; gaining levels or scars does not reroll it.
`LetterStats.body_feature` and `face_feature` accept 0â€“2 for explicit choices or
-1 for the seeded default. `head_archetype` accepts -1 to keep the original
class head, or 0/1/2 for Warrior/Healer/Rogue. These fields serialize with the
letter resource, and existing characters retain their original head class.

| Class | Bodies | Faces |
| --- | --- | --- |
| Warrior | Steel defender, leather vanguard, bronze sentinel | Auburn browband, curls and circlet, silver veteran |
| Healer | Emerald cleric, traveling apothecary, moss pilgrim | Braided herbalist, freckled copper, white curls |
| Rogue | Plum infiltrator, charcoal scout, midnight duelist | Swept hair and hood, textured bandana, silver sidecut |

Use F12's letter selector and **Next body / Next face** to inspect combinations.
**Next face** cycles through all nine heads, including other classes.
These controls mark the run debug-assisted. Select Default in Cosmetics first if
the letter has an explicit costume. Custom cosmetics take priority as before.

Run `res://tools/character_features_gallery.tscn` for a scrollable collection;
hover a portrait to see its parts. Passing `-- --export` regenerates the contact
sheet at `art/party/features/combinations_preview.png`. Source atlases and the
imagegen prompts are alongside it. The reusable parts are portrait art; combat
SpriteFrames remain unchanged. Gear and earned scars still overlay the profile.

Regression scene: `res://tools/character_features_test.tscn`.

## Scars and expressions

At 5, 10, and 15 accepted uses, letters gain up to three red scar shapes: slash, claw, and stitched. Each occupies a different facial location (left cheek, right cheek, or brow). Scars use dark-red edges and red highlights, without skin-colored fills or body marks. The appearance seed fixes their order and placement, so earlier scars stay in place as history grows.

Default modular portraits become Watchful, Stern, then Grim as scars accumulate:
smiles flatten into frowns, brows lower, and the final stage adds tired eye shading.
Profiles and tavern portraits share this rendering. Custom cosmetic artwork keeps
its original expression; scars still overlay it. Combat animation art is unchanged.
Hand tiles retain their compact scar-count scratches.

F12's existing +1 / +5 uses buttons exercise this progression. Hover profile history
for the scar types, facial locations, and expression stage. Run
`res://tools/character_scars_gallery.tscn` to see all nine faces at all four stages.
A graphical run with `-- --export` saves `.godot/scar_preview.png`.
Regression scene: `res://tools/character_scars_test.tscn`.

F12's **Character matrix** toggle opens a separate movable, resizable window with
27 combinations at a time; its **Heads** selector exposes all 81 pairings. Drag the canvas with the left or middle mouse
button to pan; scroll to zoom around the cursor. **Fit all** restores the overview
and **100%** shows the portraits at their native size. Use the scar, tint, gear,
and scar-seed controls to compare appearance variations without editing run data.
Closing the window clears the toggle; hiding and reopening retains the view.
Regression scene: `res://tools/character_matrix_test.tscn`.

The active modular art uses the detailed fantasy pixel style in the `_v2.png`
atlases: cool shadows, textured cloth/leather, dimensional metal, and natural
facial planes. Original atlas versions are retained. Profile gear ranks use small
metal fittings and a champion jewel, allowing the authored outfits to show.
See `art/party/features/RESTYLE.md` for source references and exact edit prompts.
`res://tools/character_style_preview.tscn` previews the party against the actual
tundra background and Glacier Bear; graphical `-- --export` saves its image.

The current coarse-pixel pass uses `_v3.png` atlases, retaining the previous styles.
Parts have larger color clusters and simpler shading. Composed portraits share a
64Ã—64 logical grid, enlarged with nearest-neighbor sampling and crisp alpha edges.
See `art/party/features/PIXEL_STYLE.md` for the exact imagegen edit prompt.

## Live portrait editor

Open `res://tools/character_portrait_editor.tscn`, select the
**CharacterPortraitEditor** root, and stay in Godot's **2D** workspace. No game
run is needed. The `@tool` script draws a full portrait and enlarged face.

1. In the Inspector, choose **Archetype** (body class), **Body**, **Head Class**,
   and **Face**. Head Class can match the body or select Warrior/Healer/Rogue
   independently. Body and Face are named dropdowns. All nine heads are available
   with every body.
2. Under **Portrait tuning (64px coordinates)**, change **Head Offset**, either
   eye rectangle, iris position/size, colors, or mouth/scar landmarks. The preview
   updates immediately, including Inspector undo/redo. **Show Guides** toggles
   eye and mouth outlines.
3. Click **Save selected recipe** to write only that combination's procedural
   script and refresh its loaded script and portrait cache. The next game run uses
   it; an already-running separate game should be restarted. **Reload selected recipe** discards that
   combination's draft and reloads its saved script from disk.

Switching combinations keeps separate drafts. Saving this tool scene also stores
those drafts across editor sessions, but does not apply them to game portraits;
use **Save selected recipe** for that. Coordinates are before **Head Offset**, so
facial features follow the head automatically. Eye-clear rectangles should stay
over the original eyes if you move the replacement eyes.

Tool script: `tools/character_portrait_editor.gd`.
Regression scene: `tools/character_portrait_editor_test.tscn` (save/reload checks
use a temporary recipe, never the actual portrait files).

## Editing one portrait combination

Each of the 81 combinations has its own procedural `build()` function in
`scripts/cosmetics/portrait_recipes/`. For example,
`warrior_body_0_face_1.gd` controls only Steel defender + Curls and circlet.
Cross-class files include the head class, for example
`warrior_body_0_healer_face_1.gd`. Original same-class recipe files and all edits
already saved in them are preserved. Saving an editor scene only keeps drafts;
**Save selected recipe** is what writes the recipe used by the game. In-game
custom costumes still intentionally override modular portraits; choose Default
in Cosmetics to see these recipes.

Indices match the order in the class table above, starting at zero. No recipe
inherits settings from another combination. Shared rendering is in
`scripts/cosmetics/character_features.gd`.

All recipe coordinates use the **64 × 64 pixel canvas**, before the final 4×
enlargement. Left and right mean the viewer's left and right.

- `head_offset`: move the entire head; positive X moves right, positive Y down.
  Eyes, expression edits and scars move with it automatically.
- `left_eye` / `right_eye`: independently set each eyeball's X, Y, width, height.
  Default eyes are 3 × 1 pixels, with equal 1 × 1 irises.
- `left_eye_clear` / `right_eye_clear`: bounds of the original atlas eye to erase.
  Keep these over the old eye when moving or shrinking the replacement eye.
- `left_skin_sample` / `right_skin_sample`: clean skin used to erase each old eye.
- `left_iris_offset` / `right_iris_offset`, and corresponding `*_iris_size`:
  set pupil position relative to its eyeball and its size; clipped to that eye.
- `eye_white` / `iris_color`: eye colors for this combination.
- `landmarks`: mouth rectangle, clean mouth skin sample and three scar positions
  follow the two eye entries. Eye entries are calculated from the eye rectangles
  at runtime. An empty mouth rectangle preserves a beard.

Example: in `rogue_body_1_face_2.gd`, change `head_offset` from `(2, 0)` to
`(1, 0)` to move only Charcoal scout + Silver sidecut one pixel left.
Restart the gallery after editing recipes (textures are cached); code-based
preview tools can call `CharacterFeatures.clear_cache()` before rebuilding.
The character matrix shows all combinations, while the gallery contact sheet
orders class rows and body groups with faces 0, 1, 2 inside each group.

To check all four expression stages for one body across every face, run the scar
gallery with `-- --export --body=0` (or 1 or 2). It writes
`.godot/scar_preview_body_0.png` with the matching body number.
