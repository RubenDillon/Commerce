package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.util.List;

/**
 * Entity representing a Product Class/Type (Clase)
 * Maps to the Clases table in the database
 */
@Entity
@Table(name = "Clases")
@Schema(description = "Product class/type entity")
public class Clase extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdTipo")
    @Schema(description = "Product type ID", example = "1")
    public Long idTipo;

    @NotBlank(message = "Class name is required")
    @Size(max = 50, message = "Class name must not exceed 50 characters")
    @Column(name = "Nombre", length = 50, nullable = false, unique = true)
    @Schema(description = "Product class name", example = "Electrónicos", required = true)
    public String nombre;

    @OneToMany(mappedBy = "clase", fetch = FetchType.LAZY)
    @Schema(hidden = true)
    public List<Producto> productos;

    /**
     * Default constructor
     */
    public Clase() {
    }

    /**
     * Constructor with name
     * @param nombre Class name
     */
    public Clase(String nombre) {
        this.nombre = nombre;
    }

    /**
     * Find class by name
     * @param nombre Class name
     * @return Clase entity or null
     */
    public static Clase findByNombre(String nombre) {
        return find("nombre", nombre).firstResult();
    }

    /**
     * Check if class can be deleted (no related products)
     * @return true if can be deleted
     */
    public boolean canBeDeleted() {
        long productosCount = Producto.count("clase.idTipo", this.idTipo);
        return productosCount == 0;
    }

    /**
     * Get count of products in this class
     * @return Number of products
     */
    public long getProductCount() {
        return Producto.count("clase.idTipo", this.idTipo);
    }

    @Override
    public String toString() {
        return "Clase{" +
                "idTipo=" + idTipo +
                ", nombre='" + nombre + '\'' +
                '}';
    }
}

// Made with Bob
