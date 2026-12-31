# Dead Signal graphics workflow

Use Blender for all graphics updates. Author 3D shapes, material assignments and rigged parts in Blender. Keep editable sources in tools/blender and export game assets as GLB under art. Keep Godot responsible for game logic, HUD, live shaders and runtime animation. When working on UI or effects, use Blender for any rendered assets and check the final composition in Godot.

Keep the source folder excluded from Godot import with .gdignore. Commit the exported model and its .import file. Preserve gameplay and interaction anchors during art passes. Verify the result in the game, including first-person and world views when applicable.
