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

## Relay Nine creatures

Run from the project root with Blender 4.3.2. This rebuilds the five editable models and runtime exports, overwriting hand edits.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/brood.py -- hunter siphon warden needleback oracle
godot --headless --editor --quit
godot --headless --script tests/brood.gd
```

The 14 rigid segments use parent transforms for animation. Keep their names and origins intact. The first UV channel stores the tissue palette index in U. Each runtime segment uses one surface, with shared geometry and a per-creature shader material for attack flashes and death fades.

The ten round concepts are separate studies. To rebuild their models and PNG previews under the ignored Blender source directory, run the following with a graphical display available.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/brood.py -- boss0 boss1 boss2 boss3 boss4 runner0 runner1 runner2 runner3 runner4
godot --rendering-method gl_compatibility --resolution 832x960 --script tools/blender/preview_brood.gd
```

The concept numbers in the presentation start at one. The Blender filenames start at zero. Needleback (runner3) and Eclipse Oracle (boss0) have playable variants with extra rig segments. The other eight are reserved for future maps. All ten preview models can still be regenerated.

## Station architecture

Rebuild these five editable assets and their exports from the project root with Blender 4.3.2. This overwrites manual changes to the generated files.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- bulkhead intake luminaire orrery transom
godot --headless --editor --quit
godot --headless --script tests/architecture.gd
```

Both leaves of each bulkhead share one model. The second leaf rotates 180 degrees about the vertical axis. For the air return, Frame is the stationary housing, Slide rotates at the fan hub and Magazine is one of the three removable panels. The station kit batches each assembly by joint and shares it across all placements. Finish colors and emissive masks come from the named Blender materials. Collision, labels and repair state stay in Godot.

## Relay Nine lighting

Rebuild the breaker lamp and scatter profile with `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- guide`, then run `godot --headless --import` and `godot --headless --script tests/architecture.gd`. Frame holds the housing and light pipes. Slide is a separate two-meter-wide vertical plane anchored at its top center. The shader uses its local coordinates for the taper and fade.

## Pickup models

Run `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- drops` to rebuild the rewards. In drops.blend, isolate Frame for Infinite Ammo, Slide for Plasma Sword, Magazine for Max Ammo or Pump for the shared floor projection. All four use the same local origin. Import in Godot, then open `tests/preview_drops.tscn` with F6 for a 25-second collection test.

## Cyber Grenades

Run `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- capacitor` and import in Godot. The Frame collection contains the capsule shared by the vending hologram and projectile. Slide contains the discharge shell.

## Ranger armor

Run `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- ranger` to rebuild the armor. In ranger.blend, isolate Frame for the chest and neck seal, Slide for the helmet, Magazine for a shoulder cup and Pump for the pressure pack. The torso and pack use a one-meter mount height. Helmet and shoulder geometry use local joint origins. Use F6 on `tests/preview_armor.tscn` to inspect both loadouts in solo.

## Gun Game weapons

The editable sources are longwatch.blend, starfall.blend, arcstring.blend and sundering.blend. To rebuild all four from the construction scripts, run the command below at the project root. This overwrites manual edits to these four assets.

```sh
blender --background --factory-startup --python-exit-code 1 --python tools/blender/forge.py -- longwatch starfall arcstring sundering
```

The sight heights are 145 mm for Longwatch, 155 mm for Starfall and 104 mm for Arcstring. The bow uses Slide for the string and Magazine for the arrow. Its string tips sit 210 mm forward of the origin. Sundering attaches at the fist and uses the existing sword swing.

## Relay Nine pass 17

Open `strikes.blend` alongside the linked Hunter, Siphon and Warden source files.
Frames 1–27 drive the existing segmented GLB rigs. Frame 13 marks contact.
After editing and saving the keys, bake the rotations from the repository root with

```sh
blender -b tools/blender/strikes.blend --python-exit-code 1 -P tools/blender/strikes.py -- --bake-only
```

Running the script without --bake-only rebuilds the Blender scene from the
original keys and replaces any manual edits. Use F6 on `tests/preview_strikes.tscn`
in Godot to see the three attacks together on the Watch Floor.

## Relay Nine pass 18

Open `impacts.blend` with its five linked creature files. The six upper-body
joints use additive rotations over walking and strikes. Frame 4 is the
chest peak. Arms and skull settle later. Save the keys and run

```sh
blender -b tools/blender/impacts.blend --python-exit-code 1 -P tools/blender/impacts.py -- --bake-only
```

The script uses the shared baker in strikes.py. Omitting --bake-only replaces
the editable file with the original poses. Use F6 on tests/preview_impacts.tscn
to inspect single hits and short bursts at 40% speed.

## Relay Nine pass 19

Open `falls.blend` beside the five linked species files to adjust the chest,
head and arm rotations. Frame 16 marks the landing. From the project root run

```sh
blender -b tools/blender/falls.blend --python-exit-code 1 -P tools/blender/falls.py -- --bake-only
```

Omitting --bake-only regenerates the original poses and replaces manual edits.
Godot blends from the last live pose, mirrors the fall, moves the hips and
solves the legs. Use F6 on tests/preview_falls.tscn to inspect falls from
attack poses at 70% speed. Each cycle reverses the fall direction.

## Relay Nine pass 20

The Power Hall alternator uses four concentric meshes in art/dynamo.glb.
The Rotor, Copper and Flux objects pivot around their shared origin. Rim
stays still. Godot drives speed and light from the breaker state.

To regenerate the original Blender file and GLB from the project root run

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/dynamo.py
```

