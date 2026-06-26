package com.ecommerce.exception;

import com.ecommerce.dto.ApiResponse;
import jakarta.persistence.EntityNotFoundException;
import jakarta.validation.ConstraintViolation;
import jakarta.validation.ConstraintViolationException;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.ext.ExceptionMapper;
import jakarta.ws.rs.ext.Provider;
import org.jboss.logging.Logger;

import java.util.stream.Collectors;

/**
 * Global exception handler for REST API
 * Converts exceptions to standardized API responses
 */
@Provider
public class GlobalExceptionHandler implements ExceptionMapper<Exception> {

    private static final Logger LOG = Logger.getLogger(GlobalExceptionHandler.class);

    @Override
    public Response toResponse(Exception exception) {
        LOG.error("Exception caught: " + exception.getClass().getName(), exception);

        // Handle validation errors
        if (exception instanceof ConstraintViolationException) {
            return handleConstraintViolation((ConstraintViolationException) exception);
        }

        // Handle entity not found
        if (exception instanceof EntityNotFoundException) {
            return handleEntityNotFound((EntityNotFoundException) exception);
        }

        // Handle business logic exceptions
        if (exception instanceof BusinessException) {
            return handleBusinessException((BusinessException) exception);
        }

        // Handle illegal argument
        if (exception instanceof IllegalArgumentException) {
            return handleIllegalArgument((IllegalArgumentException) exception);
        }

        // Handle generic exceptions
        return handleGenericException(exception);
    }

    /**
     * Handle constraint violation exceptions (validation errors)
     */
    private Response handleConstraintViolation(ConstraintViolationException exception) {
        String errors = exception.getConstraintViolations().stream()
                .map(ConstraintViolation::getMessage)
                .collect(Collectors.joining(", "));

        ApiResponse<Void> response = ApiResponse.error("Validation failed", errors);
        return Response.status(Response.Status.BAD_REQUEST).entity(response).build();
    }

    /**
     * Handle entity not found exceptions
     */
    private Response handleEntityNotFound(EntityNotFoundException exception) {
        ApiResponse<Void> response = ApiResponse.error("Resource not found", exception.getMessage());
        return Response.status(Response.Status.NOT_FOUND).entity(response).build();
    }

    /**
     * Handle business logic exceptions
     */
    private Response handleBusinessException(BusinessException exception) {
        ApiResponse<Void> response = ApiResponse.error("Business rule violation", exception.getMessage());
        return Response.status(Response.Status.BAD_REQUEST).entity(response).build();
    }

    /**
     * Handle illegal argument exceptions
     */
    private Response handleIllegalArgument(IllegalArgumentException exception) {
        ApiResponse<Void> response = ApiResponse.error("Invalid argument", exception.getMessage());
        return Response.status(Response.Status.BAD_REQUEST).entity(response).build();
    }

    /**
     * Handle generic exceptions
     */
    private Response handleGenericException(Exception exception) {
        String message = exception.getMessage() != null ? exception.getMessage() : "An unexpected error occurred";
        ApiResponse<Void> response = ApiResponse.error("Internal server error", message);
        return Response.status(Response.Status.INTERNAL_SERVER_ERROR).entity(response).build();
    }
}

// Made with Bob
