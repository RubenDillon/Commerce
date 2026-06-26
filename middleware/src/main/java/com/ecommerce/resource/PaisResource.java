package com.ecommerce.resource;

import com.ecommerce.dto.ApiResponse;
import com.ecommerce.entity.Pais;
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
 * REST Resource for Country (Pais) operations
 */
@Path("/api/paises")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Tag(name = "Countries", description = "Country management operations")
public class PaisResource {

    private static final Logger LOG = Logger.getLogger(PaisResource.class);

    @Inject
    ValidationService validationService;

    @GET
    @Operation(summary = "Get all countries", description = "Retrieve a list of all countries")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    public Response getAllPaises() {
        LOG.info("GET /api/paises - Getting all countries");
        List<Pais> paises = Pais.listAll();
        return Response.ok(ApiResponse.success(paises)).build();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get country by ID", description = "Retrieve a specific country by its ID")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "Country not found")
    public Response getPaisById(
            @Parameter(description = "Country ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/paises/" + id);
        Pais pais = validationService.validatePaisExists(id);
        return Response.ok(ApiResponse.success(pais)).build();
    }

    @POST
    @Transactional
    @Operation(summary = "Create country", description = "Create a new country")
    @APIResponse(responseCode = "201", description = "Country created",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "400", description = "Invalid input")
    public Response createPais(@Valid Pais pais) {
        LOG.info("POST /api/paises - Creating country: " + pais.nombre);
        pais.persist();
        return Response.status(Response.Status.CREATED)
                .entity(ApiResponse.success("Country created successfully", pais))
                .build();
    }

    @PUT
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Update country", description = "Update an existing country")
    @APIResponse(responseCode = "200", description = "Country updated",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "Country not found")
    public Response updatePais(
            @Parameter(description = "Country ID", required = true)
            @PathParam("id") Long id,
            @Valid Pais paisUpdate) {
        LOG.info("PUT /api/paises/" + id);
        Pais pais = validationService.validatePaisExists(id);
        pais.nombre = paisUpdate.nombre;
        pais.persist();
        return Response.ok(ApiResponse.success("Country updated successfully", pais)).build();
    }

    @DELETE
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Delete country", description = "Delete a country if it has no related records")
    @APIResponse(responseCode = "200", description = "Country deleted")
    @APIResponse(responseCode = "404", description = "Country not found")
    @APIResponse(responseCode = "400", description = "Cannot delete country with related records")
    public Response deletePais(
            @Parameter(description = "Country ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("DELETE /api/paises/" + id);
        Pais pais = validationService.validatePaisExists(id);
        validationService.validatePaisCanBeDeleted(pais);
        pais.delete();
        return Response.ok(ApiResponse.success("Country deleted successfully", null)).build();
    }

    @GET
    @Path("/search")
    @Operation(summary = "Search country by name", description = "Find a country by its name")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "Country not found")
    public Response searchPaisByNombre(
            @Parameter(description = "Country name", required = true)
            @QueryParam("nombre") String nombre) {
        LOG.info("GET /api/paises/search?nombre=" + nombre);
        Pais pais = Pais.findByNombre(nombre);
        if (pais == null) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(ApiResponse.error("Country not found"))
                    .build();
        }
        return Response.ok(ApiResponse.success(pais)).build();
    }
}

// Made with Bob
