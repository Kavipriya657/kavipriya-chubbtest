package com.hcltech.day02.constant;

/**
 * Centralized error message templates. Each constant is a {@link String#format}
 * pattern with a single {@code %s} placeholder for the offending value.
 */
public final class ErrorMessages {

    public static final String EMAIL_ALREADY_IN_USE = "Email already in use: %s";

    public static final String USER_NOT_FOUND = "No user found for: %s";

    private ErrorMessages() {
        // Utility class; not instantiable.
    }
}
