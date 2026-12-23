// starts the native engine test inside the android runtime, as in an app
public class EngineTest {
    static native int run(String enginePath);

    public static void main(String[] args) {
        System.load(args[0] + "/libengine_test.so");
        System.exit(run(args[0] + "/libtagdatatranslation.so"));
    }
}
