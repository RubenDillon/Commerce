package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.util.List;

/**
 * Entity representing a Country (Pais)
 * Maps to the Pais table in the database
 */
@Entity
@Table(name = "Pais")
@Schema(description = "Country entity")
public class Pais extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdPais")
    @Schema(description = "Country ID", example = "1")
    public Long idPais;

    @NotBlank(message = "Country name is required")
    @Size(max = 50, message = "Country name must not exceed 50 characters")
    @Column(name = "Nombre", length = 50, nullable = false)
    @Schema(description = "Country name", example = "Argentina", required = true)
    public String nombre;

    @OneToMany(mappedBy = "pais", fetch = FetchType.LAZY)
    @Schema(hidden = true)
    public List<Ciudad> ciudades;

    @OneToMany(mappedBy = "pais", fetch = FetchType.LAZY)
    @Schema(hidden = true)
    public List<Cliente> clientes;

    /**
     * Default constructor
     */
    public Pais() {
    }

    /**
     * Constructor with name
     * @param nombre Country name
     */
    public Pais(String nombre) {
        this.nombre = nombre;
    }

    /**
     * Find country by name
     * @param nombre Country name
     * @return Pais entity or null
     */
    public static Pais findByNombre(String nombre) {
        return find("nombre", nombre).firstResult();
    }

    /**
     * Check if country can be deleted (no related cities or clients)
     * @return true if can be deleted
     */
    public boolean canBeDeleted() {
        long ciudadesCount = Ciudad.count("pais.idPais", this.idPais);
        long clientesCount = Cliente.count("pais.idPais", this.idPais);
        return ciudadesCount == 0 && clientesCount == 0;
    }

    @Override
    public String toString() {
        return "Pais{" +
                "idPais=" + idPais +
                ", nombre='" + nombre + '\'' +
                '}';
    }
}

// Made with Bob
