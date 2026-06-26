package com.ecommerce.service;

import com.ecommerce.dto.CreateOrdenRequest;
import com.ecommerce.entity.*;
import com.ecommerce.exception.BusinessException;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;
import jakarta.transaction.Transactional;
import org.jboss.logging.Logger;

import java.time.LocalDateTime;

/**
 * Service for order business logic
 */
@ApplicationScoped
public class OrdenService {

    private static final Logger LOG = Logger.getLogger(OrdenService.class);

    @Inject
    ValidationService validationService;

    /**
     * Create a new order with items
     * @param request Order creation request
     * @return Created order
     */
    @Transactional
    public Orden createOrden(CreateOrdenRequest request) {
        LOG.info("Creating order for client ID: " + request.idCliente);

        // Validate client exists
        Cliente cliente = validationService.validateClienteExists(request.idCliente);

        // Create order
        Orden orden = new Orden(cliente, LocalDateTime.now());

        // Process each item
        for (CreateOrdenRequest.OrdenItemRequest itemRequest : request.items) {
            // Validate product exists
            Producto producto = validationService.validateProductoExists(itemRequest.idProducto);

            // Validate sufficient stock
            validationService.validateSufficientStock(producto, itemRequest.cantidad);

            // Create item with current product price
            Item item = new Item(orden, producto, itemRequest.cantidad, producto.valorVenta);

            // Reduce product stock
            producto.reduceStock(itemRequest.cantidad);
            producto.persist();

            // Add item to order
            orden.addItem(item);
        }

        // Persist order (cascade will persist items)
        orden.persist();

        LOG.info("Order created successfully. ID: " + orden.idOrden + ", Total: " + orden.calculateTotal());
        return orden;
    }

    /**
     * Cancel an order and restore stock
     * @param idOrden Order ID
     */
    @Transactional
    public void cancelOrden(Long idOrden) {
        LOG.info("Cancelling order ID: " + idOrden);

        // Validate order exists
        Orden orden = validationService.validateOrdenExists(idOrden);

        // Restore stock for each item
        for (Item item : orden.items) {
            Producto producto = item.producto;
            producto.increaseStock(item.cantidad);
            producto.persist();
            LOG.debug("Restored " + item.cantidad + " units of product: " + producto.nombre);
        }

        // Delete order (cascade will delete items)
        orden.delete();

        LOG.info("Order cancelled successfully. ID: " + idOrden);
    }

    /**
     * Add item to existing order
     * @param idOrden Order ID
     * @param idProducto Product ID
     * @param cantidad Quantity
     * @return Updated order
     */
    @Transactional
    public Orden addItemToOrden(Long idOrden, Long idProducto, Integer cantidad) {
        LOG.info("Adding item to order. Order ID: " + idOrden + ", Product ID: " + idProducto);

        // Validate order exists
        Orden orden = validationService.validateOrdenExists(idOrden);

        // Validate product exists
        Producto producto = validationService.validateProductoExists(idProducto);

        // Check if item already exists in order
        Item existingItem = Item.findByOrdenAndProducto(idOrden, idProducto);
        if (existingItem != null) {
            throw new BusinessException("Product already exists in this order. Use update instead.");
        }

        // Validate sufficient stock
        validationService.validateSufficientStock(producto, cantidad);

        // Create new item
        Item item = new Item(orden, producto, cantidad, producto.valorVenta);

        // Reduce product stock
        producto.reduceStock(cantidad);
        producto.persist();

        // Add item to order
        orden.addItem(item);
        orden.persist();

        LOG.info("Item added successfully to order ID: " + idOrden);
        return orden;
    }

    /**
     * Remove item from order
     * @param idOrden Order ID
     * @param idProducto Product ID
     * @return Updated order
     */
    @Transactional
    public Orden removeItemFromOrden(Long idOrden, Long idProducto) {
        LOG.info("Removing item from order. Order ID: " + idOrden + ", Product ID: " + idProducto);

        // Validate order exists
        Orden orden = validationService.validateOrdenExists(idOrden);

        // Find item
        Item item = Item.findByOrdenAndProducto(idOrden, idProducto);
        if (item == null) {
            throw new BusinessException("Item not found in order");
        }

        // Restore product stock
        Producto producto = item.producto;
        producto.increaseStock(item.cantidad);
        producto.persist();

        // Remove item from order
        orden.removeItem(item);
        item.delete();

        // Check if order still has items
        if (!orden.hasItems()) {
            LOG.warn("Order " + idOrden + " has no items after removal");
        }

        orden.persist();

        LOG.info("Item removed successfully from order ID: " + idOrden);
        return orden;
    }

    /**
     * Update item quantity in order
     * @param idOrden Order ID
     * @param idProducto Product ID
     * @param newCantidad New quantity
     * @return Updated order
     */
    @Transactional
    public Orden updateItemQuantity(Long idOrden, Long idProducto, Integer newCantidad) {
        LOG.info("Updating item quantity. Order ID: " + idOrden + ", Product ID: " + idProducto + ", New quantity: " + newCantidad);

        if (newCantidad <= 0) {
            throw new BusinessException("Quantity must be greater than 0");
        }

        // Validate order exists
        Orden orden = validationService.validateOrdenExists(idOrden);

        // Find item
        Item item = Item.findByOrdenAndProducto(idOrden, idProducto);
        if (item == null) {
            throw new BusinessException("Item not found in order");
        }

        Producto producto = item.producto;
        int oldCantidad = item.cantidad;
        int difference = newCantidad - oldCantidad;

        if (difference > 0) {
            // Increasing quantity - need more stock
            validationService.validateSufficientStock(producto, difference);
            producto.reduceStock(difference);
        } else if (difference < 0) {
            // Decreasing quantity - restore stock
            producto.increaseStock(Math.abs(difference));
        }

        // Update item quantity
        item.cantidad = newCantidad;
        item.persist();
        producto.persist();

        LOG.info("Item quantity updated successfully. Old: " + oldCantidad + ", New: " + newCantidad);
        return orden;
    }
}

// Made with Bob
