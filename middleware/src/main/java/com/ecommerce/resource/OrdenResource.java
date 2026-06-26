package com.ecommerce.resource;

import com.ecommerce.dto.ApiResponse;
import com.ecommerce.dto.CreateOrdenRequest;
import com.ecommerce.entity.Orden;
import com.ecommerce.service.OrdenService;
import com.ecommerce.service.ValidationService;
import jakarta.inject.Inject;
import jakarta.transaction.Transactional;
import jakarta.validation.Valid;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import org.eclipse.microprofile.openapi.annotations.Operation;
import org.eclipse.microprofile.openapi.annotations.media.Content;
import org.eclipse.microprofile.openapi.annotations.media.Schema;
import org.eclipse.microprofile.openapi.annotations.parameters.Parameter;
import org.eclipse.microprofile.openapi.annotations.responses.APIResponse;
import org.eclipse.microprofile.openapi.annotations.tags.Tag;
import org.jboss.logging.Logger;

import java.time.LocalDateTime;
import java.util.List;

/**
 * REST Resource for Order (Orden) operations
 */
@Path("/api/ordenes")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Tag(name = "Orders", description = "Order management operations")
public class OrdenResource {

    private static final Logger LOG = Logger.getLogger(OrdenResource.class);

    @Inject
    ValidationService validationService;

    @Inject
    OrdenService ordenService;

    @GET
    @Operation(summary = "Get all orders", description = "Retrieve a list of all orders")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getAllOrdenes() {
        LOG.info("GET /api/ordenes - Getting all orders");
        List<Orden> ordenes = Orden.listAll();
        return Response.ok(ApiResponse.success(ordenes)).build();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get order by ID", description = "Retrieve a specific order by ID with all items")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Order not found")
    public Response getOrdenById(
            @Parameter(description = "Order ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/ordenes/" + id);
        Orden orden = validationService.validateOrdenExists(id);
        return Response.ok(ApiResponse.success(orden)).build();
    }

    @GET
    @Path("/cliente/{idCliente}")
    @Operation(summary = "Get orders by client", description = "Retrieve all orders for a specific client")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getOrdenesByCliente(
            @Parameter(description = "Client ID", required = true)
            @PathParam("idCliente") Long idCliente) {
        LOG.info("GET /api/ordenes/cliente/" + idCliente);
        validationService.validateClienteExists(idCliente);
        List<Orden> ordenes = Orden.findByCliente(idCliente);
        return Response.ok(ApiResponse.success(ordenes)).build();
    }

    @GET
    @Path("/recent")
    @Operation(summary = "Get recent orders", description = "Retrieve orders from the last N days")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getRecentOrdenes(
            @Parameter(description = "Number of days", required = false)
            @QueryParam("days") @DefaultValue("7") Integer days) {
        LOG.info("GET /api/ordenes/recent?days=" + days);
        List<Orden> ordenes = Orden.findRecent(days);
        return Response.ok(ApiResponse.success(ordenes)).build();
    }

    @GET
    @Path("/date-range")
    @Operation(summary = "Get orders by date range", description = "Retrieve orders within a date range")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getOrdenesByDateRange(
            @Parameter(description = "Start date (ISO format)", required = true)
            @QueryParam("start") String startDate,
            @Parameter(description = "End date (ISO format)", required = true)
            @QueryParam("end") String endDate) {
        LOG.info("GET /api/ordenes/date-range?start=" + startDate + "&end=" + endDate);
        LocalDateTime start = LocalDateTime.parse(startDate);
        LocalDateTime end = LocalDateTime.parse(endDate);
        List<Orden> ordenes = Orden.findByDateRange(start, end);
        return Response.ok(ApiResponse.success(ordenes)).build();
    }

