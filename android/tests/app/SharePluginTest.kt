package com.follow.clash.plugins

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.nio.file.Files

class SharePluginTest {
    @Test
    fun `isAllowedShareUri allows external content uris only`() {
        assertTrue(isAllowedShareUri("content", "com.android.providers.media.documents", "com.follow.clash"))
        assertTrue(isAllowedShareUri("CONTENT", "com.tencent.mm.external.fileprovider", "com.follow.clash"))

        assertFalse(isAllowedShareUri("file", "", "com.follow.clash"))
        assertFalse(isAllowedShareUri("file", "localhost", "com.follow.clash"))
        assertFalse(isAllowedShareUri("http", "example.com", "com.follow.clash"))
        assertFalse(isAllowedShareUri(null, "com.example.provider", "com.follow.clash"))
        assertFalse(isAllowedShareUri("content", null, "com.follow.clash"))
        assertFalse(isAllowedShareUri("content", "  ", "com.follow.clash"))
        assertFalse(isAllowedShareUri("content", "com.follow.clash", "com.follow.clash"))
        assertFalse(isAllowedShareUri("content", "com.follow.clash.files", "com.follow.clash"))
        assertFalse(isAllowedShareUri("content", "com.follow.clash.dev", "com.follow.clash.dev"))
    }

    @Test
    fun `sanitizeSharedFileName strips traversal and preserves safe names`() {
        assertEquals("photo.jpg", sanitizeSharedFileName("photo.jpg", "jpg", 0))
        assertEquals("secret.txt", sanitizeSharedFileName("../../etc/secret.txt", "txt", 0))
        assertEquals("note.pdf", sanitizeSharedFileName("C:\\temp\\note.pdf", "pdf", 0))
        assertEquals("shared_1.png", sanitizeSharedFileName("..", "png", 0))
        assertEquals("shared_2.mp4", sanitizeSharedFileName(null, ".mp4", 1))
        assertEquals("shared_3", sanitizeSharedFileName("   ", null, 2))
        assertEquals("clean.bin", sanitizeSharedFileName("cle\u0000an\n.bin", null, 0))

        val longName = "a".repeat(220) + ".tar.gz"
        val truncated = sanitizeSharedFileName(longName, null, 0)
        assertTrue(truncated.length <= 180)
        assertTrue(truncated.endsWith(".gz"))
    }

    @Test
    fun `buildTextShareFileName sanitizes subject and ensures txt suffix`() {
        assertEquals("shared_text.txt", buildTextShareFileName(null))
        assertEquals("shared_text.txt", buildTextShareFileName("   "))
        assertEquals("Meeting notes.txt", buildTextShareFileName("Meeting notes"))
        assertEquals("todo.txt", buildTextShareFileName("todo.txt"))
        assertEquals("report.txt", buildTextShareFileName("../dir/report"))
    }

    @Test
    fun `pruneStaleShareBatches removes old batches and keeps recent ones`() {
        val root = Files.createTempDirectory("share_prune_test").toFile()
        try {
            val stale = File(root, "batch-old").apply { mkdirs() }
            File(stale, "item-0.bin").writeText("old")
            val fresh = File(root, "batch-new").apply { mkdirs() }
            File(fresh, "item-0.bin").writeText("new")

            val now = 10_000_000_000L
            stale.setLastModified(now - 2 * 60 * 60 * 1000L)
            fresh.setLastModified(now - 5 * 60 * 1000L)

            pruneStaleShareBatches(root, nowMillis = now)

            assertFalse(stale.exists())
            assertTrue(fresh.exists())
        } finally {
            root.deleteRecursively()
        }
    }
}
