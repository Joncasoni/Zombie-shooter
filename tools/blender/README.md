# Bandrunner

Open Bandrunner.blend in Blender 4.3 or later to edit the beveled pieces. The source uses three collections, Frame, Slide and Magazine. All parts share one origin. Positive Y is forward and positive Z is up in Blender. Godot places the magazine pivot at the hand anchor.

The checked-in GLB is the runtime mesh. Godot needs no Blender installation to play. The sight, grip, slide and magazine are built in Blender. Godot drives the existing animations, adds the live rear gauge and applies the local triplanar surface finish.

To regenerate the original editable model and GLB from the construction script, run the following in the project root. This replaces both files, including manual edits.

```sh
blender --background --factory-startup --python-exit-code 1 --python tools/blender/bandrunner.py
```

To export saved edits without replacing the Blender source, run the following from the project root.

```sh
blender -b tools/blender/Bandrunner.blend --python-exit-code 1 -P tools/blender/export_bandrunner.py
```

The exporter combines pieces by collection and material, preserving a single surface for every named part. Check the game, aim, reload, wall rack and vending display after export.

The textures patina.webp, scuffs.webp and metal_normal.webp in art/armory are adapted from [ambientCG Metal 001](https://ambientcg.com/a/Metal001), licensed under [CC0](https://docs.ambientcg.com/license/). Color and roughness were remapped for the painted casing. All three maps are resized to 768 pixels square.
