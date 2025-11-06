@tool
extends EditorPlugin

func _enter_tree() -> void:
	print("GPU Noise plugin enabled")

func _exit_tree() -> void:
	print("GPU Noise plugin disabled")
