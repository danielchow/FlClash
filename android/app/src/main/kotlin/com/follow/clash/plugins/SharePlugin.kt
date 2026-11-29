package com.follow.clash.plugins

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import androidx.core.content.IntentCompat
import com.follow.clash.common.Components
import com.follow.clash.common.GlobalState
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.util.UUID

internal const val SHARE_CACHE_DIR_NAME = "taildrop-share"
internal const val MAX_SHARED_TEXT_BYTES = 2 * 1024 * 1024
private const val STALE_BATCH_AGE_MS = 60L * 60L * 1000L
private const val MAX_FILE_NAME_LENGTH = 180

internal fun isAllowedShareUri(
    scheme: String?,
    authority: String?,
    ownPackageName: String,
): Boolean {
    if (!scheme.equals(ContentResolver.SCHEME_CONTENT, ignoreCase = true)) {
        return false
    }
    val auth = authority?.trim().orEmpty()
    if (auth.isEmpty()) {
        return false
    }
    if (auth.equals(ownPackageName, ignoreCase = true) ||
        auth.startsWith("$ownPackageName.", ignoreCase = true)
    ) {
        return false
    }
    return true
}

internal fun sanitizeSharedFileName(
    rawName: String?,
    extensionHint: String?,
    index: Int,
): String {
    val trimmed = rawName
        ?.substringAfterLast('/')
        ?.substringAfterLast('\\')
        ?.filter { ch -> ch.code >= 0x20 && ch.code != 0x7f }
        ?.trim()
        .orEmpty()
    val validBase = trimmed.takeIf { it.isNotEmpty() && it != "." && it != ".." }
    val safeExt = extensionHint
        ?.trim()
        ?.trimStart('.')
        ?.filter { it.isLetterOrDigit() }
        ?.take(12)
        .orEmpty()
    val candidate = when {
        validBase != null -> validBase
        safeExt.isNotEmpty() -> "shared_${index + 1}.$safeExt"
        else -> "shared_${index + 1}"
    }
    if (candidate.length <= MAX_FILE_NAME_LENGTH) {
        return candidate
    }
    val dot = candidate.lastIndexOf('.')
    if (dot in 1 until candidate.length - 1) {
        val ext = candidate.substring(dot)
        if (ext.length <= 16) {
            return candidate.substring(0, MAX_FILE_NAME_LENGTH - ext.length) + ext
        }
    }
    return candidate.take(MAX_FILE_NAME_LENGTH)
}

internal fun buildTextShareFileName(subject: String?): String {
    val base = subject
        ?.substringAfterLast('/')
        ?.substringAfterLast('\\')
        ?.filter { ch -> ch.code >= 0x20 && ch.code != 0x7f && ch !in ":*?\"<>|" }
        ?.trim()
        ?.take(48)
        ?.takeIf { it.isNotEmpty() && it != "." && it != ".." }
        ?: "shared_text"
    return if (base.endsWith(".txt", ignoreCase = true)) base else "$base.txt"
}

internal fun pruneStaleShareBatches(rootDir: File, nowMillis: Long = System.currentTimeMillis()) {
    val children = rootDir.listFiles() ?: return
    for (child in children) {
        if (child.isDirectory && nowMillis - child.lastModified() >= STALE_BATCH_AGE_MS) {
            child.deleteRecursively()
        }
    }
}

class SharePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    PluginRegistry.NewIntentListener, ActivityPluginBinding.OnSaveInstanceStateListener {
    private lateinit var channel: MethodChannel
    private lateinit var scope: CoroutineScope
    private var appContext: Context? = null

    private val pending = mutableListOf<Map<String, Any>>()
    private var taken = false
    private var activityBinding: ActivityPluginBinding? = null
    private var launchIntent: Intent? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        channel = MethodChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/share")
        channel.setMethodCallHandler(this)
        val cacheRoot = File(binding.applicationContext.cacheDir, SHARE_CACHE_DIR_NAME)
        scope.launch(Dispatchers.IO) {
            runCatching { pruneStaleShareBatches(cacheRoot) }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
        appContext = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeSharedBatches" -> {
                taken = true
                result.success(pending.toList())
                pending.clear()
            }

