@tool
extends EditorPlugin

func _enable_plugin() -> void:
  add_autoload_singleton("Modloader", "res://addons/GTML/modloader.gd")

func _disable_plugin() -> void:
  remove_autoload_singleton("Modloader")
