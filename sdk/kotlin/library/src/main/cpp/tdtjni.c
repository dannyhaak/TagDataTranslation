/*
  Connects the Kotlin class NativeEngine to the NativeAOT engine.

  Strings cross the border as UTF-8 bytes, because JNI's own string functions use a modified UTF-8.
*/
#include <android/log.h>
#include <dlfcn.h>
#include <jni.h>
#include <stdlib.h>
#include <string.h>

static char *(*tdt_translate)(const char *, const char *, const char *);
static char *(*tdt_hex_to_binary)(const char *);
static char *(*tdt_binary_to_hex)(const char *);
static void (*tdt_free_string)(char *);

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm, void *reserved)
{
    (void)vm;
    (void)reserved;
    void *engine = dlopen("libtagdatatranslation.so", RTLD_NOW);
    if (engine != NULL)
    {
        *(void **)&tdt_translate = dlsym(engine, "tdt_translate");
        *(void **)&tdt_hex_to_binary = dlsym(engine, "tdt_hex_to_binary");
        *(void **)&tdt_binary_to_hex = dlsym(engine, "tdt_binary_to_hex");
        *(void **)&tdt_free_string = dlsym(engine, "tdt_free_string");
    }
    if (!tdt_translate || !tdt_hex_to_binary || !tdt_binary_to_hex || !tdt_free_string)
    {
        const char *reason = dlerror();
        __android_log_print(ANDROID_LOG_ERROR, "TagDataTranslation", "engine not loaded: %s",
                            reason ? reason : "function missing");
        return JNI_ERR;
    }
    return JNI_VERSION_1_6;
}

// returns NULL with a pending java exception when there is no memory
static char *copy_in(JNIEnv *env, jbyteArray bytes)
{
    jsize length = (*env)->GetArrayLength(env, bytes);
    char *text = malloc((size_t)length + 1);
    if (text == NULL)
    {
        jclass type = (*env)->FindClass(env, "java/lang/OutOfMemoryError");
        if (type != NULL)
        {
            (*env)->ThrowNew(env, type, "TagDataTranslation");
        }
        return NULL;
    }
    (*env)->GetByteArrayRegion(env, bytes, 0, length, (jbyte *)text);
    text[length] = '\0';
    return text;
}

static jbyteArray copy_out(JNIEnv *env, char *text)
{
    if (text == NULL)
    {
        return NULL;
    }
    jsize length = (jsize)strlen(text);
    jbyteArray bytes = (*env)->NewByteArray(env, length);
    if (bytes != NULL)
    {
        (*env)->SetByteArrayRegion(env, bytes, 0, length, (const jbyte *)text);
    }
    tdt_free_string(text);
    return bytes;
}

JNIEXPORT jbyteArray JNICALL Java_nl_mimasu_tdt_NativeEngine_translate(
    JNIEnv *env, jclass type, jbyteArray input, jbyteArray parameters, jbyteArray format)
{
    (void)type;
    jbyteArray result = NULL;
    char *input_text = copy_in(env, input);
    char *parameters_text = input_text ? copy_in(env, parameters) : NULL;
    char *format_text = parameters_text ? copy_in(env, format) : NULL;
    if (format_text != NULL)
    {
        result = copy_out(env, tdt_translate(input_text, parameters_text, format_text));
    }
    free(input_text);
    free(parameters_text);
    free(format_text);
    return result;
}

static jbyteArray convert(JNIEnv *env, jbyteArray input, char *(*function)(const char *))
{
    char *text = copy_in(env, input);
    if (text == NULL)
    {
        return NULL;
    }
    jbyteArray result = copy_out(env, function(text));
    free(text);
    return result;
}

JNIEXPORT jbyteArray JNICALL Java_nl_mimasu_tdt_NativeEngine_hexToBinary(JNIEnv *env, jclass type, jbyteArray hex)
{
    (void)type;
    return convert(env, hex, tdt_hex_to_binary);
}

JNIEXPORT jbyteArray JNICALL Java_nl_mimasu_tdt_NativeEngine_binaryToHex(JNIEnv *env, jclass type, jbyteArray binary)
{
    (void)type;
    return convert(env, binary, tdt_binary_to_hex);
}
