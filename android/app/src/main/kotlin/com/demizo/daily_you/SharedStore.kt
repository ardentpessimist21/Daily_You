// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

package com.demizo.daily_you

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONObject
import java.io.File
import java.io.RandomAccessFile

/**
 * 3.7.0.79: settings shared between processes.
 *
 * The floating button now runs in its own process (":float"), the
 * quick-entry window in another (":quick") and the app in the main one.
 * Android's SharedPreferences keeps a copy per process and never re-reads
 * the file, so a change made in one process isn't seen by the others.
 *
 * This keeps the same small key–value settings in one JSON file that every
 * read takes fresh from disk (cheap: a few hundred bytes). Writes take a file lock, so two processes can't
 * overwrite each other's changes. It implements [SharedPreferences] so the
 * code using it stays the same.
 *
 * The first time, it copies the old SharedPreferences values over, so the
 * button keeps its place, hide state and nudge plan after the update.
 */
class SharedStore private constructor(
    private val context: Context,
    private val name: String
) : SharedPreferences {

    companion object {
        private val stores = HashMap<String, SharedStore>()

        fun get(context: Context, name: String): SharedStore = synchronized(stores) {
            stores.getOrPut(name) { SharedStore(context.applicationContext, name) }
        }
    }

    private val dir = File(context.filesDir, "shared_store").apply { mkdirs() }
    private val file = File(dir, "$name.json")
    private val lockFile = File(dir, "$name.lock")

    init {
        migrateIfNeeded()
    }

    private inline fun <T> withFileLock(block: () -> T): T = synchronized(this) {
        val raf = RandomAccessFile(lockFile, "rw")
        try {
            val lock = raf.channel.lock()
            try {
                block()
            } finally {
                lock.release()
            }
        } finally {
            raf.close()
        }
    }

    private fun migrateIfNeeded() {
        if (file.exists()) return
        withFileLock {
            if (file.exists()) return@withFileLock
            val old = context.getSharedPreferences(name, Context.MODE_PRIVATE).all
            writeMap(HashMap(old))
        }
    }

    // Read fresh every time: the file is a few hundred bytes, and a file's
    // modified time can be too coarse to tell two quick writes apart
    private fun readMap(): Map<String, Any?> = synchronized(this) {
        val map = HashMap<String, Any?>()
        try {
            if (file.exists()) {
                val json = JSONObject(file.readText())
                for (key in json.keys()) {
                    val entry = json.optJSONObject(key) ?: continue
                    map[key] = when (entry.optString("t")) {
                        "b" -> entry.optBoolean("v")
                        "i" -> entry.optInt("v")
                        "l" -> entry.optLong("v")
                        "f" -> entry.optDouble("v").toFloat()
                        "s" -> if (entry.isNull("v")) null else entry.optString("v")
                        "ss" -> entry.optJSONArray("v")?.let { array ->
                            (0 until array.length()).map { array.optString(it) }.toSet()
                        }
                        else -> null
                    }
                }
            }
        } catch (_: Exception) {
            // A broken file reads as empty; the next write replaces it
        }
        return map
    }

    private fun writeMap(map: Map<String, Any?>) {
        val json = JSONObject()
        for ((key, value) in map) {
            val entry = JSONObject()
            when (value) {
                is Boolean -> entry.put("t", "b").put("v", value)
                is Int -> entry.put("t", "i").put("v", value)
                is Long -> entry.put("t", "l").put("v", value)
                is Float -> entry.put("t", "f").put("v", value.toDouble())
                is String -> entry.put("t", "s").put("v", value)
                is Set<*> -> entry.put("t", "ss").put("v", org.json.JSONArray(value.map { it.toString() }))
                else -> continue
            }
            json.put(key, entry)
        }
        // Write beside it, then swap in, so a reader never sees half a file
        val temp = File(dir, "$name.json.tmp")
        temp.writeText(json.toString())
        if (!temp.renameTo(file)) {
            file.writeText(json.toString())
            temp.delete()
        }
    }

    // Reading

    override fun getAll(): MutableMap<String, *> = HashMap(readMap())
    override fun contains(key: String) = readMap().containsKey(key)

    override fun getString(key: String, defValue: String?): String? =
        readMap()[key] as? String ?: defValue

    @Suppress("UNCHECKED_CAST")
    override fun getStringSet(key: String, defValues: MutableSet<String>?): MutableSet<String>? =
        (readMap()[key] as? Set<String>)?.toMutableSet() ?: defValues

    override fun getInt(key: String, defValue: Int) =
        (readMap()[key] as? Number)?.toInt() ?: defValue

    override fun getLong(key: String, defValue: Long) =
        (readMap()[key] as? Number)?.toLong() ?: defValue

    override fun getFloat(key: String, defValue: Float) =
        (readMap()[key] as? Number)?.toFloat() ?: defValue

    override fun getBoolean(key: String, defValue: Boolean) =
        readMap()[key] as? Boolean ?: defValue

    // Writing

    override fun edit(): SharedPreferences.Editor = Editor()

    // Nothing in the app listens for changes; each process reads fresh instead
    override fun registerOnSharedPreferenceChangeListener(
        listener: SharedPreferences.OnSharedPreferenceChangeListener?
    ) {
    }

    override fun unregisterOnSharedPreferenceChangeListener(
        listener: SharedPreferences.OnSharedPreferenceChangeListener?
    ) {
    }

    private inner class Editor : SharedPreferences.Editor {
        private val puts = LinkedHashMap<String, Any?>()
        private val removes = HashSet<String>()
        private var clear = false

        private fun put(key: String, value: Any): SharedPreferences.Editor {
            puts[key] = value
            removes.remove(key)
            return this
        }

        override fun putString(key: String, value: String?): SharedPreferences.Editor =
            if (value == null) remove(key) else put(key, value)

        override fun putStringSet(key: String, values: MutableSet<String>?): SharedPreferences.Editor =
            if (values == null) remove(key) else put(key, HashSet(values))

        override fun putInt(key: String, value: Int): SharedPreferences.Editor = put(key, value)
        override fun putLong(key: String, value: Long): SharedPreferences.Editor = put(key, value)
        override fun putFloat(key: String, value: Float): SharedPreferences.Editor = put(key, value)
        override fun putBoolean(key: String, value: Boolean): SharedPreferences.Editor = put(key, value)

        override fun remove(key: String): SharedPreferences.Editor {
            removes.add(key)
            puts.remove(key)
            return this
        }

        override fun clear(): SharedPreferences.Editor {
            clear = true
            return this
        }

        override fun commit(): Boolean = try {
            withFileLock {
                // Read under the lock: another process may have just written
                val map = if (clear) HashMap() else HashMap(readMap())
                for (key in removes) map.remove(key)
                map.putAll(puts)
                writeMap(map)
            }
            true
        } catch (_: Exception) {
            false
        }

        // Saved straight away: the settings are tiny, and another process
        // may read them a moment later
        override fun apply() {
            commit()
        }
    }
}