This replaces manual edits. To keep edits, export the scene from Blender
as GLB with modifiers applied and Y up. Preserve the four object names.
Run tests/preview_grid.tscn with F6 for the nine-second power cycle.

## Relay Nine pass 21

The three exterior antennas share art/uplink.glb. Mast is stationary.
Fork steers horizontally and Dish tilts around the same pivot at 9.8 metres.
To regenerate both files from the project root run

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/uplink.py
```

This replaces manual edits. To preserve edits, export uplink.blend as GLB
with Y up and the three original object names. Run tests/preview_uplink.tscn
with F6 and press F4 to cycle between Sunrise Deck, Radar Ops and Garrison.

## Relay Nine pass 22

The discharge scene contains six muzzle profiles, a tapered wake, sparks
and an impact wave. Meshes intentionally share an origin. Isolate one in
Blender to edit it. Local +Y becomes forward in Godot. UV X controls the
white core and UV Y controls additive intensity before glTF conversion.

To rebuild the original .blend and .glb from the project root run

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/discharge.py
```

This replaces manual edits. To preserve edits export art/discharge.glb
from Blender with Y up and the original object names. In Godot use F6 on
tests/preview_discharge.tscn. Use the arrow keys to browse the weapons
and Space to replay. The preview advances shots at 24% of normal speed.

## Relay Nine pass 23

Both camera and player models use the same fist-centred field knife and
survival sabre. The Gun Game final stage still uses Sundering. Use F6 on
tests/preview_melee.tscn to alternate the two new weapons in slow motion.

To regenerate both original sources and game meshes from the project root run

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- fieldknife sabre
```

This replaces hand edits. To export edits directly, open the corresponding
.blend and run tools/blender/export_asset.py on the saved file.

## Vent entries (pass 24)

Open breaches.blend beside the five linked creature sources. Frame 9 marks the foot plant and frame 19 returns to neutral. After editing the keys, run the following from the project root.

```sh
blender -b tools/blender/breaches.blend --python-exit-code 1 -P tools/blender/breaches.py -- --bake-only
godot --headless --import
godot --headless --script tests/breaches.gd
```

The runtime adds these poses to the chase and handles the distance to the vent. The intake's Pump group is the moving grille and Slide is the rotating fan. Rebuild the intake from source with `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- intake` before importing if you edit intake.py.

## Directional falls (pass 25)

Edit the five linked rigs in reversals.blend. Frame 16 shares the contact marker used by falls.blend. Bake the saved keys with the first command. The second command rebuilds the film mesh from its seeded source. UV.x gives the radius of each bead and UV.y distinguishes the main pool from spatter.

```sh
blender -b tools/blender/reversals.blend --python-exit-code 1 -P tools/blender/reversals.py -- --bake-only
blender -b --factory-startup --python-exit-code 1 -P tools/blender/ichor.py
godot --headless --import
godot --headless --script tests/reversals.gd
```

## Vent downlights (pass 26)

Rebuild the split diffuser and its armored housing from the project root with
`blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- eyebrow`.
Run `godot --headless --import` before opening tests/preview_light.tscn. The light is mounted in local vent space so it follows the orientation of the grille. The crosslight and contact shaders reuse the existing normalized Guide profile. The profile's local X spans -1 to 1 and local Y spans -1 to 0.

## Long Range gallery (pass 26B)

Run `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- gallery` from the project root, then `godot --headless --import`. The origin sits on the underside of the balcony. The two trays share one frame mesh after station batching. Inspect Long Range in tests/preview_light.tscn with power off and on.

## Service finishes (pass 27)

The Pip-9, Bandrunner and bulkhead use their original editable Blender sources. Export with the commands below from the project root. The exporters run finish_masks.py on the in-memory copy before joining by material. Do not save that converted copy over the source.

```sh
blender -b tools/blender/pip9.blend --python-exit-code 1 -P tools/blender/export_asset.py
blender -b tools/blender/Bandrunner.blend --python-exit-code 1 -P tools/blender/export_bandrunner.py
blender -b tools/blender/bulkhead.blend --python-exit-code 1 -P tools/blender/export_asset.py
godot --headless --import
godot --headless --script tests/service.gd
```

UV0.x encodes the finish ID and whether the face came from a bevel modifier. UV0.y gives each original part a stable texture offset. Keep the class table in sync with service.gdshader when adding a paint. The material shader projects patina and scuffs in local space. The rack copy undoes the quarter-turn used by Outfitter so the markings stay in place.
