package nl.mimasu.tdt

// implemented in tdtjni.c, which finds the methods by name
internal object NativeEngine {
    init {
        System.loadLibrary("tdtjni")
    }

    @JvmStatic
    external fun translate(input: ByteArray, parameters: ByteArray, format: ByteArray): ByteArray?

    @JvmStatic
    external fun hexToBinary(hex: ByteArray): ByteArray?

    @JvmStatic
    external fun binaryToHex(binary: ByteArray): ByteArray?
}
