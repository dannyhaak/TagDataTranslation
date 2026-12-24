package nl.mimasu.tdt

import java.nio.charset.CharacterCodingException

/**
 * GS1 EPC Tag Data Translation engine.
 *
 * The first translation loads the GS1 tables, so do not start it on the main thread.
 * An engine can be used from several threads at the same time.
 *
 * Licensed under BSL 1.1. Production use requires a commercial license from tdt@mimasu.nl.
 */
public class TDTEngine {

    /**
     * Translates an EPC identifier to another format.
     *
     * @param input binary string, URI, Digital Link or element string; convert hex with [hexToBinary] first
     * @param parameters key=value pairs, separated by semicolons
     * @param outputFormat for example BINARY, TAG_ENCODING, PURE_IDENTITY or LEGACY
     * @throws TranslationException when the input cannot be translated
     */
    @Throws(TranslationException::class)
    public fun translate(input: String, parameters: String, outputFormat: String): String {
        val result = NativeEngine.translate(encode(input), encode(parameters), encode(outputFormat))
            ?: throw TranslationException("Translation returned no result")
        val text = result.decodeToString()
        if (text.startsWith(ERROR_PREFIX)) {
            throw TranslationException(text.removePrefix(ERROR_PREFIX))
        }
        return text
    }

    /** Translates like [translate], but returns null when the input cannot be translated. */
    public fun tryTranslate(input: String, parameters: String, outputFormat: String): String? =
        try {
            translate(input, parameters, outputFormat)
        } catch (_: TranslationException) {
            null
        }

    /**
     * Converts a hexadecimal string to a binary string.
     *
     * @throws IllegalArgumentException when the text holds anything else than hexadecimal digits
     */
    public fun hexToBinary(hex: String): String {
        // the engine cannot report errors here, invalid text would stop the app
        requireOnly(hex, "hexadecimal") { it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F' }
        return checkNotNull(NativeEngine.hexToBinary(hex.encodeToByteArray())).decodeToString()
    }

    /**
     * Converts a binary string to a hexadecimal string, filled up with zeros to a multiple of 16 bits.
     *
     * @throws IllegalArgumentException when the text holds anything else than zeros and ones
     */
    public fun binaryToHex(binary: String): String {
        requireOnly(binary, "binary") { it == '0' || it == '1' }
        return checkNotNull(NativeEngine.binaryToHex(binary.encodeToByteArray())).decodeToString()
    }

    private fun encode(text: String): ByteArray {
        // the engine reads up to the first null character, the rest would be ignored silently
        if ('\u0000' in text) {
            throw TranslationException("Null characters are not allowed")
        }
        return try {
            text.encodeToByteArray(throwOnInvalidSequence = true)
        } catch (_: CharacterCodingException) {
            throw TranslationException("The text is not valid Unicode")
        }
    }

    private inline fun requireOnly(text: String, kind: String, allowed: (Char) -> Boolean) {
        val position = text.indexOfFirst { !allowed(it) }
        require(position < 0) { "Invalid $kind character at position $position" }
    }

    private companion object {
        const val ERROR_PREFIX = "ERROR:"
    }
}
