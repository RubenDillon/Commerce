package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotNull;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Entity representing an Order (Orden)
 * Maps to the Ordenes table in the database
 */
@Entity
@Table(name = "Ordenes")
@Schema(description = "Order entity")
public class Orden extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdOrden")
    @Schema(description = "Order ID", example = "1")
    public Long idOrden;

    @NotNull(message = "Client is required")
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdCliente", nullable = false)
    @Schema(description = "Client reference", required = true)
    public Cliente cliente;

    @NotNull(message = "Date is required")
    @Column(name = "Fecha", nullable = false)
    @Schema(description = "Order date", example = "2024-01-15T10:30:00", required = true)
    public LocalDateTime fecha;

    @OneToMany(mappedBy = "orden", fetch = FetchType.LAZY, cascade = CascadeType.ALL, orphanRemoval = true)
    @Schema(description = "Order items")
    public List<Item> items = new ArrayList<>();

    /**
     * Default constructor
     */
    public Orden() {
        this.fecha = LocalDateTime.now();
    }

    /**
     * Constructor with client
     * @param cliente Client reference
     */
    public Orden(Cliente cliente) {
        this.cliente = cliente;
        this.fecha = LocalDateTime.now();
    }

    /**
     * Constructor with client and date
     * @param cliente Client reference
     * @param fecha Order date
     */
    public Orden(Cliente cliente, LocalDateTime fecha) {
        this.cliente = cliente;
        this.fecha = fecha;
    }

    /**
     * Find orders by client
     * @param idCliente Client ID
     * @return List of orders
     */
    public static List<Orden> findByCliente(Long idCliente) {
        return list("cliente.idCliente", idCliente);
    }

    /**
     * Find orders by date range
     * @param fechaInicio Start date
     * @param fechaFin End date
     * @return List of orders
     */
    public static List<Orden> findByDateRange(LocalDateTime fechaInicio, LocalDateTime fechaFin) {
        return list("fecha >= ?1 and fecha <= ?2", fechaInicio, fechaFin);
    }

    /**
     * Find recent orders
     * @param days Number of days
     * @return List of orders
     */
    public static List<Orden> findRecent(int days) {
        LocalDateTime fechaInicio = LocalDateTime.now().minusDays(days);
        return list("fecha >= ?1", fechaInicio);
    }

    /**
     * Add item to order
     * @param item Item to add
     */
    public void addItem(Item item) {
        items.add(item);
        item.orden = this;
    }

    /**
     * Remove item from order
     * @param item Item to remove
     */
    public void removeItem(Item item) {
        items.remove(item);
        item.orden = null;
    }

    /**
     * Calculate order total
     * @return Total amount
     */
    public BigDecimal calculateTotal() {
        return items.stream()
                .map(Item::calculateSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    /**
     * Get total items count
     * @return Number of items
     */
    public int getTotalItems() {
        return items.stream()
                .mapToInt(item -> item.cantidad)
                .sum();
    }

    /**
     * Check if order has items
     * @return true if has items
     */
    public boolean hasItems() {
        return items != null && !items.isEmpty();
    }

    /**
     * Validate order (has items and all items are valid)
     * @return true if valid
     */
    public boolean isValid() {
        if (!hasItems()) {
            return false;
        }
        return items.stream().allMatch(Item::isValid);
    }

    @Override
    public String toString() {
        return "Orden{" +
                "idOrden=" + idOrden +
                ", cliente=" + (cliente != null ? cliente.nombre : "null") +
                ", fecha=" + fecha +
                ", itemsCount=" + (items != null ? items.size() : 0) +
                ", total=" + calculateTotal() +
                '}';
    }
}

// Made with Bob