            else -> result.notImplemented()
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attach(binding)
        launchIntent = binding.activity.intent
    }

    override fun onSaveInstanceState(bundle: Bundle) {}

    override fun onRestoreInstanceState(bundle: Bundle?) {
        val intent = launchIntent ?: return
        launchIntent = null
        if (bundle == null) {
            receive(intent)
        }
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        attach(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() = detach()

    override fun onDetachedFromActivity() = detach()

    override fun onNewIntent(intent: Intent): Boolean = receive(intent)

    private fun attach(binding: ActivityPluginBinding) {
        detach()
        activityBinding = binding
        binding.addOnNewIntentListener(this)
        binding.addOnSaveStateListener(this)
    }

    private fun detach() {
        activityBinding?.removeOnNewIntentListener(this)
        activityBinding?.removeOnSaveStateListener(this)
        activityBinding = null
    }

    private fun receive(intent: Intent?): Boolean {
        if (intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) {
            return false
        }
        val action = intent.action ?: return false
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) {
            return false
        }
        val context = activityBinding?.activity ?: appContext ?: return false
        val uris = extractUris(intent, action)
        val text = if (uris.isEmpty() && action == Intent.ACTION_SEND) {
            extractSharedText(intent)
        } else {
            null
        }
        if (uris.isEmpty() && text == null) {
            return false
        }
        val subject = intent.getStringExtra(Intent.EXTRA_SUBJECT)
        val intentMime = intent.type
        scope.launch {
            val batch = withContext(Dispatchers.IO) {
                if (uris.isNotEmpty()) {
                    stageUris(context, uris, intentMime)
                } else {
                    stageText(context, subject, text!!)
                }
            }
            if (batch != null) {
                deliver(batch)
            }
        }
        return true
    }

    private fun extractUris(intent: Intent, action: String): List<Uri> {
        val uris = LinkedHashSet<Uri>()
        if (action == Intent.ACTION_SEND) {
            IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)
                ?.let(uris::add)
        } else {
            IntentCompat.getParcelableArrayListExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)
                ?.forEach(uris::add)
        }
        val clip = intent.clipData
        if (clip != null) {
            for (i in 0 until clip.itemCount) {
                clip.getItemAt(i)?.uri?.let(uris::add)
            }
        }
        return uris.toList()
    }

    private fun extractSharedText(intent: Intent): String? {
        val extra = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
        if (!extra.isNullOrBlank()) {
            return extra
        }
        val clip = intent.clipData ?: return null
        for (i in 0 until clip.itemCount) {
            val itemText = clip.getItemAt(i)?.text?.toString()
            if (!itemText.isNullOrBlank()) {
                return itemText
            }
        }
        return null
    }

    private fun stageUris(
        context: Context,
        uris: List<Uri>,
        intentMime: String?,
    ): Map<String, Any>? {
        val batchDir = File(File(context.cacheDir, SHARE_CACHE_DIR_NAME), "batch-${UUID.randomUUID()}")
        if (!batchDir.mkdirs() && !batchDir.isDirectory) {
            return mapOf("files" to emptyList<Map<String, Any>>(), "skipped" to uris.size)
        }
        val resolver = context.contentResolver
        val ownPkg = context.packageName
        val staged = mutableListOf<Map<String, Any>>()
        var skipped = 0
        for ((index, uri) in uris.withIndex()) {
            if (!isAllowedShareUri(uri.scheme, uri.authority, ownPkg)) {
                skipped++
                continue
            }
            val copied = runCatching {
                val rawName = queryDisplayName(resolver, uri) ?: uri.lastPathSegment
                val mime = resolver.getType(uri) ?: intentMime
                val ext = mime?.let { MimeTypeMap.getSingleton().getExtensionFromMimeType(it) }
                val safeName = sanitizeSharedFileName(rawName, ext, index)
                val dest = File(batchDir, "item-$index.bin")
                val size = resolver.openInputStream(uri)?.use { input ->
                    dest.outputStream().use { output -> input.copyTo(output) }
                } ?: throw IllegalStateException("unreadable share stream")
                mapOf<String, Any>(
                    "path" to dest.absolutePath,
                    "name" to safeName,
                    "size" to size,
                )
            }.onFailure { error ->
                GlobalState.log("SharePlugin skipped item $index: ${error.message}")
                File(batchDir, "item-$index.bin").delete()
            }.getOrNull()
            if (copied != null) {
                staged.add(copied)
            } else {
                skipped++
            }
        }
        if (staged.isEmpty()) {
            batchDir.deleteRecursively()
        }
        return mapOf("files" to staged, "skipped" to skipped)
    }

    private fun stageText(
        context: Context,
        subject: String?,
        text: String,
    ): Map<String, Any>? {
        val bytes = text.toByteArray(Charsets.UTF_8)
        if (bytes.size > MAX_SHARED_TEXT_BYTES) {
            return mapOf("files" to emptyList<Map<String, Any>>(), "skipped" to 1)
        }
        val batchDir = File(File(context.cacheDir, SHARE_CACHE_DIR_NAME), "batch-${UUID.randomUUID()}")
        if (!batchDir.mkdirs() && !batchDir.isDirectory) {
            return mapOf("files" to emptyList<Map<String, Any>>(), "skipped" to 1)
        }
        val dest = File(batchDir, "item-0.bin")
        return runCatching {
            dest.writeBytes(bytes)
            mapOf<String, Any>(
                "files" to listOf(
                    mapOf<String, Any>(
                        "path" to dest.absolutePath,
                        "name" to buildTextShareFileName(subject),
                        "size" to bytes.size.toLong(),
                    ),
                ),
                "skipped" to 0,
            )
        }.onFailure {
            batchDir.deleteRecursively()
        }.getOrElse {
            mapOf("files" to emptyList<Map<String, Any>>(), "skipped" to 1)
        }
    }

    private fun queryDisplayName(resolver: ContentResolver, uri: Uri): String? {
        return runCatching {
            resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { cursor ->
                val col = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (col >= 0 && cursor.moveToFirst()) cursor.getString(col) else null
            }
        }.getOrNull()
    }

    private fun deliver(batch: Map<String, Any>) {
        if (!taken) {
            pending.add(batch)
            return
        }
        channel.invokeMethod("sharedFiles", batch, object : MethodChannel.Result {
            override fun success(result: Any?) {}

            override fun error(code: String, message: String?, details: Any?) {
                pending.add(batch)
            }

            override fun notImplemented() {
                pending.add(batch)
            }
        })
    }
}
