package com.ecommerce.resource;

import com.ecommerce.dto.ApiResponse;
import com.ecommerce.entity.Clase;
import com.ecommerce.entity.Producto;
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
 * REST Resource for Product (Producto) operations
 */
@Path("/api/productos")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
@Tag(name = "Products", description = "Product management operations")
public class ProductoResource {

    private static final Logger LOG = Logger.getLogger(ProductoResource.class);

    @Inject
    ValidationService validationService;

    @GET
    @Operation(summary = "Get all products", description = "Retrieve a list of all products")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getAllProductos() {
        LOG.info("GET /api/productos - Getting all products");
        List<Producto> productos = Producto.listAll();
        return Response.ok(ApiResponse.success(productos)).build();
    }

    @GET
    @Path("/{id}")
    @Operation(summary = "Get product by ID", description = "Retrieve a specific product by ID")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Product not found")
    public Response getProductoById(
            @Parameter(description = "Product ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("GET /api/productos/" + id);
        Producto producto = validationService.validateProductoExists(id);
        return Response.ok(ApiResponse.success(producto)).build();
    }

    @GET
    @Path("/sku/{sku}")
    @Operation(summary = "Get product by SKU", description = "Find product by SKU")
    @APIResponse(responseCode = "200", description = "Success")
    @APIResponse(responseCode = "404", description = "Product not found")
    public Response getProductoBySku(
            @Parameter(description = "Product SKU", required = true)
            @PathParam("sku") Integer sku) {
        LOG.info("GET /api/productos/sku/" + sku);
        Producto producto = Producto.findBySku(sku);
        if (producto == null) {
            return Response.status(Response.Status.NOT_FOUND)
                    .entity(ApiResponse.error("Product not found"))
                    .build();
        }
        return Response.ok(ApiResponse.success(producto)).build();
    }

    @GET
    @Path("/clase/{idTipo}")
    @Operation(summary = "Get products by class", description = "Retrieve all products of a specific class")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getProductosByClase(
            @Parameter(description = "Product class ID", required = true)
            @PathParam("idTipo") Long idTipo) {
        LOG.info("GET /api/productos/clase/" + idTipo);
        validationService.validateClaseExists(idTipo);
        List<Producto> productos = Producto.findByClase(idTipo);
        return Response.ok(ApiResponse.success(productos)).build();
    }

    @GET
    @Path("/low-stock")
    @Operation(summary = "Get low stock products", description = "Retrieve products with stock below threshold")
    @APIResponse(responseCode = "200", description = "Success")
    public Response getLowStockProductos(
            @Parameter(description = "Stock threshold", required = false)
            @QueryParam("threshold") @DefaultValue("10") Integer threshold) {
        LOG.info("GET /api/productos/low-stock?threshold=" + threshold);
        List<Producto> productos = Producto.findLowStock(threshold);
        return Response.ok(ApiResponse.success(productos)).build();
    }

    @GET
    @Path("/search")
    @Operation(summary = "Search products by name", description = "Find products by name (partial match)")
    @APIResponse(responseCode = "200", description = "Success")
    public Response searchProductos(
            @Parameter(description = "Product name", required = true)
            @QueryParam("nombre") String nombre) {
        LOG.info("GET /api/productos/search?nombre=" + nombre);
        List<Producto> productos = Producto.searchByNombre(nombre);
        return Response.ok(ApiResponse.success(productos)).build();
    }

    @POST
    @Transactional
    @Operation(summary = "Create product", description = "Create a new product")
    @APIResponse(responseCode = "201", description = "Product created")
    @APIResponse(responseCode = "400", description = "Invalid input")
    public Response createProducto(@Valid Producto producto) {
        LOG.info("POST /api/productos - Creating product: " + producto.nombre);
        
        // Validate SKU uniqueness
        validationService.validateUniqueSku(producto.sku, null);
        
        // Validate and set product class
        if (producto.clase != null && producto.clase.idTipo != null) {
            Clase clase = validationService.validateClaseExists(producto.clase.idTipo);
            producto.clase = clase;
        }
        
        // Validate prices
        validationService.validateProductPrices(producto);
        
        producto.persist();
        return Response.status(Response.Status.CREATED)
                .entity(ApiResponse.success("Product created successfully", producto))
                .build();
    }

    @PUT
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Update product", description = "Update an existing product")
    @APIResponse(responseCode = "200", description = "Product updated")
    @APIResponse(responseCode = "404", description = "Product not found")
    public Response updateProducto(
            @Parameter(description = "Product ID", required = true)
            @PathParam("id") Long id,
            @Valid Producto productoUpdate) {
        LOG.info("PUT /api/productos/" + id);
        Producto producto = validationService.validateProductoExists(id);
        
        // Validate SKU uniqueness if changed
        if (!producto.sku.equals(productoUpdate.sku)) {
            validationService.validateUniqueSku(productoUpdate.sku, id);
        }
        
        // Update fields
        producto.nombre = productoUpdate.nombre;
        producto.sku = productoUpdate.sku;
        producto.stock = productoUpdate.stock;
        producto.foto = productoUpdate.foto;
        producto.valorCosto = productoUpdate.valorCosto;
        producto.valorVenta = productoUpdate.valorVenta;
        
        // Update class if provided
        if (productoUpdate.clase != null && productoUpdate.clase.idTipo != null) {
            Clase clase = validationService.validateClaseExists(productoUpdate.clase.idTipo);
            producto.clase = clase;
        }
        
        // Validate prices
        validationService.validateProductPrices(producto);
        
        producto.persist();
        return Response.ok(ApiResponse.success("Product updated successfully", producto)).build();
    }

    @PATCH
    @Path("/{id}/stock")
    @Transactional
    @Operation(summary = "Update product stock", description = "Update only the stock of a product")
    @APIResponse(responseCode = "200", description = "Stock updated")
    @APIResponse(responseCode = "404", description = "Product not found")
    public Response updateStock(
            @Parameter(description = "Product ID", required = true)
            @PathParam("id") Long id,
            @Parameter(description = "New stock value", required = true)
            @QueryParam("stock") Integer stock) {
        LOG.info("PATCH /api/productos/" + id + "/stock?stock=" + stock);
        Producto producto = validationService.validateProductoExists(id);
        producto.stock = stock;
        producto.persist();
        return Response.ok(ApiResponse.success("Stock updated successfully", producto)).build();
    }

    @DELETE
    @Path("/{id}")
    @Transactional
    @Operation(summary = "Delete product", description = "Delete a product")
    @APIResponse(responseCode = "200", description = "Product deleted")
    @APIResponse(responseCode = "404", description = "Product not found")
    public Response deleteProducto(
            @Parameter(description = "Product ID", required = true)
            @PathParam("id") Long id) {
        LOG.info("DELETE /api/productos/" + id);
        Producto producto = validationService.validateProductoExists(id);
        producto.delete();
        return Response.ok(ApiResponse.success("Product deleted successfully", null)).build();
    }
}

// Made with Bob
