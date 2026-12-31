# Royale player

Open **View Player.cmd** alongside the Windows executable, or open `res://art/player/preview.tscn` in Godot 4.6 and press **F6**. The launcher passes `-- --player-viewer` to the game.

Use **1** for the dressed player, **2** and **3** for the hands, **4** for full reach, **5** for a face close-up, **6** for the base body in fitted shorts, **7** for the tailored suit, **8** for hair and **9** for walking. In Hair, use **Left / Right** to change the cut, **Up / Down** to change the beard and **C** to change the color. Use **K** in Hair or Walk to cycle sunglasses. In Walk, press **Space** to switch between a walk, run, backstep and sidestep. This viewer leaves the in-game profile untouched. Drag to orbit and use the wheel to zoom. The grip slider moves both hands. **Q W E R** bend the index through little fingers independently and **T** bends the thumb.

## Files

- `art/player/royale_player.tscn` is the reusable character. Its 63-bone skeleton has a T-pose rest position, with +Z forward, feet at ground level, and a height of 1.835 m. The preview supplies the relaxed standing pose.
- `art/player/royale_player.glb` is the body with the head, hands, feet and a removable pair of shorts. `art/player/royale_clothes.glb` carries the Tripo wardrobe pieces and the neckline for the open collar. Godot attaches the clothing meshes to the player's skeleton by bone name.
- `dev/player/royale_player.blend` contains the editable rig, hand control meshes and packed materials. It opens in the base configuration. The Base and Clothing collections share one armature. `royale.png` shows both configurations and two hand close-ups.
- `art/player/source/tripo_studio.glb` is the original unrigged Studio export. The adjacent `studio.json` records the generation. Godot ignores this source folder.
- `dev/player/fitting.blend` and `fitting.glb` are the earlier local fitting mannequin. They predate the current thumb rig.

![Portrait from the front, at an angle and in profile](portrait.png)

![Base, shirt and tailored jacket in Godot](layers.png)

## Customization

The player starts dressed. Call `player.set_layers(top, bottom, shoes)` to switch the three clothing regions independently. `player.set_layers(false, false, false)` restores the body and fitted shorts. Each garment hides the skin directly underneath it. Body, Legs and Feet come from a single sculpt, split at shared vertices with matching skin weights and normals. Face, LeftHand and RightHand stay visible. The skinned Neckline and CollarInsert fill the shirt opening when the torso is covered. Keep the rest transforms and bone names when replacing a garment. In Blender, hide Body, Legs, Feet and Shorts when showing the full Clothing collection, then reverse those settings to return to the base view.

`portrait.py` builds the face in millimetres. The lips, philtrum, nose and eye sockets share one sculpted surface. The eyelids follow the cornea. Preserve `EyeShade` as the active color attribute for `COLOR_0` in glTF. It carries the lid shadow and the iris shading so the player can change eye color. The Blender file uses material nodes for the same multiplication. The body lofts and clothing coverage regions are in `anatomy.py`. The thumb pivots inside the palm. Its base sweeps and rolls to oppose the fingers while the other two thumb joints bend. Keep `studio.curl` and `royale_player.gd` in sync when adjusting this motion.

After the scene enters the tree, `slots` provides Hat, Hair, FacialHair, Eyewear, LeftWatch, RightWatch, LeftGrip and RightGrip nodes. Add rigid accessories as children of those nodes. Give each accessory a local offset for its own dimensions. Grip pivots are on the palm bones. They require a prop-specific offset and pose for exact contact. The watch mounts follow the forearm at the wrist.

Use `player.set_grip("Left", 0.6)` for a partial grasp or `player.flex("Right", &"Index", 0.0)` to extend the right index. The five digit names are Index, Middle, Ring, Little and Thumb. The four fingers each have a metacarpal base plus three phalanges. The thumb has a base and two phalanges. Each side has a wrist and a palm for 21 hand bones per side.

## In the game

Party guests use this model through `scripts/visitor.gd`. Walking, seating, head turns and arm movements are computed from each guest's pose messages. The hands target the visible props. During a remote pool shot, `scripts/cue_player.gd` takes over and positions a second copy at the rail. Jules and other computer-controlled characters keep their own models.

