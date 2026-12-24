package nl.mimasu.tdt.check

import android.app.Activity
import android.os.Bundle
import android.util.Log
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import kotlin.concurrent.thread
import nl.mimasu.tdt.TDTEngine
import nl.mimasu.tdt.TranslationException

// runs the checks when the app starts, test.sh reads the results from the log
class CheckActivity : Activity() {
    private var failures = 0

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        thread { run() }
    }

    private fun run() {
        val engine = TDTEngine()
        fun encode(input: String, parameters: String) =
            engine.binaryToHex(engine.translate(input, parameters, "BINARY"))

        // several threads use a new engine at once, this must stay the first check
        check("8 threads", "331613a3f800004000000190 x 800") {
            val pool = Executors.newFixedThreadPool(8)
            val results = pool.invokeAll(List(800) {
                Callable { TDTEngine().run { binaryToHex(translate(GRAI, GRAI_PARAMETERS, "BINARY")) } }
            }).map { it.get() }
            pool.shutdown()
            results.groupingBy { it }.eachCount().entries.joinToString { "${it.key} x ${it.value}" }
        }
        check("GRAI-96", "331613a3f800004000000190") { encode(GRAI, GRAI_PARAMETERS) }
        check("SGTIN+ Digital Link", "f7000614141123452675d867ed76dc00") {
            encode("https://id.gs1.org/01/00614141123452/21/XYZ-123", "filter=0;datatoggle=0")
        }
        check("SGTIN+ with +AIDC data", "f7800614141123452675d867ed76dc4194b393e36000") {
            encode("https://id.gs1.org/01/00614141123452/21/XYZ-123?10=LOT42", "filter=0;datatoggle=1")
        }
        check("SGTIN-96 from Java", "urn:epc:id:sgtin:0037000.030241.10419703") {
            JavaExample.decode("30340242201d8840009efdf7")
        }
        check("upper case hex", "0011000010101111") { engine.hexToBinary("30AF") }

        check("invalid input", "TranslationException") { engine.translate("not an epc", "", "BINARY") }
        check("invalid input without exception", "null") { "${engine.tryTranslate("not an epc", "", "BINARY")}" }
        check("null character", "TranslationException") { engine.translate("$GRAI\u0000x", GRAI_PARAMETERS, "BINARY") }
        check("half a character", "TranslationException") { engine.translate("$GRAI\uD83D", GRAI_PARAMETERS, "BINARY") }
        check("emoji", "TranslationException") { engine.translate("\uD83D\uDE00", "", "BINARY") }
        check("invalid hex", "IllegalArgumentException") { engine.hexToBinary("30xy") }
        check("invalid binary", "IllegalArgumentException") { engine.binaryToHex("0121") }

        Log.i(TAG, if (failures == 0) "RESULT passed" else "RESULT failed: $failures")
    }

    private fun check(name: String, expected: String, action: () -> String) {
        val actual = try {
            action()
        } catch (_: TranslationException) {
            "TranslationException"
        } catch (_: IllegalArgumentException) {
            "IllegalArgumentException"
        } catch (e: Throwable) {
            "threw $e"
        }
        if (actual == expected) {
            Log.i(TAG, "ok   $name: $actual")
        } else {
            failures++
            Log.i(TAG, "FAIL $name: $actual, expected $expected")
        }
    }

    private companion object {
        const val TAG = "TdtCheck"
        const val GRAI = "grai=8710398000019400"
        const val GRAI_PARAMETERS = "gs1companyprefixlength=7;taglength=96;filter=0"
    }
}
