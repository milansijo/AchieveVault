package com.jmsolutionss.utils;

import javax.crypto.Cipher;
import javax.crypto.CipherInputStream;
import javax.crypto.CipherOutputStream;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.io.InputStream;
import java.io.OutputStream;
import java.security.SecureRandom;
import java.util.Base64;

public class FileEncryptionUtil {
    private static final String ALGORITHM = "AES/GCM/NoPadding";
    private static final int GCM_TAG_LENGTH = 128; // in bits
    private static final int IV_LENGTH = 12;       // 12 bytes is standard for GCM

    private static byte[] getSecretKey() {
        String base64Key = System.getenv("ACHIEVEVAULT_ENCRYPTION_KEY");
        if (base64Key == null || base64Key.trim().isEmpty()) {
            throw new IllegalStateException(
                "FATAL: ACHIEVEVAULT_ENCRYPTION_KEY environment variable is not set. " +
                "Set it in Tomcat's setenv.bat (local) or AWS Environment Properties (production)."
            );
        }
        return Base64.getDecoder().decode(base64Key);
    }

    /**
     * Encrypts the input stream and writes it to the output stream.
     */
    public static void encryptStream(InputStream in, OutputStream out) throws Exception {
        byte[] secretKey = getSecretKey();

        // 1. Generate a random IV
        byte[] iv = new byte[IV_LENGTH];
        new SecureRandom().nextBytes(iv);

        // 2. Prepend IV to the output file (we need it for decryption)
        out.write(iv);

        // 3. Initialize Cipher
        Cipher cipher = Cipher.getInstance(ALGORITHM);
        GCMParameterSpec spec = new GCMParameterSpec(GCM_TAG_LENGTH, iv);
        SecretKeySpec keySpec = new SecretKeySpec(secretKey, "AES");
        cipher.init(Cipher.ENCRYPT_MODE, keySpec, spec);

        // 4. Encrypt and write out
        try (CipherOutputStream cipherOut = new CipherOutputStream(out, cipher)) {
            byte[] buffer = new byte[8192];
            int count;
            while ((count = in.read(buffer)) > 0) {
                cipherOut.write(buffer, 0, count);
            }
        }
    }

    /**
     * Decrypts the input stream and writes it to the output stream.
     */
    public static void decryptStream(InputStream in, OutputStream out) throws Exception {
        byte[] secretKey = getSecretKey();

        // 1. Read the full IV from the beginning of the file (handles chunked streams safely)
        byte[] iv = new byte[IV_LENGTH];
        int bytesRead = in.readNBytes(iv, 0, IV_LENGTH);
        if (bytesRead < IV_LENGTH) {
            throw new Exception("File is too short to contain an IV or is not encrypted.");
        }

        // 2. Initialize Cipher
        Cipher cipher = Cipher.getInstance(ALGORITHM);
        GCMParameterSpec spec = new GCMParameterSpec(GCM_TAG_LENGTH, iv);
        SecretKeySpec keySpec = new SecretKeySpec(secretKey, "AES");
        cipher.init(Cipher.DECRYPT_MODE, keySpec, spec);

        // 3. Decrypt and write out
        try (CipherInputStream cipherIn = new CipherInputStream(in, cipher)) {
            byte[] buffer = new byte[8192];
            int count;
            while ((count = cipherIn.read(buffer)) > 0) {
                out.write(buffer, 0, count);
            }
        }
    }
}