    @POST
    @Transactional
    @Operation(summary = "Create order", description = "Create a new order with items")
    @APIResponse(responseCode = "201", description = "Order created")
    @APIResponse(responseCode = "400", description = "Invalid input or insufficient stock")
    public Response createOrden(@Valid CreateOrdenRequest request) {
        LOG.info("POST /api/ordenes - Creating order for client: " + request.idCliente);
        Orden orden = ordenService.createOrden(request);
        return Response.status(Response.Status.CREATED)
                .entity(ApiResponse.success("Order created successfully", orden))
                .build();
    }

    @DELETE
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Cancel order", description = "Cancel an order and restore product stock")
    @APIResponse(responseCode = "200", description = "Order cancelled")
    @APIResponse(responseCode = "404", description = "Order not found")
    public Response cancelOrden(
            @Parameter(description = "Order ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("DELETE /api/ordenes/" + id + " - Cancelling order");
        ordenService.cancelOrden(id);
        return Response.ok(ApiResponse.success("Order cancelled successfully", null)).build();
    }

    @POST
    @Path("/{id}/items")
    @Transactional
    @Operation(summary = "Add item to order", description = "Add a new item to an existing order")
    @APIResponse(responseCode = "200", description = "Item added")
    @APIResponse(responseCode = "404", description = "Order or product not found")
    @APIResponse(responseCode = "400", description = "Invalid input or insufficient stock")
    public Response addItemToOrden(
            @Parameter(description = "Order ID", required = true)
            @PathParam("id") Long idOrden,
            @Parameter(description = "Product ID", required = true)
            @QueryParam("idProducto") Long idProducto,
            @Parameter(description = "Quantity", required = true)
            @QueryParam("cantidad") Integer cantidad) {
        LOG.info("POST /api/ordenes/" + idOrden + "/items - Adding item");
        Orden orden = ordenService.addItemToOrden(idOrden, idProducto, cantidad);
        return Response.ok(ApiResponse.success("Item added to order successfully", orden)).build();
    }

    @DELETE
    @Path("/{id}/items/{idProducto}")
    @Transactional
    @Operation(summary = "Remove item from order", description = "Remove an item from an order")
    @APIResponse(responseCode = "200", description = "Item removed")
    @APIResponse(responseCode = "404", description = "Order or item not found")
    public Response removeItemFromOrden(
            @Parameter(description = "Order ID", required = true)
            @PathParam("id") Long idOrden,
            @Parameter(description = "Product ID", required = true)
            @PathParam("idProducto") Long idProducto) {
        LOG.info("DELETE /api/ordenes/" + idOrden + "/items/" + idProducto);
        Orden orden = ordenService.removeItemFromOrden(idOrden, idProducto);
        return Response.ok(ApiResponse.success("Item removed from order successfully", orden)).build();
    }

    @PATCH
    @Path("/{id}/items/{idProducto}")
    @Transactional
    @Operation(summary = "Update item quantity", description = "Update the quantity of an item in an order")
    @APIResponse(responseCode = "200", description = "Item quantity updated")
    @APIResponse(responseCode = "404", description = "Order or item not found")
    @APIResponse(responseCode = "400", description = "Invalid quantity or insufficient stock")
    public Response updateItemQuantity(
            @Parameter(description = "Order ID", required = true)
            @PathParam("id") Long idOrden,
            @Parameter(description = "Product ID", required = true)
            @PathParam("idProducto") Long idProducto,
            @Parameter(description = "New quantity", required = true)
            @QueryParam("cantidad") Integer cantidad) {
        LOG.info("PATCH /api/ordenes/" + idOrden + "/items/" + idProducto + "?cantidad=" + cantidad);
        Orden orden = ordenService.updateItemQuantity(idOrden, idProducto, cantidad);
        return Response.ok(ApiResponse.success("Item quantity updated successfully", orden)).build();
    }

    @GET
    @Path("/{id}/total")
    @Operation(summary = "Get order total", description = "Calculate the total amount of an order")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Order not found")
    public Response getOrdenTotal(
            @Parameter(description = "Order ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/ordenes/" + id + "/total");
        Orden orden = validationService.validateOrdenExists(id);
        return Response.ok(ApiResponse.success(orden.calculateTotal())).build();
    }
}

// Made with Bob
