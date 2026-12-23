/*
  Loads the native engine the way the Flutter plugin does and checks known translations.
  The +AIDC example fails on engines older than 4.0.0.

  EngineTest.java starts it inside the Android runtime, because Android prepares its ICU data for apps only.
  In a plain command-line program the engine stops with "Could not load ICU data".
*/
#include <dlfcn.h>
#include <jni.h>
#include <stdio.h>
#include <string.h>
#include <strings.h>

typedef char *(*translate_fn)(const char *, const char *, const char *);
typedef char *(*convert_fn)(const char *);
typedef void (*free_fn)(char *);

static translate_fn translate;
static convert_fn binary_to_hex;
static free_fn free_string;
static int failures;

static void check(const char *name, const char *expected, const char *actual)
{
    int ok = actual != NULL && strcasecmp(expected, actual) == 0;
    printf("%s %s: %s\n", ok ? "ok  " : "FAIL", name, actual ? actual : "(null)");
    if (!ok)
    {
        printf("     expected: %s\n", expected);
        failures++;
    }
}

static void check_encode(const char *name, const char *input, const char *parameters, const char *expected)
{
    char *binary = translate(input, parameters, "BINARY");
    // errors come back as text, which must not be converted
    if (binary == NULL || strspn(binary, "01") != strlen(binary))
    {
        check(name, expected, binary);
    }
    else
    {
        char *hex = binary_to_hex(binary);
        check(name, expected, hex);
        free_string(hex);
    }
    free_string(binary);
}

static int run(const char *path)
{
    void *lib = dlopen(path, RTLD_NOW);
    if (lib == NULL)
    {
        printf("FAIL load: %s\n", dlerror());
        return 1;
    }
    translate = (translate_fn)dlsym(lib, "tdt_translate");
    binary_to_hex = (convert_fn)dlsym(lib, "tdt_binary_to_hex");
    free_string = (free_fn)dlsym(lib, "tdt_free_string");
    if (!translate || !binary_to_hex || !free_string || !dlsym(lib, "tdt_try_translate") || !dlsym(lib, "tdt_hex_to_binary"))
    {
        printf("FAIL missing export\n");
        return 1;
    }

    check_encode("GRAI-96", "grai=8710398000019400", "gs1companyprefixlength=7;taglength=96;filter=0",
                 "331613a3f800004000000190");
    check_encode("SGTIN+ Digital Link", "https://id.gs1.org/01/00614141123452/21/XYZ-123", "filter=0;datatoggle=0",
                 "f7000614141123452675d867ed76dc00");
    check_encode("SGTIN+ with +AIDC data", "https://id.gs1.org/01/00614141123452/21/XYZ-123?10=LOT42",
                 "filter=0;datatoggle=1", "f7800614141123452675d867ed76dc4194b393e36000");

    char *error = translate("not an epc", "", "BINARY");
    check("invalid input", "ERROR:", error && strncmp(error, "ERROR:", 6) == 0 ? "ERROR:" : error);
    free_string(error);

    printf("%d failed\n", failures);
    return failures != 0;
}

JNIEXPORT jint JNICALL Java_EngineTest_run(JNIEnv *env, jclass type, jstring path)
{
    (void)type;
    // print directly, so nothing is lost when the engine aborts
    setvbuf(stdout, NULL, _IONBF, 0);
    const char *chars = (*env)->GetStringUTFChars(env, path, NULL);
    int result = run(chars);
    (*env)->ReleaseStringUTFChars(env, path, chars);
    return result;
}
