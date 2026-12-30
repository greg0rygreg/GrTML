@icon("res://addons/GrTML/icon.png")
extends Node

# configurables
## Mods folder location[br]
## Default: [code]user://mods[/code]
const MODS_DIR: String = "user://mods"



# code
const manifest: Dictionary = {
  "name": "Gregory Thedore\'s Modloader",
  "author": "greg0rygreg",
  "codename": "greg0rygreg-GrTML",
  "semver": [0,6,2],
  "description": "Barebones-ish modloader for Godot"
}
var loadedmods: Dictionary[String, GrTM]
var _modsfolder := DirAccess.open(MODS_DIR)

signal all_done
signal mod_loaded(mod: GrTM)
signal mod_unloaded(mod: GrTM)

## Logging class used for logging things to the console
class Logging:
  ## Logging levels: information, debug info, warnings and errors
  enum Levels {
    INFO,
    DEBUG,
    WARNING,
    ERROR
  }

  ## Logs to console
  ##
  ## [code]force_print[/code] forces the function to print whatever it took as parameters
  ## independent of other sources (such as [code]--grtlog-debug[/code] or [code]--grtlog-nowarn[/code])
  static func write(what: String, manifest: Dictionary, level: Levels = Levels.INFO, force_print: bool = false) -> void:
    if !force_print:
      if "--grtlog-debug" not in OS.get_cmdline_user_args() and level == Levels.DEBUG: return
      if "--grtlog-nowarn" in OS.get_cmdline_user_args() and level == Levels.WARNING: return
    
    print_rich("%s[b]%s[/b] | %s (%s) :: %s%s" % [
      ["", "[color=cyan]", "[color=yellow]", "[color=red]"][level as int],
      ["INFO", "DEBUG", "WARN", "ERROR"][level as int],
      manifest.name,
      manifest.codename,
      what,
      "[/color]" if (level as int) else ""
    ])

func _ready() -> void:
  # wait for every node in root to get ready
  await get_parent().ready

  # check for no mods mode
  if "--no-mods" in OS.get_cmdline_user_args():
    Logging.write("No Mods enabled :(", manifest, Logging.Levels.DEBUG, true)
    return

  Logging.write("Hello world! Mods directory is currently set to %s" % MODS_DIR, manifest)

  # signal shenanigans
  mod_loaded.connect(func(mod: GrTM): loadedmods[mod.manifest.codename] = mod)
  mod_unloaded.connect(func(mod: GrTM): mod.queue_free())
  all_done.connect(func(): loadedmods.make_read_only())

  # check for null mods folder
  if _modsfolder == null:
    DirAccess.make_dir_absolute(MODS_DIR)
    _modsfolder = DirAccess.open(MODS_DIR)

  # get every mod in modsloc
  var mods := _modsfolder.get_directories()
  for modfolder: String in mods:
    # check for disabled mods
    if modfolder.begins_with("_"):
      Logging.write("%s starts with underscore (means disabled); skipped" % MODS_DIR.path_join(modfolder), manifest, Logging.Levels.DEBUG)
      continue

    var mod := DirAccess.open(MODS_DIR.path_join(modfolder))

    # check for manifest.json
    if !mod.file_exists("manifest.json"):
      Logging.write("%s doesn't have a manifest.json; skipped" % MODS_DIR.path_join(modfolder), manifest, Logging.Levels.WARNING)
      continue

    # check for mods with no mods
    if !mod.file_exists("main.gd"):
      Logging.write("%s doesn't have a main.gd; skipped" % MODS_DIR.path_join(modfolder), manifest, Logging.Levels.WARNING)
      continue

    # check for correct classes
    var mod_script: GDScript = load(MODS_DIR.path_join(modfolder).path_join("main.gd"))
    if mod_script.get_base_script() == null or mod_script.get_base_script().get_global_name() != "GrTM":
      Logging.write("%s is not of type GrTM; skipped" % MODS_DIR.path_join(modfolder), manifest, Logging.Levels.WARNING)
      continue

    # load mod
    var mod_instance: GrTM = mod_script.new()

    # inject some variables into the mod's code
    var mod_mnf := FileAccess.open(MODS_DIR.path_join(modfolder).path_join("manifest.json"), FileAccess.READ)
    mod_instance.manifest = JSON.parse_string(mod_mnf.get_as_text())
    
    if mod_instance.manifest.codename in loadedmods:
      Logging.write("%s is already loaded or has a duplicate codename; skipped", manifest, Logging.Levels.WARNING)
      mod_mnf.close()
      mod_instance.queue_free()
      continue
    
    # yeah....
    for i in range(len(mod_instance.manifest.semver)):
      mod_instance.manifest.semver[i] = int(mod_instance.manifest.semver[i])
    mod_mnf.close()
    mod_instance.manifest.make_read_only()
    mod_instance.mod_folder = MODS_DIR.path_join(modfolder)

    # tell everyone a mod has prepared for instantiation
    mod_loaded.emit(mod_instance)
    Logging.write("Prepared %s" % mod_instance.manifest.codename, manifest, Logging.Levels.DEBUG)

  # check for conflicts
  var tounload: Array[String]
  for mod: GrTM in loadedmods.values():
    for conflict: String in mod.manifest.get("conflict", []):
      if conflict in loadedmods:
        Logging.write("%s conflicts with %s, resolve ASAP (unload pending on second mod)" % [conflict, mod.manifest.codename], manifest, Logging.Levels.ERROR)
        tounload.append(mod.manisfest.codename)
  for mod: String in tounload:
    mod_unloaded.emit(loadedmods[mod])
    loadedmods.erase(mod)

  # tell everyone a mod has instantiated
  for mod: GrTM in loadedmods.values():
    Logging.write("Loaded %s" % mod.manifest.codename, manifest)
    get_tree().root.add_child(mod)

  all_done.emit()
  Logging.write("Done loading :D GLHF", manifest)