The mirror and Party players share the distance-based gait in `scripts/walk_cycle.gd`. Run `godot --headless --path . --script dev/player/walk_check.gd` to measure sole contact, changes of direction and ankle reach. If the shoes change, update the sole profile used to roll the ankle from heel to toe.

![Walking in classic frames and aviators](walk.gif)

`scripts/eyewear.gd` generates each frame once and attaches it to the head. The portraits below show the seven pairs and a side view of the first pair. Run `godot --path . --resolution 1200x750 --script dev/player/style_review.gd` to update the eyewear and step sheets.

![Seven sunglasses styles and a profile view](sunglasses.png)

**Sunglasses gesture.** `scripts/shade_motion.gd` moves the right or left hinge and drives the Party avatar's arm. `scripts/shade_view.gd` uses the same fitted grip on the camera hand and aligns the nearest lens with the view. Press **K** again during the gesture to reverse it. The saved worn flag is the intended final state. Party visitors animate when they receive the change.

![Sunglasses from the player's view and another guest's view](sunglasses-gesture.gif)

Run `python dev/player/fit_shades.py` with NumPy to regenerate `scripts/shade_grip.gd`. Run `godot --headless --path . --script dev/player/shade_check.gd` to compare both hands across all seven pairs and write the two temple meshes. Then run `blender --background --factory-startup --python-exit-code 1 --python dev/player/shade_contact.py` to test the open and closed poses against both meshes. Use the same Godot command without `--headless` for contact sheets, or append `-- --loop` for the animation frames.

The penthouse mirror and all three fitting views use this model. `scripts/appearance.gd` validates the fourteen integers stored in `user://appearance.json`. The first five values preserve older profiles. Jacket, pants, hat and neckwear follow the original shirt field. Hairstyle, facial hair and dye come next, followed by the selected sunglasses and whether they are on. Five- and nine-value saves open bald and clean-shaven. All earlier profiles, including twelve-value saves, start without sunglasses. The editor previews changes locally. Applying a look updates first-person skin, cuffs and sleeves and sends the saved values with the Party pose. Skin uses `scripts/complexion.gdshader`. Each player has independent eye, lip, nail and cloth colors. Preserve material names when editing the face.

`scripts/wardrobe.gd` shares garment geometry across players. The Hat and Tailoring mounts follow the head and chest. `scripts/millinery.gd` and `scripts/tailoring.gd` generate the hats, jackets and neckwear. `scripts/wardrobe.gdshader` uses the original skin weights and additional bind coordinates for patterned shirts, sleeves and trousers. Keep item indices stable when adding choices.

Equipping a jacket switches the loose skinned shirt to a fitted shirt front and collar generated by `Tailor.shirtfront`. Its pattern follows the same opening as the lapels and fits 16 mm behind the outer chest. The fitted shirt uses the selected color and stripe. The full sleeves are covered, so only the cuff meshes are needed under the skinned `SuitSleeves`. Removing the jacket restores the loose shirt. The jacket body and fitted shirt both follow the chest. The collar opens when no tie is selected.

The watch rests 20 mm behind the wrist joint. A wristwatch draws the left cuff and sleeve back 40 mm. `WristSkin` fills the exposed section. The first-person forearm switches between a wool and a linen surface while retaining the linen cuff. Removing the watch or using a pocket watch restores the default fit.

![Shirt fit at the neckline, shoulders and cuffs](layer_poses.png)

Run `godot --headless --script dev/dressing_check.gd` for the suite route, inputs and persistence. Run `godot --script dev/wardrobe_check.gd` for the clothing controls and fitting views. Use `-- --preview --dressing` to render the wardrobe tour.

## Hair and facial hair

Run `blender --background --factory-startup --python-exit-code 1 --python dev/player/barber.py` from the project root to build `barber.blend` and `art/player/grooming.glb`. Each mesh has its origin at its own head attachment. The seven cuts have separate versions for wearing a hat. The seven facial-hair meshes share the chin attachment. The scalp and cheek share head-space coordinates for the taper in front of the ear. The shade at the nape is independent of beard selection. Each sweep in Blender breaks into finer sections with staggered tips and softened normals. The shader reads shading, density and strand type from the vertex colors and follows the sweep of each lock with UVs. Each player has independent hair and beard materials. Run `dev/player/hair_review.gd` in Godot to render [front](hair0.png), [side](hair1.png), [hat](hair2.png), [sideburn](hair3.png), [rear](hair4.png) and [color](hair5.png) comparisons.

