package com.pearemichael.frankenstein.localai

import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot

/**
 * Gen19 Android bridge. The first milestone proves the pinned Godot and LiteRT-LM
 * artifacts resolve together; model lifecycle and inference are added only after
 * native ABI and APK asset feasibility have been measured.
 */
class GodotAndroidPlugin(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName() = BuildConfig.GODOT_PLUGIN_NAME

    @UsedByGodot
    fun runtimeBuildStatus(): String = "LiteRT-LM Android 0.20.1 dependency linked"
}
