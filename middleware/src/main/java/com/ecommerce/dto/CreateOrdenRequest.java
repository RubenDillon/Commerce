package com.ecommerce.dto;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.util.List;

/**
 * DTO for creating a new order with items
 */
@Schema(description = "Request to create a new order")
public class CreateOrdenRequest {

    @NotNull(message = "Client ID is required")
    @Schema(description = "Client ID", example = "1", required = true)
    public Long idCliente;

    @NotEmpty(message = "At least one item is required")
    @Schema(description = "List of order items", required = true)
    public List<OrdenItemRequest> items;

    /**
     * DTO for order item in create request
     */
    @Schema(description = "Order item details")
    public static class OrdenItemRequest {

        @NotNull(message = "Product ID is required")
        @Schema(description = "Product ID", example = "1", required = true)
        public Long idProducto;

        @NotNull(message = "Quantity is required")
        @Schema(description = "Item quantity", example = "2", required = true)
        public Integer cantidad;
    }
}

// Made with Bob
