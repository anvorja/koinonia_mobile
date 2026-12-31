package com.koinonia.app

import android.content.Context
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import java.security.GeneralSecurityException
import java.security.KeyStore
import java.security.UnrecoverableKeyException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator

/**
 * Keeps in the phone a key that nobody uses to encrypt anything. Android destroys it when a fingerprint or a face is
 * added, and when the lock is removed: if it does not work any more, the lock is not the one of before.
 */
class LockGuard(context: Context) {
    private val saved = context.getSharedPreferences("koinonia_lock", Context.MODE_PRIVATE)

    fun remember() {
        saved.edit().putString(STATE, if (createKey()) WITH_KEY else WITHOUT).commit()
    }

    fun forget() {
        saved.edit().remove(STATE).commit()
        store().deleteEntry(NAME)
    }

    /** The first time there is nothing to compare with, so the ones of now are kept. */
    fun changed(): Boolean = when (saved.getString(STATE, null)) {
        WITH_KEY -> isKeyGone()
        // There was no fingerprint: now there is.
        WITHOUT -> createKey().also { if (it) store().deleteEntry(NAME) }
        else -> {
            remember()
            false
        }
    }

    private fun isKeyGone(): Boolean = try {
        val key = store().getKey(NAME, null)
        if (key != null) Cipher.getInstance(CIPHER).init(Cipher.ENCRYPT_MODE, key)
        key == null
    } catch (gone: KeyPermanentlyInvalidatedException) {
        true
    } catch (gone: UnrecoverableKeyException) {
        true
    }

    /** Android refuses it when the phone has no fingerprint nor face that is strong enough. */
    private fun createKey(): Boolean = try {
        val spec = KeyGenParameterSpec.Builder(NAME, KeyProperties.PURPOSE_ENCRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            spec.setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
        }
        KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, STORE).apply { init(spec.build()) }.generateKey()
        true
    } catch (refused: GeneralSecurityException) {
        false
    } catch (refused: IllegalStateException) {
        false
    }

    private fun store() = KeyStore.getInstance(STORE).apply { load(null) }

    private companion object {
        const val STORE = "AndroidKeyStore"
        const val NAME = "koinonia_lock"
        const val CIPHER = "AES/GCM/NoPadding"
        const val STATE = "state"
        const val WITH_KEY = "key"
        const val WITHOUT = "none"
    }
}
