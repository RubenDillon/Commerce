package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;
import java.util.Objects;

/**
 * Entity representing an Order Item (Item)
 * Maps to the Items table in the database
 * Uses composite primary key (IdOrden, IdProducto)
 */
@Entity
@Table(name = "Items")
@IdClass(Item.ItemId.class)
@Schema(description = "Order item entity")
public class Item extends PanacheEntityBase {

    @Id
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdOrden", nullable = false)
    @Schema(description = "Order reference", required = true)
    public Orden orden;

    @Id
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdProducto", nullable = false)
    @Schema(description = "Product reference", required = true)
    public Producto producto;

    @NotNull(message = "Quantity is required")
    @Min(value = 1, message = "Quantity must be at least 1")
    @Column(name = "Cantidad", nullable = false)
    @Schema(description = "Item quantity", example = "2", required = true)
    public Integer cantidad;

    @NotNull(message = "Sale price is required")
    @DecimalMin(value = "0.0", inclusive = false, message = "Sale price must be greater than 0")
    @Digits(integer = 10, fraction = 2, message = "Sale price must have at most 10 integer digits and 2 decimal digits")
    @Column(name = "PrecioVenta", precision = 10, scale = 2, nullable = false)
    @Schema(description = "Sale price at time of order", example = "500000.00", required = true)
    public BigDecimal precioVenta;

    /**
     * Default constructor
     */
    public Item() {
    }

    /**
     * Constructor with parameters
     * @param orden Order reference
     * @param producto Product reference
     * @param cantidad Quantity
     * @param precioVenta Sale price
     */
    public Item(Orden orden, Producto producto, Integer cantidad, BigDecimal precioVenta) {
        this.orden = orden;
        this.producto = producto;
        this.cantidad = cantidad;
        this.precioVenta = precioVenta;
    }

    /**
     * Find items by order
     * @param idOrden Order ID
     * @return List of items
     */
    public static List<Item> findByOrden(Long idOrden) {
        return list("orden.idOrden", idOrden);
    }

    /**
     * Find items by product
     * @param idProducto Product ID
     * @return List of items
     */
    public static List<Item> findByProducto(Long idProducto) {
        return list("producto.idProducto", idProducto);
    }

    /**
     * Find item by order and product
     * @param idOrden Order ID
     * @param idProducto Product ID
     * @return Item entity or null
     */
    public static Item findByOrdenAndProducto(Long idOrden, Long idProducto) {
        return find("orden.idOrden = ?1 and producto.idProducto = ?2", idOrden, idProducto).firstResult();
    }

    /**
     * Calculate subtotal (quantity * price)
     * @return Subtotal amount
     */
    public BigDecimal calculateSubtotal() {
        if (cantidad == null || precioVenta == null) {
            return BigDecimal.ZERO;
        }
        return precioVenta.multiply(new BigDecimal(cantidad));
    }

    /**
     * Validate item (product has sufficient stock)
     * @return true if valid
     */
    public boolean isValid() {
        if (producto == null || cantidad == null || cantidad <= 0) {
            return false;
        }
        return producto.hasSufficientStock(cantidad);
    }

    /**
     * Check if product has sufficient stock for this item
     * @return true if has sufficient stock
     */
    public boolean hasSufficientStock() {
        return producto != null && producto.hasSufficientStock(cantidad);
    }

    /**
     * Set price from product's current sale price
     */
    public void setPriceFromProduct() {
        if (producto != null && producto.valorVenta != null) {
            this.precioVenta = producto.valorVenta;
        }
    }

    @Override
    public String toString() {
        return "Item{" +
                "orden=" + (orden != null ? orden.idOrden : "null") +
                ", producto=" + (producto != null ? producto.nombre : "null") +
                ", cantidad=" + cantidad +
                ", precioVenta=" + precioVenta +
                ", subtotal=" + calculateSubtotal() +
                '}';
    }

    /**
     * Composite primary key class for Item
     */
    public static class ItemId implements Serializable {
        public Long orden;
        public Long producto;

        public ItemId() {
        }

        public ItemId(Long orden, Long producto) {
            this.orden = orden;
            this.producto = producto;
        }

        @Override
        public boolean equals(Object o) {
            if (this == o) return true;
            if (o == null || getClass() != o.getClass()) return false;
            ItemId itemId = (ItemId) o;
            return Objects.equals(orden, itemId.orden) &&
                   Objects.equals(producto, itemId.producto);
        }

        @Override
        public int hashCode() {
            return Objects.hash(orden, producto);
        }
    }
}

// Made with Bob
