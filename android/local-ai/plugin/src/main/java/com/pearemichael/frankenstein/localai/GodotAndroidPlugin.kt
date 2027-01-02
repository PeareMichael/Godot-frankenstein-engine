package com.pearemichael.frankenstein.localai

import android.os.Build
import android.os.StatFs
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Contents
import com.google.ai.edge.litertlm.Conversation
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.coroutines.coroutineContext
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Gen19 local runtime bridge.
 *
 * Model preparation, Engine initialization, generation, cancellation and close are
 * serialized on one background executor. The model is never loaded from an APK
 * asset directly: the bundled bytes are verified and atomically copied to filesDir,
 * then LiteRT-LM receives that absolute filesystem path.
 */
class GodotAndroidPlugin(godot: Godot) : GodotPlugin(godot) {
    companion object {
        private const val MODEL_ASSET_PATH = "models/SmolLM2_135M_Instruct.litertlm"
        private const val MODEL_FILENAME = "SmolLM2_135M_Instruct.litertlm"
        private const val MODEL_SIZE_BYTES = 142_819_328L
        private const val MODEL_SHA256 = "ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37"
        private const val STORAGE_SAFETY_BYTES = 96L * 1024L * 1024L
    }

    private val executor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "Frank-LiteRT-LM").apply { isDaemon = true }
    }
    private val dispatcher = executor.asCoroutineDispatcher()
    private val scope = CoroutineScope(SupervisorJob() + dispatcher)

    @Volatile private var modelStatus = "not_started"
    @Volatile private var modelProgress = 0
    @Volatile private var modelPath = ""
    @Volatile private var runtimeStatus = "not_initialized"
    @Volatile private var lastResponse = ""
    @Volatile private var lastError = ""

    private var engine: Engine? = null
    private var conversation: Conversation? = null
    private var generationJob: Job? = null

    override fun getPluginName() = BuildConfig.GODOT_PLUGIN_NAME

    @UsedByGodot
    fun runtimeBuildStatus(): String = "LiteRT-LM 0.20.1 / Godot 4.8 bridge (arm64-v8a inference)"

    /**
     * The published LiteRT-LM Android AAR ships its JNI engine for arm64-v8a.
     * Keep the Godot game usable on armeabi-v7a, but do not initialise a native
     * engine whose JNI library is absent; Frank's deterministic reply remains
     * available as the provider fallback.
     */
    @UsedByGodot
    fun isInferenceSupported(): Boolean = Build.SUPPORTED_ABIS.any { it == "arm64-v8a" }

    @UsedByGodot
    fun prepareBundledModel() {
        if (modelStatus == "preparing" || modelStatus == "ready") return
        modelStatus = "preparing"
        scope.launch {
            modelProgress = 0
            lastError = ""
            try {
                val hostActivity = activity ?: error("Godot Android activity is not attached.")
                val modelDirectory = File(hostActivity.filesDir, "models")
                if (!modelDirectory.exists() && !modelDirectory.mkdirs()) {
                    error("Could not create private model directory.")
                }
                val finalFile = File(modelDirectory, MODEL_FILENAME)
                if (finalFile.isFile && finalFile.length() == MODEL_SIZE_BYTES && sha256(finalFile) == MODEL_SHA256) {
                    modelPath = finalFile.absolutePath
                    modelProgress = 100
                    modelStatus = "ready"
                    return@launch
                }

                val storage = StatFs(hostActivity.filesDir.absolutePath)
                val requiredBytes = MODEL_SIZE_BYTES + STORAGE_SAFETY_BYTES
                if (storage.availableBytes < requiredBytes) {
                    error("Insufficient private storage: need at least $requiredBytes bytes free.")
                }

                val temporaryFile = File(modelDirectory, "$MODEL_FILENAME.tmp")
                if (temporaryFile.exists()) temporaryFile.delete()
                val digest = MessageDigest.getInstance("SHA-256")
                var copiedBytes = 0L
                hostActivity.assets.open(MODEL_ASSET_PATH).use { input ->
                    FileOutputStream(temporaryFile).use { output ->
                        val buffer = ByteArray(1024 * 1024)
                        while (true) {
                            val count = input.read(buffer)
                            if (count < 0) break
                            output.write(buffer, 0, count)
                            digest.update(buffer, 0, count)
                            copiedBytes += count
                            modelProgress = ((copiedBytes * 100L) / MODEL_SIZE_BYTES).toInt().coerceIn(0, 99)
                        }
                        output.fd.sync()
                    }
                }

                val actualHash = digest.digest().joinToString("") { "%02x".format(it) }
                if (copiedBytes != MODEL_SIZE_BYTES || actualHash != MODEL_SHA256) {
                    temporaryFile.delete()
                    error("Bundled model integrity check failed (bytes=$copiedBytes, sha256=$actualHash).")
                }
                if (finalFile.exists() && !finalFile.delete()) {
                    temporaryFile.delete()
                    error("Could not replace the previous invalid model file.")
                }
                if (!temporaryFile.renameTo(finalFile)) {
                    temporaryFile.delete()
                    error("Could not atomically install the verified model file.")
                }
                modelPath = finalFile.absolutePath
                modelProgress = 100
                modelStatus = "ready"
            } catch (exception: Exception) {
                modelStatus = "error"
                lastError = exception.message ?: exception.javaClass.simpleName
            }
        }
    }

    @UsedByGodot
    fun getModelStatus(): String = modelStatus

    @UsedByGodot
    fun getModelProgress(): Int = modelProgress

    @UsedByGodot
    fun getModelPath(): String = modelPath

    @UsedByGodot
    fun initializeLocalModel() {
        if (runtimeStatus == "ready" || runtimeStatus == "initializing") return
        runtimeStatus = "initializing"
        scope.launch {
            if (modelStatus != "ready" || modelPath.isBlank()) {
                runtimeStatus = "error"
                lastError = "The bundled model has not been prepared and verified."
                return@launch
            }
            runtimeStatus = "initializing"
            lastError = ""
            try {
                val hostActivity = activity ?: error("Godot Android activity is not attached.")
                val candidate = Engine(
                    EngineConfig(
                        modelPath = modelPath,
                        backend = Backend.CPU(),
                        cacheDir = hostActivity.cacheDir.absolutePath
                    )
                )
                candidate.initialize()
                engine = candidate
                try {
                    conversation = candidate.createConversation(
                        ConversationConfig(
                            systemInstruction = Contents.of(
                                "You are Frank, a curious autonomous resident in a persistent natural world. " +
                                "Use only the observations and memories supplied in each message. " +
                                "Do not claim to have performed actions or changed the world."
                            )
                        )
                    )
                    runtimeStatus = "ready"
                } catch (exception: Exception) {
                    candidate.close()
                    engine = null
                    throw exception
                }
            } catch (exception: Exception) {
                runtimeStatus = "error"
                lastError = exception.message ?: exception.javaClass.simpleName
            }
        }
    }

    @UsedByGodot
    fun getRuntimeStatus(): String = runtimeStatus

    @UsedByGodot
    fun sendPrompt(prompt: String) {
        if (prompt.isBlank()) return
        if (runtimeStatus != "ready") {
            lastError = "Local model is not ready."
            return
        }
        runtimeStatus = "queued"
        scope.launch {
            val activeConversation = conversation ?: run {
                runtimeStatus = "error"
                lastError = "Local conversation is unavailable."
                return@launch
            }
            lastResponse = ""
            lastError = ""
            runtimeStatus = "generating"
            generationJob = coroutineContext[Job]
            try {
                activeConversation.sendMessageAsync(prompt).collect { chunk ->
                    lastResponse += chunk.toString()
                }
                runtimeStatus = "ready"
            } catch (exception: Exception) {
                if (exception !is kotlinx.coroutines.CancellationException) {
                    lastError = exception.message ?: exception.javaClass.simpleName
                    runtimeStatus = "error"
                } else {
                    runtimeStatus = "ready"
                }
            } finally {
                generationJob = null
            }
        }
    }

    @UsedByGodot
    fun cancelGeneration() {
        scope.launch {
            conversation?.cancelProcess()
            generationJob?.cancel()
        }
    }

    @UsedByGodot
    fun getLastResponse(): String = lastResponse

    @UsedByGodot
    fun getLastError(): String = lastError

    @UsedByGodot
    fun closeLocalModel() {
        if (runtimeStatus == "closed" || runtimeStatus == "closing") return
        runtimeStatus = "closing"
        scope.launch {
            try {
                generationJob?.cancel()
                conversation?.cancelProcess()
                while (generationJob?.isActive == true) delay(100)
                val activeConversation = conversation
                val activeEngine = engine
                conversation = null
                engine = null
                try {
                    activeConversation?.close()
                } finally {
                    activeEngine?.close()
                }
                runtimeStatus = "closed"
            } catch (exception: Exception) {
                lastError = exception.message ?: exception.javaClass.simpleName
                runtimeStatus = "error"
            }
        }
    }

    private fun sha256(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buffer = ByteArray(1024 * 1024)
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                digest.update(buffer, 0, count)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}
