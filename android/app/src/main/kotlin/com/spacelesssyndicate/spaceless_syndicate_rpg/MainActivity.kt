package com.spacelesssyndicate.spaceless_syndicate_rpg

import android.accounts.AccountManager
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null
    private var pendingEmail: String? = null
    private var pendingContent: String? = null

    companion object {
        private const val CHANNEL = "com.spacelesssyndicate/cloud_backup"
        private const val PREFS_NAME = "cloud_backup_saf_prefs"
        private const val RC_CHOOSE_ACCOUNT = 2001
        private const val RC_CREATE_DOCUMENT = 2002
        private const val RC_OPEN_DOCUMENT = 2003
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickGoogleAccount" -> {
                    if (pendingResult != null) {
                        result.error("BUSY", "Another operation is in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingResult = result
                    val intent = AccountManager.newChooseAccountIntent(
                        null, null, arrayOf("com.google"), null, null, null, null
                    )
                    try {
                        startActivityForResult(intent, RC_CHOOSE_ACCOUNT)
                    } catch (e: Exception) {
                        pendingResult = null
                        result.error("ACTIVITY_ERROR", e.message, null)
                    }
                }
                "saveCloudBackup" -> {
                    val email = call.argument<String>("email")
                    val fileName = call.argument<String>("fileName") ?: "spaceless_syndicate_backup.json"
                    val content = call.argument<String>("content")
                    if (email == null || content == null) {
                        result.error("INVALID_ARGUMENTS", "email and content are required", null)
                        return@setMethodCallHandler
                    }

                    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    val savedUriStr = prefs.getString("cloud_backup_uri_$email", null)
                    if (savedUriStr != null) {
                        val uri = Uri.parse(savedUriStr)
                        if (writeStringToUri(uri, content)) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                    }

                    if (pendingResult != null) {
                        result.error("BUSY", "Another operation is in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingResult = result
                    pendingEmail = email
                    pendingContent = content

                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/json"
                        putExtra(Intent.EXTRA_TITLE, fileName)
                    }
                    try {
                        startActivityForResult(intent, RC_CREATE_DOCUMENT)
                    } catch (e: Exception) {
                        pendingResult = null
                        pendingEmail = null
                        pendingContent = null
                        result.error("ACTIVITY_ERROR", e.message, null)
                    }
                }
                "readCloudBackup" -> {
                    val email = call.argument<String>("email")
                    if (email == null) {
                        result.error("INVALID_ARGUMENTS", "email is required", null)
                        return@setMethodCallHandler
                    }

                    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    val savedUriStr = prefs.getString("cloud_backup_uri_$email", null)
                    if (savedUriStr != null) {
                        val uri = Uri.parse(savedUriStr)
                        val text = readStringFromUri(uri)
                        if (text != null) {
                            result.success(text)
                            return@setMethodCallHandler
                        }
                    }

                    if (pendingResult != null) {
                        result.error("BUSY", "Another operation is in progress", null)
                        return@setMethodCallHandler
                    }
                    pendingResult = result
                    pendingEmail = email

                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/*"))
                    }
                    try {
                        startActivityForResult(intent, RC_OPEN_DOCUMENT)
                    } catch (e: Exception) {
                        pendingResult = null
                        pendingEmail = null
                        result.error("ACTIVITY_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        when (requestCode) {
            RC_CHOOSE_ACCOUNT -> {
                val cb = pendingResult
                pendingResult = null
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val accountName = data.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
                    cb?.success(accountName)
                } else {
                    cb?.success(null)
                }
            }
            RC_CREATE_DOCUMENT -> {
                val cb = pendingResult
                val email = pendingEmail
                val content = pendingContent
                pendingResult = null
                pendingEmail = null
                pendingContent = null
                if (resultCode == Activity.RESULT_OK && data?.data != null && email != null && content != null) {
                    val uri = data.data!!
                    try {
                        contentResolver.takePersistableUriPermission(
                            uri,
                            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                        )
                    } catch (e: SecurityException) {
                        // ignore if unsupported by provider
                    }
                    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    prefs.edit().putString("cloud_backup_uri_$email", uri.toString()).apply()
                    val written = writeStringToUri(uri, content)
                    cb?.success(written)
                } else {
                    cb?.success(false)
                }
            }
            RC_OPEN_DOCUMENT -> {
                val cb = pendingResult
                val email = pendingEmail
                pendingResult = null
                pendingEmail = null
                if (resultCode == Activity.RESULT_OK && data?.data != null) {
                    val uri = data.data!!
                    try {
                        contentResolver.takePersistableUriPermission(
                            uri,
                            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                        )
                    } catch (e: SecurityException) {
                        // ignore if unsupported by provider
                    }
                    if (email != null) {
                        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        prefs.edit().putString("cloud_backup_uri_$email", uri.toString()).apply()
                    }
                    val text = readStringFromUri(uri)
                    cb?.success(text)
                } else {
                    cb?.success(null)
                }
            }
        }
    }

    private fun writeStringToUri(uri: Uri, content: String): Boolean {
        return try {
            contentResolver.openOutputStream(uri, "wt")?.use { os ->
                os.write(content.toByteArray(Charsets.UTF_8))
                os.flush()
                true
            } ?: false
        } catch (e: Exception) {
            false
        }
    }

    private fun readStringFromUri(uri: Uri): String? {
        return try {
            contentResolver.openInputStream(uri)?.use { inputStream ->
                inputStream.bufferedReader(Charsets.UTF_8).use { it.readText() }
            }
        } catch (e: Exception) {
            null
        }
    }
}
