package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.util.List;

/**
 * Entity representing a City (Ciudad)
 * Maps to the Ciudades table in the database
 */
@Entity
@Table(name = "Ciudades")
@Schema(description = "City entity")
public class Ciudad extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdCiudad")
    @Schema(description = "City ID", example = "1")
    public Long idCiudad;

    @NotNull(message = "Country ID is required")
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdPais", nullable = false)
    @Schema(description = "Country reference", required = true)
    public Pais pais;

    @NotBlank(message = "City name is required")
    @Size(max = 50, message = "City name must not exceed 50 characters")
    @Column(name = "Ciudad", length = 50, nullable = false)
    @Schema(description = "City name", example = "Buenos Aires", required = true)
    public String ciudad;

    @OneToMany(mappedBy = "ciudad", fetch = FetchType.LAZY)
    @Schema(hidden = true)
    public List<Cliente> clientes;

    /**
     * Default constructor
     */
    public Ciudad() {
    }

    /**
     * Constructor with parameters
     * @param pais Country reference
     * @param ciudad City name
     */
    public Ciudad(Pais pais, String ciudad) {
        this.pais = pais;
        this.ciudad = ciudad;
    }

    /**
     * Find cities by country
     * @param idPais Country ID
     * @return List of cities
     */
    public static List<Ciudad> findByPais(Long idPais) {
        return list("pais.idPais", idPais);
    }

    /**
     * Find city by name and country
     * @param ciudad City name
     * @param idPais Country ID
     * @return Ciudad entity or null
     */
    public static Ciudad findByCiudadAndPais(String ciudad, Long idPais) {
        return find("ciudad = ?1 and pais.idPais = ?2", ciudad, idPais).firstResult();
    }

    /**
     * Check if city can be deleted (no related clients)
     * @return true if can be deleted
     */
    public boolean canBeDeleted() {
        long clientesCount = Cliente.count("ciudad.idCiudad", this.idCiudad);
        return clientesCount == 0;
    }

    /**
     * Validate that city belongs to the specified country
     * @param idPais Country ID to validate
     * @return true if city belongs to country
     */
    public boolean belongsToPais(Long idPais) {
        return this.pais != null && this.pais.idPais.equals(idPais);
    }

    @Override
    public String toString() {
        return "Ciudad{" +
                "idCiudad=" + idCiudad +
                ", pais=" + (pais != null ? pais.nombre : "null") +
                ", ciudad='" + ciudad + '\'' +
                '}';
    }
}

// Made with Bob
