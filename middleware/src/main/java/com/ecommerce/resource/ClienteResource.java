package com.ecommerce.resource;

import com.ecommerce.dto.ApiResponse;
import com.ecommerce.entity.Ciudad;
import com.ecommerce.entity.Cliente;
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
 * REST Resource for Client (Cliente) operations
 */
@Path("/api/clientes")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Tag(name = "Clients", description = "Client management operations")
public class ClienteResource {

    private static final Logger LOG = Logger.getLogger(ClienteResource.class);

    @Inject
    ValidationService validationService;

    @GET
    @Operation(summary = "Get all clients", description = "Retrieve a list of all clients")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getAllClientes() {
        LOG.info("GET /api/clientes - Getting all clients");
        List<Cliente> clientes = Cliente.listAll();
        return Response.ok(ApiResponse.success(clientes)).build();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get client by ID", description = "Retrieve a specific client by ID")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Client not found")
    public Response getClienteById(
            @Parameter(description = "Client ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/clientes/" + id);
        Cliente cliente = validationService.validateClienteExists(id);
        return Response.ok(ApiResponse.success(cliente)).build();
    }

    @GET
    @Path("/email/{email}")
    @Operation(summary = "Get client by email", description = "Find client by email address")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Client not found")
    public Response getClienteByEmail(
            @Parameter(description = "Client email", required = true)
            @PathParam("email") String email) {
        LOG.info("GET /api/clientes/email/" + email);
        Cliente cliente = Cliente.findByEmail(email);
        if (cliente == null) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(ApiResponse.error("Client not found"))
                    .build();
        }
        return Response.ok(ApiResponse.success(cliente)).build();
    }

    @GET
    @Path("/pais/{idPais}")
    @Operation(summary = "Get clients by country", description = "Retrieve all clients from a specific country")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getClientesByPais(
            @Parameter(description = "Country ID", required = true)
            @PathParam("idPais") Long idPais) {
        LOG.info("GET /api/clientes/pais/" + idPais);
        validationService.validatePaisExists(idPais);
        List<Cliente> clientes = Cliente.findByPais(idPais);
        return Response.ok(ApiResponse.success(clientes)).build();
    }

    @GET
    @Path("/ciudad/{idCiudad}")
    @Operation(summary = "Get clients by city", description = "Retrieve all clients from a specific city")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getClientesByCiudad(
            @Parameter(description = "City ID", required = true)
            @PathParam("idCiudad") Long idCiudad) {
        LOG.info("GET /api/clientes/ciudad/" + idCiudad);
        validationService.validateCiudadExists(idCiudad);
        List<Cliente> clientes = Cliente.findByCiudad(idCiudad);
        return Response.ok(ApiResponse.success(clientes)).build();
    }

    @POST
    @Transactional
    @Operation(summary = "Create client", description = "Create a new client")
    @APIResponse(responseCode = "201", description = "Client created")
    @APIResponse(responseCode = "400", description = "Invalid input")
    public Response createCliente(@Valid Cliente cliente) {
        LOG.info("POST /api/clientes - Creating client: " + cliente.nombre);
        
        // Validate email uniqueness
        validationService.validateUniqueEmail(cliente.correoElectronico, null);
        
        // Validate and set country
        if (cliente.pais != null && cliente.pais.idPais != null) {
            Pais pais = validationService.validatePaisExists(cliente.pais.idPais);
            cliente.pais = pais;
        }
        
        // Validate and set city
        if (cliente.ciudad != null && cliente.ciudad.idCiudad != null) {
            Ciudad ciudad = validationService.validateCiudadExists(cliente.ciudad.idCiudad);
            cliente.ciudad = ciudad;
            
            // Validate city belongs to country
            validationService.validateCiudadBelongsToPais(ciudad, cliente.pais.idPais);
        }
        
        cliente.persist();
        return Response.status(Response.Status.CREATED)
                .entity(ApiResponse.success("Client created successfully", cliente))
                .build();
    }

    @PUT
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Update client", description = "Update an existing client")
    @APIResponse(responseCode = "200", description = "Client updated")
    @APIResponse(responseCode = "404", description = "Client not found")
    public Response updateCliente(
            @Parameter(description = "Client ID", required = true)
            @PathParam("id") Long id,
            @Valid Cliente clienteUpdate) {
        LOG.info("PUT /api/clientes/" + id);
        Cliente cliente = validationService.validateClienteExists(id);
        
        // Validate email uniqueness if changed
        if (!cliente.correoElectronico.equals(clienteUpdate.correoElectronico)) {
            validationService.validateUniqueEmail(clienteUpdate.correoElectronico, id);
        }
        
        // Update fields
        cliente.nombre = clienteUpdate.nombre;
        cliente.direccion = clienteUpdate.direccion;
        cliente.telefono = clienteUpdate.telefono;
        cliente.correoElectronico = clienteUpdate.correoElectronico;
        
        // Update country if provided
        if (clienteUpdate.pais != null && clienteUpdate.pais.idPais != null) {
            Pais pais = validationService.validatePaisExists(clienteUpdate.pais.idPais);
            cliente.pais = pais;
        }
        
        // Update city if provided
        if (clienteUpdate.ciudad != null && clienteUpdate.ciudad.idCiudad != null) {
            Ciudad ciudad = validationService.validateCiudadExists(clienteUpdate.ciudad.idCiudad);
            cliente.ciudad = ciudad;
            
            // Validate city belongs to country
            validationService.validateCiudadBelongsToPais(ciudad, cliente.pais.idPais);
        }
        
        cliente.persist();
        return Response.ok(ApiResponse.success("Client updated successfully", cliente)).build();
    }

    @DELETE
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Delete client", description = "Delete a client")
    @APIResponse(responseCode = "200", description = "Client deleted")
    @APIResponse(responseCode = "404", description = "Client not found")
    public Response deleteCliente(
            @Parameter(description = "Client ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("DELETE /api/clientes/" + id);
        Cliente cliente = validationService.validateClienteExists(id);
        cliente.delete();
        return Response.ok(ApiResponse.success("Client deleted successfully", null)).build();
    }
}

// Made with Bob
