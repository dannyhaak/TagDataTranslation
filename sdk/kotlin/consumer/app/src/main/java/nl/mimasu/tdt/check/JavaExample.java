package nl.mimasu.tdt.check;

import nl.mimasu.tdt.TDTEngine;
import nl.mimasu.tdt.TranslationException;

// the package must be usable from java too
final class JavaExample {
    static String decode(String hex) throws TranslationException {
        TDTEngine engine = new TDTEngine();
        return engine.translate(engine.hexToBinary(hex), "tagLength=96", "PURE_IDENTITY");
    }

    private JavaExample() {
    }
}
