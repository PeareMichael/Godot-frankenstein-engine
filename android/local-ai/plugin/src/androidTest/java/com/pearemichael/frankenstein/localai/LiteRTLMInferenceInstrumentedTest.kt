package com.pearemichael.frankenstein.localai

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Contents
import com.google.ai.edge.litertlm.Conversation
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.flow.collect
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.Executors

@RunWith(AndroidJUnit4::class)
class LiteRTLMInferenceInstrumentedTest {
    companion object {
        private const val MODEL_ASSET_PATH = "models/SmolLM2_135M_Instruct.litertlm"
        private const val MODEL_FILENAME = "SmolLM2_135M_Instruct.litertlm"
        private const val MODEL_SIZE_BYTES = 142_819_328L
        private const val MODEL_SHA256 = "ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37"
    }

    @Test
    fun bundledModelExtractsAndProducesRealCpuInference() = runBlocking {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val modelFile = File(context.filesDir, MODEL_FILENAME)
        context.assets.open(MODEL_ASSET_PATH).use { input ->
            modelFile.outputStream().use { output -> input.copyTo(output, 1024 * 1024) }
        }

        assertEquals("Bundled model size must match the pinned file", MODEL_SIZE_BYTES, modelFile.length())
        assertEquals("Bundled model hash must match the pinned file", MODEL_SHA256, sha256(modelFile))

        var engine: Engine? = null
        var conversation: Conversation? = null
        val response = StringBuilder()
        val executor = Executors.newSingleThreadExecutor()
        val dispatcher = executor.asCoroutineDispatcher()
        try {
            withTimeout(300_000L) {
                withContext(dispatcher) {
                    val candidate = Engine(
                    EngineConfig(
                        modelPath = modelFile.absolutePath,
                        backend = Backend.CPU(),
                        cacheDir = context.cacheDir.absolutePath
                    )
                )
                candidate.initialize()
                engine = candidate
                conversation = candidate.createConversation(
                    ConversationConfig(
                        systemInstruction = Contents.of("You are a concise assistant. Answer the user's prompt directly.")
                    )
                    )
                }
            }

            withTimeout(180_000L) {
                withContext(dispatcher) {
                    checkNotNull(conversation).sendMessageAsync("Reply with a short greeting.").collect { chunk ->
                        response.append(chunk.toString())
                    }
                }
            }
            assertTrue("LiteRT-LM must return non-empty generated text", response.toString().isNotBlank())
        } finally {
            try {
                withContext(dispatcher) {
                    try {
                        conversation?.cancelProcess()
                        conversation?.close()
                    } finally {
                        engine?.close()
                    }
                }
            } finally {
                dispatcher.close()
                executor.shutdown()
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
