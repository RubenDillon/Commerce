package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.math.BigDecimal;
import java.util.List;

/**
 * Entity representing a Product (Producto)
 * Maps to the Productos table in the database
 */
@Entity
@Table(name = "Productos")
@Schema(description = "Product entity")
public class Producto extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdProducto")
    @Schema(description = "Product ID", example = "1")
    public Long idProducto;

    @NotBlank(message = "Product name is required")
    @Size(max = 50, message = "Product name must not exceed 50 characters")
    @Column(name = "Nombre", length = 50, nullable = false)
    @Schema(description = "Product name", example = "PlayStation 5", required = true)
    public String nombre;

    @NotNull(message = "SKU is required")
    @Column(name = "SKU", nullable = false, unique = true)
    @Schema(description = "Product SKU", example = "100001", required = true)
    public Integer sku;

    @NotNull(message = "Product type is required")
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdTipo", nullable = false)
    @Schema(description = "Product class/type reference", required = true)
    public Clase clase;

    @NotNull(message = "Stock is required")
    @Min(value = 0, message = "Stock cannot be negative")
    @Column(name = "Stock", nullable = false)
    @Schema(description = "Available stock", example = "50", required = true)
    public Integer stock;

    @Size(max = 500, message = "Photo URL must not exceed 500 characters")
    @Column(name = "Foto", length = 500)
    @Schema(description = "Product photo URL", example = "https://images.unsplash.com/photo-1606813907291-d86efa9b94db")
    public String foto;

    @NotNull(message = "Cost value is required")
    @DecimalMin(value = "0.0", inclusive = false, message = "Cost value must be greater than 0")
    @Digits(integer = 10, fraction = 2, message = "Cost value must have at most 10 integer digits and 2 decimal digits")
    @Column(name = "Valor_costo", precision = 10, scale = 2, nullable = false)
    @Schema(description = "Product cost value", example = "350000.00", required = true)
    public BigDecimal valorCosto;

    @NotNull(message = "Sale value is required")
    @DecimalMin(value = "0.0", inclusive = false, message = "Sale value must be greater than 0")
    @Digits(integer = 10, fraction = 2, message = "Sale value must have at most 10 integer digits and 2 decimal digits")
    @Column(name = "Valor_venta", precision = 10, scale = 2, nullable = false)
    @Schema(description = "Product sale value", example = "500000.00", required = true)
    public BigDecimal valorVenta;

    @OneToMany(mappedBy = "producto", fetch = FetchType.LAZY)
    @Schema(hidden = true)
    public List<Item> items;

    /**
     * Default constructor
     */
    public Producto() {
    }

    /**
     * Constructor with parameters
     */
    public Producto(String nombre, Integer sku, Clase clase, Integer stock, 
                    String foto, BigDecimal valorCosto, BigDecimal valorVenta) {
        this.nombre = nombre;
        this.sku = sku;
        this.clase = clase;
        this.stock = stock;
        this.foto = foto;
        this.valorCosto = valorCosto;
        this.valorVenta = valorVenta;
    }

    /**
     * Find product by SKU
     * @param sku Product SKU
     * @return Producto entity or null
     */
    public static Producto findBySku(Integer sku) {
        return find("sku", sku).firstResult();
    }

    /**
     * Find products by class/type
     * @param idTipo Class ID
     * @return List of products
     */
    public static List<Producto> findByClase(Long idTipo) {
        return list("clase.idTipo", idTipo);
    }

    /**
     * Find products with low stock
     * @param threshold Stock threshold
     * @return List of products
     */
    public static List<Producto> findLowStock(Integer threshold) {
        return list("stock <= ?1", threshold);
    }

    /**
     * Find products by name (partial match)
     * @param nombre Product name
     * @return List of products
     */
    public static List<Producto> searchByNombre(String nombre) {
        return list("LOWER(nombre) LIKE LOWER(?1)", "%" + nombre + "%");
    }

    /**
     * Validate that sale value is greater than cost value
     * @return true if valid
     */
    public boolean validatePrices() {
        if (valorCosto == null || valorVenta == null) {
            return false;
        }
        return valorVenta.compareTo(valorCosto) > 0;
    }

    /**
     * Check if product has sufficient stock
     * @param cantidad Required quantity
     * @return true if has sufficient stock
     */
    public boolean hasSufficientStock(Integer cantidad) {
        return this.stock != null && this.stock >= cantidad;
    }

    /**
     * Reduce stock
     * @param cantidad Quantity to reduce
     * @return true if successful
     */
    public boolean reduceStock(Integer cantidad) {
        if (hasSufficientStock(cantidad)) {
            this.stock -= cantidad;
            return true;
        }
        return false;
    }

    /**
     * Increase stock
     * @param cantidad Quantity to add
     */
    public void increaseStock(Integer cantidad) {
        this.stock += cantidad;
    }

    /**
     * Calculate profit margin
     * @return Profit margin percentage
     */
    public BigDecimal calculateProfitMargin() {
        if (valorCosto == null || valorVenta == null || valorCosto.compareTo(BigDecimal.ZERO) == 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal profit = valorVenta.subtract(valorCosto);
        return profit.divide(valorCosto, 4, BigDecimal.ROUND_HALF_UP)
                     .multiply(new BigDecimal("100"));
    }

    @Override
    public String toString() {
        return "Producto{" +
                "idProducto=" + idProducto +
                ", nombre='" + nombre + '\'' +
                ", sku=" + sku +
                ", clase=" + (clase != null ? clase.nombre : "null") +
                ", stock=" + stock +
                ", valorVenta=" + valorVenta +
                '}';
    }
}

// Made with Bob
