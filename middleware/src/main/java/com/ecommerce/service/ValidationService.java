package com.ecommerce.service;

import com.ecommerce.entity.*;
import com.ecommerce.exception.BusinessException;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.persistence.EntityNotFoundException;

/**
 * Service for business logic validation
 */
@ApplicationScoped
public class ValidationService {

    /**
     * Validate that a country exists
     * @param idPais Country ID
     * @return Pais entity
     * @throws EntityNotFoundException if country not found
     */
    public Pais validatePaisExists(Long idPais) {
        Pais pais = Pais.findById(idPais);
        if (pais == null) {
            throw new EntityNotFoundException("Country with ID " + idPais + " not found");
        }
        return pais;
    }

    /**
     * Validate that a city exists
     * @param idCiudad City ID
     * @return Ciudad entity
     * @throws EntityNotFoundException if city not found
     */
    public Ciudad validateCiudadExists(Long idCiudad) {
        Ciudad ciudad = Ciudad.findById(idCiudad);
        if (ciudad == null) {
            throw new EntityNotFoundException("City with ID " + idCiudad + " not found");
        }
        return ciudad;
    }

    /**
     * Validate that a client exists
     * @param idCliente Client ID
     * @return Cliente entity
     * @throws EntityNotFoundException if client not found
     */
    public Cliente validateClienteExists(Long idCliente) {
        Cliente cliente = Cliente.findById(idCliente);
        if (cliente == null) {
            throw new EntityNotFoundException("Client with ID " + idCliente + " not found");
        }
        return cliente;
    }

    /**
     * Validate that a product class exists
     * @param idTipo Class ID
     * @return Clase entity
     * @throws EntityNotFoundException if class not found
     */
    public Clase validateClaseExists(Long idTipo) {
        Clase clase = Clase.findById(idTipo);
        if (clase == null) {
            throw new EntityNotFoundException("Product class with ID " + idTipo + " not found");
        }
        return clase;
    }

    /**
     * Validate that a product exists
     * @param idProducto Product ID
     * @return Producto entity
     * @throws EntityNotFoundException if product not found
     */
    public Producto validateProductoExists(Long idProducto) {
        Producto producto = Producto.findById(idProducto);
        if (producto == null) {
            throw new EntityNotFoundException("Product with ID " + idProducto + " not found");
        }
        return producto;
    }

    /**
     * Validate that an order exists
     * @param idOrden Order ID
     * @return Orden entity
     * @throws EntityNotFoundException if order not found
     */
    public Orden validateOrdenExists(Long idOrden) {
        Orden orden = Orden.findById(idOrden);
        if (orden == null) {
            throw new EntityNotFoundException("Order with ID " + idOrden + " not found");
        }
        return orden;
    }

    /**
     * Validate that city belongs to country
     * @param ciudad City entity
     * @param idPais Country ID
     * @throws BusinessException if city doesn't belong to country
     */
    public void validateCiudadBelongsToPais(Ciudad ciudad, Long idPais) {
        if (!ciudad.belongsToPais(idPais)) {
            throw new BusinessException(
                "City '" + ciudad.ciudad + "' does not belong to the specified country"
            );
        }
    }

    /**
     * Validate that a country can be deleted
     * @param pais Country entity
     * @throws BusinessException if country cannot be deleted
     */
    public void validatePaisCanBeDeleted(Pais pais) {
        if (!pais.canBeDeleted()) {
            throw new BusinessException(
                "Cannot delete country '" + pais.nombre + "' because it has related cities or clients"
            );
        }
    }

    /**
     * Validate that a city can be deleted
     * @param ciudad City entity
     * @throws BusinessException if city cannot be deleted
     */
    public void validateCiudadCanBeDeleted(Ciudad ciudad) {
        if (!ciudad.canBeDeleted()) {
            throw new BusinessException(
                "Cannot delete city '" + ciudad.ciudad + "' because it has related clients"
            );
        }
    }

    /**
     * Validate that a product class can be deleted
     * @param clase Class entity
     * @throws BusinessException if class cannot be deleted
     */
    public void validateClaseCanBeDeleted(Clase clase) {
        if (!clase.canBeDeleted()) {
            throw new BusinessException(
                "Cannot delete product class '" + clase.nombre + "' because it has related products"
            );
        }
    }

    /**
     * Validate that product has sufficient stock
     * @param producto Product entity
     * @param cantidad Required quantity
     * @throws BusinessException if insufficient stock
     */
    public void validateSufficientStock(Producto producto, Integer cantidad) {
        if (!producto.hasSufficientStock(cantidad)) {
            throw new BusinessException(
                "Insufficient stock for product '" + producto.nombre + 
                "'. Available: " + producto.stock + ", Required: " + cantidad
            );
        }
    }

    /**
     * Validate that product prices are valid
     * @param producto Product entity
     * @throws BusinessException if prices are invalid
     */
    public void validateProductPrices(Producto producto) {
        if (!producto.validatePrices()) {
            throw new BusinessException(
                "Sale price must be greater than cost price for product '" + producto.nombre + "'"
            );
        }
    }

    /**
     * Validate that email is unique
     * @param email Email to validate
     * @param excludeClientId Client ID to exclude from check (for updates)
     * @throws BusinessException if email already exists
     */
    public void validateUniqueEmail(String email, Long excludeClientId) {
        Cliente existing = Cliente.findByEmail(email);
        if (existing != null && !existing.idCliente.equals(excludeClientId)) {
            throw new BusinessException("Email '" + email + "' is already registered");
        }
    }

    /**
     * Validate that SKU is unique
     * @param sku SKU to validate
     * @param excludeProductId Product ID to exclude from check (for updates)
     * @throws BusinessException if SKU already exists
     */
    public void validateUniqueSku(Integer sku, Long excludeProductId) {
        Producto existing = Producto.findBySku(sku);
        if (existing != null && !existing.idProducto.equals(excludeProductId)) {
            throw new BusinessException("SKU " + sku + " is already in use");
        }
    }
}

// Made with Bob
