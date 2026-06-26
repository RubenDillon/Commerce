package com.ecommerce.dto;

import org.eclipse.microprofile.openapi.annotations.media.Schema;

/**
 * Generic API Response wrapper
 * @param <T> Type of data
 */
@Schema(description = "Generic API response wrapper")
public class ApiResponse<T> {

    @Schema(description = "Indicates if the operation was successful", example = "true")
    public boolean success;

    @Schema(description = "Response message", example = "Operation completed successfully")
    public String message;

    @Schema(description = "Response data")
    public T data;

    @Schema(description = "Error details (if any)", example = "null")
    public String error;

    /**
     * Default constructor
     */
    public ApiResponse() {
    }

    /**
     * Constructor for successful response
     * @param data Response data
     */
    public ApiResponse(T data) {
        this.success = true;
        this.message = "Operation completed successfully";
        this.data = data;
    }

    /**
     * Constructor for successful response with custom message
     * @param message Custom message
     * @param data Response data
     */
    public ApiResponse(String message, T data) {
        this.success = true;
        this.message = message;
        this.data = data;
    }

    /**
     * Create success response
     * @param data Response data
     * @return ApiResponse
     */
    public static <T> ApiResponse<T> success(T data) {
        return new ApiResponse<>(data);
    }

    /**
     * Create success response with custom message
     * @param message Custom message
     * @param data Response data
     * @return ApiResponse
     */
    public static <T> ApiResponse<T> success(String message, T data) {
        return new ApiResponse<>(message, data);
    }

    /**
     * Create error response
     * @param message Error message
     * @return ApiResponse
     */
    public static <T> ApiResponse<T> error(String message) {
        ApiResponse<T> response = new ApiResponse<>();
        response.success = false;
        response.message = "Operation failed";
        response.error = message;
        return response;
    }

    /**
     * Create error response with custom message
     * @param message Custom message
     * @param error Error details
     * @return ApiResponse
     */
    public static <T> ApiResponse<T> error(String message, String error) {
        ApiResponse<T> response = new ApiResponse<>();
        response.success = false;
        response.message = message;
        response.error = error;
        return response;
    }
}

// Made with Bob
