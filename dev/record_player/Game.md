# Royale Records in Godot

Open `Blender.blend` for the R66 and `Records.blend` for all three pressings and sleeves. Both files have packed textures. The copies in the game come from the seven GLBs in `art/records/`. Each pressing has a spindle hole, raised rim, its own track bands and label, and an illustrated sleeve that opens on the left.

Run `jackets.py` with Python and Pillow on Windows to regenerate the artwork. Run Blender 5.1 in the background from the project root to rebuild the pressings and export the game models. This replaces `Records.blend` and the exported GLBs. It reads the original R66 from `Blender.blend`.

```
blender --background --factory-startup --python-exit-code 1 --python dev/record_player/game_assets.py
godot --headless --import
godot --headless --script dev/record_player_check.gd --quit-after 280
```

The R66 export combines the stationary parts, keeps the platter and two tonearm pivots, moves the rest to the parked position and leaves the LP separate. Godot uses the same pivot hierarchy for both consoles. `scripts/turntable.gd` loads pressings and sleeves in soundtrack order, handles the hand animation and drives the platter and arm from playback time. `dev/record_player_views.gd` captures the sequence in both rooms when run with a graphical display.
