package nl.mimasu.tdt

/** Thrown when an identifier cannot be translated. The message holds the error code of the engine. */
public class TranslationException internal constructor(message: String) : Exception(message)
