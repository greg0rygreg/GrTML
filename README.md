# GrTML (Gregory Thedore's Mod Loader)
Barebones-ish modloader for Godot i made as an alternative to learning [this](https://wiki.godotmodding.com/).  
Because then i know exactly how it works and so i only spend a few days fixing an obscure issue instead of a few hours learning the basics of GML...

# what is this exactly?
This is a Godot modloader. Basically, script goes in special folder, more content for XYZ game comes out

What REALLY happens is:
1. GrTML checks for subfolders in mods folder
2. If the subfolder contains a `main.gd` and a `manifest.json`, then the GDScript is loaded as a node
3. If any other mods are marked as conflicting in the manifest OR a mod with the same codename is already loaded, loading aborts
4. Extra mod-sided checks may be used to check for any abnormalities
5. The node is then stored in a globally-accessible array (`GrTML.loadedmods`)

All mods are stored in `user://mods` (`user://` being the `AppData`/`.local` directory of the game) unless defined so (you can see which folder by booting the game once and checking the printed logs)

# [Using GrTML](https://github.com/greg0rygreg/GTML/wiki)
right there bro

# TODO
- [X] How-to's (or Wiki i guess)
- [ ] ~~Dependencies (**low priority**, you can do `await GrTML.all_done` before checking for dependencies)~~ Unneeded
