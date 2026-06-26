package com.ecommerce.resource;

import com.ecommerce.dto.ApiResponse;
import com.ecommerce.entity.Clase;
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

import java.util.List;

/**
 * REST Resource for Product Class/Type (Clase) operations
 */
@Path("/api/clases")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Tag(name = "Product Classes", description = "Product class/type management operations")
public class ClaseResource {

    private static final Logger LOG = Logger.getLogger(ClaseResource.class);

    @Inject
    ValidationService validationService;

    @GET
    @Operation(summary = "Get all product classes", description = "Retrieve a list of all product classes")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getAllClases() {
        LOG.info("GET /api/clases - Getting all product classes");
        List<Clase> clases = Clase.listAll();
        return Response.ok(ApiResponse.success(clases)).build();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get product class by ID", description = "Retrieve a specific product class by ID")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Product class not found")
    public Response getClaseById(
            @Parameter(description = "Product class ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/clases/" + id);
        Clase clase = validationService.validateClaseExists(id);
        return Response.ok(ApiResponse.success(clase)).build();
    }

    @POST
    @Transactional
    @Operation(summary = "Create product class", description = "Create a new product class")
    @APIResponse(responseCode = "201", description = "Product class created")
    @APIResponse(responseCode = "400", description = "Invalid input")
    public Response createClase(@Valid Clase clase) {
        LOG.info("POST /api/clases - Creating product class: " + clase.nombre);
        clase.persist();
        return Response.status(Response.Status.CREATED)
                .entity(ApiResponse.success("Product class created successfully", clase))
                .build();
    }

    @PUT
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Update product class", description = "Update an existing product class")
    @APIResponse(responseCode = "200", description = "Product class updated")
    @APIResponse(responseCode = "404", description = "Product class not found")
    public Response updateClase(
            @Parameter(description = "Product class ID", required = true)
            @PathParam("id") Long id,
            @Valid Clase claseUpdate) {
        LOG.info("PUT /api/clases/" + id);
        Clase clase = validationService.validateClaseExists(id);
        clase.nombre = claseUpdate.nombre;
        clase.persist();
        return Response.ok(ApiResponse.success("Product class updated successfully", clase)).build();
    }

    @DELETE
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Delete product class", description = "Delete a product class if it has no related products")
    @APIResponse(responseCode = "200", description = "Product class deleted")
    @APIResponse(responseCode = "404", description = "Product class not found")
    @APIResponse(responseCode = "400", description = "Cannot delete product class with related products")
    public Response deleteClase(
            @Parameter(description = "Product class ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("DELETE /api/clases/" + id);
        Clase clase = validationService.validateClaseExists(id);
        validationService.validateClaseCanBeDeleted(clase);
        clase.delete();
        return Response.ok(ApiResponse.success("Product class deleted successfully", null)).build();
    }

    @GET
    @Path("/search")
    @Operation(summary = "Search product class by name", description = "Find a product class by its name")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Product class not found")
    public Response searchClaseByNombre(
            @Parameter(description = "Product class name", required = true)
            @QueryParam("nombre") String nombre) {
        LOG.info("GET /api/clases/search?nombre=" + nombre);
        Clase clase = Clase.findByNombre(nombre);
        if (clase == null) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(ApiResponse.error("Product class not found"))
                    .build();
        }
        return Response.ok(ApiResponse.success(clase)).build();
    }
}

// Made with Bob
