@tool
extends EditorPlugin

var _export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
	_export_plugin = AndroidExportPlugin.new()
	add_export_plugin(_export_plugin)

func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
	_export_plugin = null

class AndroidExportPlugin extends EditorExportPlugin:
	const PLUGIN_NAME := "FrankensteinLocalAI"
	const LITERT_DEPENDENCY := "com.google.ai.edge.litertlm:litertlm-android:0.20.1"
	const COROUTINES_DEPENDENCY := "org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		var build_type := "debug" if debug else "release"
		return PackedStringArray([PLUGIN_NAME + "/bin/" + build_type + "/" + PLUGIN_NAME + "-" + build_type + ".aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray([LITERT_DEPENDENCY, COROUTINES_DEPENDENCY])

	func _get_name() -> String:
		return PLUGIN_NAME
