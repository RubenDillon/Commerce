package com.ecommerce.exception;

/**
 * Custom exception for business logic violations
 */
public class BusinessException extends RuntimeException {

    /**
     * Constructor with message
     * @param message Error message
     */
    public BusinessException(String message) {
        super(message);
    }

    /**
     * Constructor with message and cause
     * @param message Error message
     * @param cause Cause of the exception
     */
    public BusinessException(String message, Throwable cause) {
        super(message, cause);
    }
}

// Made with Bob
