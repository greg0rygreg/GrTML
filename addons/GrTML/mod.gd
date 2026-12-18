## Mod class used for Gregory Thedore's Mod Loader
##
## Folder format:
## [codeblock lang=text]
## user://
## └─mods
##   ├─YourMod
##   │ ├─asset1.tscn
##   │ ├─asset1.gd
##   │ ├─asset2.png
##   │ ├─manifest.json
##   │ └─main.gd
##   └─AnotherMod
##     ├─assets.pck
##     ├─manifest.json
##     ├─icon.png
##     └─main.gd
## [/codeblock]
## Clarification: [code]icon.png[/code] and [code]assetX.YZW[/code] are optional (handled by the game and by the mod, respectively), [code]main.gd[/code] and [code]manifest.json[/code] are required (both handled by the modloader)
extends Node
class_name GrTM

## The manifest of your mod, automatically set by GrTML
var manifest: Dictionary = {
  "name": "Mod Name Here",
  "author": "Team or Author Name Here",
  "codename": "TeamOrAuthorNameHere-ModNameHere",
  "semver": [0,0,0],
  "description": "Mod Description Here. List what you can do with it",
  "conflicts": []
}
## Same as [code]GrTML.Logging[/code]
var Logging := GrTML.Logging

## Same as [code]get_tree().root[/code]
@onready var troot := get_tree().root
## The folder where your mod lives
@onready var mod_folder: String = get_script().resource_path.get_base_dir()