## First-person hands

![First-person grips](first_person.png)

`hand_asset.py` extracts RightHand from the finished player, preserving its skin weights, nails and 21 joints. The camera uses `art/player/royale_hand.glb` for both sides and mirrors the left wrist frame. The wardrobe controls the complexion and sleeves. `scripts/hand_pose.gd` applies the 28 profiles in `art/player/grips.json` and provides fingertip positions to the animated props. The cards blend between full and half stacks during a shuffle. Glasses reach the coaster before the fingers open. The lighter thumb follows three fitted rotations around the wheel while the supporting fingers keep their hold. The hand mesh stores nail, joint fold and knuckle shading masks in its vertex colors.

After changing the player's hand, rebuild from the project root with Python, NumPy and SciPy. The game reads the fitted poses directly. Edit the prop surfaces in `fit_grips.py` if prop dimensions change. The fitter uses millimetres and writes the wrist transforms in metres.

```sh
python dev/player/fit_grips.py
godot --headless --path . --import
godot --headless --path . --script dev/hand_check.gd
blender --background --factory-startup --python-exit-code 1 --python dev/player/grip_contact.py
godot --headless --path . --script dev/player/motion.gd
blender --background --factory-startup --python-exit-code 1 --python dev/player/check_motion.py
python dev/player/measure.py
```

The Blender tests check the skin for self-intersections in the generated grips and sampled animation frames. They exclude the inset nails. The clearance report compares the fingers and palm with simplified prop surfaces. Small negative values indicate contact overlap in millimetres. The shuffle check uses all 52 card transforms in each hand’s grip frame. It measures the closest point on the thumb and on the four fingers as a group. It allows up to 1.5 mm of overlap and 1 mm of clearance at each contact.

To inspect the rendered interactions, run `godot --path . --script dev/player/camera.gd`, then `godot --headless --path . --script dev/player/inspect.gd`.

## Build and check

Run from the project root using Blender 5.1 and Godot 4.6. The build writes the game GLB and editable Blender file again. Save any manual edits separately first.

```sh
blender --background --factory-startup --python-exit-code 1 --python dev/player/adapt.py
blender --background --factory-startup --python-exit-code 1 --python dev/player/contact.py
blender --background --factory-startup --python-exit-code 1 --python dev/player/review.py
blender --background --factory-startup --python-exit-code 1 --python dev/player/closeup.py
python dev/player/fit_grips.py
godot --headless --path . --import
godot --headless --path . --quit-after 60 --script dev/player/check.gd
godot --headless --path . --script dev/player/visit.gd
godot --path . --resolution 1664x1040 --script dev/player/tailoring_review.gd
godot --headless --path . --script dev/hand_check.gd
```

To check the shirt and jacket, run `godot --headless --path . --script dev/player/cloth_probe.gd`, then `blender --background --factory-startup --python-exit-code 1 --python dev/player/layer_contact.py`. This samples the actual mesh vertices with the Godot skin weights and checks the fitted shirt, cuffs and jacket for triangle intersections. The 143 poses cover standing, full reach, watch, table, cards and all six glasses at three fill levels. The intermediate file `layer-test.dat` is local. Run `godot --path . --resolution 1376x860 --script dev/player/layer_poses.gd` to render close-ups.

The Blender test reimports the GLB and checks the hand skin at 41 positions on the grip slider. Nails intentionally sit in the fingertip surface. The Godot test checks the skin bindings, weight sums, finger independence, pose reset, attachment motion and separate pieces. The grip test covers the supplied grip curve. Arbitrary joint combinations and contact with props require their own checks.

The visit test runs a local guest through the lobby, drinks, watches, walking, card tables and pool. Omit `--headless` to save the views as `dev/player/game_*.png`. The two-client test is `dev/gestures_check.gd`, run once with `-- host` and concurrently with `-- guest`.
