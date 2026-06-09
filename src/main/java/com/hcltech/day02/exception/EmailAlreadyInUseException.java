package com.hcltech.day02.exception;

import com.hcltech.day02.constant.ErrorMessages;

/**
 * Thrown when a profile update tries to change the email to one already owned
 * by a different user.
 */
public class EmailAlreadyInUseException extends RuntimeException {

    public EmailAlreadyInUseException(String email) {
        super(String.format(ErrorMessages.EMAIL_ALREADY_IN_USE, email));
    }
}
