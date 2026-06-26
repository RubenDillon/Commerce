package com.ecommerce.resource;

import com.ecommerce.dto.ApiResponse;
import com.ecommerce.entity.Ciudad;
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
 * REST Resource for City (Ciudad) operations
 */
@Path("/api/ciudades")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Tag(name = "Cities", description = "City management operations")
public class CiudadResource {

    private static final Logger LOG = Logger.getLogger(CiudadResource.class);

    @Inject
    ValidationService validationService;

    @GET
    @Operation(summary = "Get all cities", description = "Retrieve a list of all cities")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    public Response getAllCiudades() {
        LOG.info("GET /api/ciudades - Getting all cities");
        List<Ciudad> ciudades = Ciudad.listAll();
        return Response.ok(ApiResponse.success(ciudades)).build();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get city by ID", description = "Retrieve a specific city by its ID")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "City not found")
    public Response getCiudadById(
            @Parameter(description = "City ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/ciudades/" + id);
        Ciudad ciudad = validationService.validateCiudadExists(id);
        return Response.ok(ApiResponse.success(ciudad)).build();
    }

    @GET
    @Path("/pais/{idPais}")
    @Operation(summary = "Get cities by country", description = "Retrieve all cities for a specific country")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "Country not found")
    public Response getCiudadesByPais(
            @Parameter(description = "Country ID", required = true)
            @PathParam("idPais") Long idPais) {
        LOG.info("GET /api/ciudades/pais/" + idPais);
        validationService.validatePaisExists(idPais);
        List<Ciudad> ciudades = Ciudad.findByPais(idPais);
        return Response.ok(ApiResponse.success(ciudades)).build();
    }

    @POST
    @Transactional
    @Operation(summary = "Create city", description = "Create a new city")
    @APIResponse(responseCode = "201", description = "City created",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "400", description = "Invalid input")
    public Response createCiudad(@Valid Ciudad ciudad) {
        LOG.info("POST /api/ciudades - Creating city: " + ciudad.ciudad);
        
        // Validate that the country exists
        if (ciudad.pais != null && ciudad.pais.idPais != null) {
            Pais pais = validationService.validatePaisExists(ciudad.pais.idPais);
            ciudad.pais = pais;
        }
        
        ciudad.persist();
        return Response.status(Response.Status.CREATED)
                .entity(ApiResponse.success("City created successfully", ciudad))
                .build();
    }

    @PUT
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Update city", description = "Update an existing city")
    @APIResponse(responseCode = "200", description = "City updated",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "City not found")
    public Response updateCiudad(
            @Parameter(description = "City ID", required = true)
            @PathParam("id") Long id,
            @Valid Ciudad ciudadUpdate) {
        LOG.info("PUT /api/ciudades/" + id);
        Ciudad ciudad = validationService.validateCiudadExists(id);
        
        // Update country if provided
        if (ciudadUpdate.pais != null && ciudadUpdate.pais.idPais != null) {
            Pais pais = validationService.validatePaisExists(ciudadUpdate.pais.idPais);
            ciudad.pais = pais;
        }
        
        ciudad.ciudad = ciudadUpdate.ciudad;
        ciudad.persist();
        return Response.ok(ApiResponse.success("City updated successfully", ciudad)).build();
    }

    @DELETE
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Delete city", description = "Delete a city if it has no related records")
    @APIResponse(responseCode = "200", description = "City deleted")
    @APIResponse(responseCode = "404", description = "City not found")
    @APIResponse(responseCode = "400", description = "Cannot delete city with related records")
    public Response deleteCiudad(
            @Parameter(description = "City ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("DELETE /api/ciudades/" + id);
        Ciudad ciudad = validationService.validateCiudadExists(id);
        validationService.validateCiudadCanBeDeleted(ciudad);
        ciudad.delete();
        return Response.ok(ApiResponse.success("City deleted successfully", null)).build();
    }

    @GET
    @Path("/search")
    @Operation(summary = "Search city", description = "Find a city by name and country")
    @APIResponse(responseCode = "200", description = "Success",
            content = @Content(schema = @Schema(implementation = ApiResponse.class)))
    @APIResponse(responseCode = "404", description = "City not found")
    public Response searchCiudad(
            @Parameter(description = "City name", required = true)
            @QueryParam("ciudad") String ciudad,
            @Parameter(description = "Country ID", required = true)
            @QueryParam("idPais") Long idPais) {
        LOG.info("GET /api/ciudades/search?ciudad=" + ciudad + "&idPais=" + idPais);
        validationService.validatePaisExists(idPais);
        Ciudad foundCiudad = Ciudad.findByCiudadAndPais(ciudad, idPais);
        if (foundCiudad == null) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(ApiResponse.error("City not found"))
                    .build();
        }
        return Response.ok(ApiResponse.success(foundCiudad)).build();
    }
}

// Made with Bob
