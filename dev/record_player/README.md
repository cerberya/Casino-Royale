# Royale R66

Open **Compare.html** for four matched views. Click an image to magnify the same area in both renders. Choose **Slider** to overlay them. The page loads the eight individual PNGs beside it and works offline.

In **Compare.blend**, Blender is on the left and Tripo is on the right. Orbit to inspect both models or press F12 for the studio render. The photography collection is hidden in the viewport. All materials are packed. Both cases are 458 mm wide in this scene. The Tripo copy has a uniform scale of 0.458 and retains the proportions and mesh of the original. The two decks face the same direction.

| File | Meshes | Triangles in GLB | Width × depth × height in the comparison |
| --- | ---: | ---: | ---: |
| Blender.glb | 210 | 68,775 | 458 × 379 × 135 mm |
| Tripo.glb | 1 | 76,402 | 458 × 384 × 231 mm |

**Blender.blend** contains just the individually modeled deck and its lighting. The platter and tonearm have independent pivots. Select **Platter | turn Z** in the Outliner to rotate the record, **Arm | swing Z** to move the tonearm, or **LP | lift along Z** to move the record separately. There are no animation keyframes.

**Tripo.glb** is the untouched [Tripo Studio export](https://studio.tripo3d.ai/workspace/generate/80a6251f-3849-436f-80ba-1daea57cc3f5) at its original 1 m width. The label, knobs and arm are part of the same mesh. The dark marks near the pivot and the uneven record edge are present in the generated model. The prompt and settings are in `studio.json`.

## In the game

[Game models and test instructions](Game.md) cover the R66, three new pressings and matching sleeves. The game reads the GLBs in `art/records/`.

## Source

The project’s existing `dev/.gdignore` keeps this study out of the live game. The GLBs contain only the models. To rebuild from source, run `materials.py` with Python, NumPy and Pillow on Windows for the procedural maps, then run `royale.py` in a separate Blender 5.1 background session with factory startup. The script recreates the Blender files, Blender GLB and renders in this folder using the existing Tripo GLB. Run `verify.py` in a fresh background session to check texture packing, dimensions and pivots. Rebuilding replaces local edits to the generated files.
