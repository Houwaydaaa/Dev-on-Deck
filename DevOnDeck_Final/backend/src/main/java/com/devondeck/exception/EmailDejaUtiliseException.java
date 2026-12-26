package com.devondeck.exception;

public class EmailDejaUtiliseException extends RuntimeException {
    public EmailDejaUtiliseException() {
        super("Cette adresse e-mail est déjà utilisée !");
    }
}
