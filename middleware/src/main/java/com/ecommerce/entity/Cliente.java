package com.ecommerce.entity;

import io.quarkus.hibernate.orm.panache.PanacheEntityBase;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import org.eclipse.microprofile.openapi.annotations.media.Schema;

import java.util.List;

/**
 * Entity representing a Client (Cliente)
 * Maps to the Clientes table in the database
 */
@Entity
@Table(name = "Clientes")
@Schema(description = "Client entity")
public class Cliente extends PanacheEntityBase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "IdCliente")
    @Schema(description = "Client ID", example = "1")
    public Long idCliente;

    @NotBlank(message = "Name is required")
    @Size(max = 50, message = "Name must not exceed 50 characters")
    @Column(name = "Nombre", length = 50, nullable = false)
    @Schema(description = "Client name", example = "Juan Pérez", required = true)
    public String nombre;

    @NotBlank(message = "Address is required")
    @Size(max = 50, message = "Address must not exceed 50 characters")
    @Column(name = "Direccion", length = 50, nullable = false)
    @Schema(description = "Client address", example = "Av. Corrientes 1234", required = true)
    public String direccion;

    @NotNull(message = "City is required")
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdCiudad", nullable = false)
    @Schema(description = "City reference", required = true)
    public Ciudad ciudad;

    @NotNull(message = "Country is required")
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "IdPais", nullable = false)
    @Schema(description = "Country reference", required = true)
    public Pais pais;

    @NotBlank(message = "Phone is required")
    @Size(max = 20, message = "Phone must not exceed 20 characters")
    @Column(name = "Telefono", length = 20, nullable = false)
    @Schema(description = "Client phone", example = "+54 11 1234-5678", required = true)
    public String telefono;

    @NotBlank(message = "Email is required")
    @Email(message = "Email must be valid")
    @Size(max = 50, message = "Email must not exceed 50 characters")
    @Column(name = "CorreoElectronico", length = 50, nullable = false, unique = true)
    @Schema(description = "Client email", example = "juan.perez@email.com", required = true)
    public String correoElectronico;

    @OneToMany(mappedBy = "cliente", fetch = FetchType.LAZY)
    @Schema(hidden = true)
    public List<Orden> ordenes;

    /**
     * Default constructor
     */
    public Cliente() {
    }

    /**
     * Constructor with parameters
     */
    public Cliente(String nombre, String direccion, Ciudad ciudad, Pais pais, 
                   String telefono, String correoElectronico) {
        this.nombre = nombre;
        this.direccion = direccion;
        this.ciudad = ciudad;
        this.pais = pais;
        this.telefono = telefono;
        this.correoElectronico = correoElectronico;
    }

    /**
     * Find client by email
     * @param email Client email
     * @return Cliente entity or null
     */
    public static Cliente findByEmail(String email) {
        return find("correoElectronico", email).firstResult();
    }

    /**
     * Find clients by country
     * @param idPais Country ID
     * @return List of clients
     */
    public static List<Cliente> findByPais(Long idPais) {
        return list("pais.idPais", idPais);
    }

    /**
     * Find clients by city
     * @param idCiudad City ID
     * @return List of clients
     */
    public static List<Cliente> findByCiudad(Long idCiudad) {
        return list("ciudad.idCiudad", idCiudad);
    }

    /**
     * Validate that city belongs to the client's country
     * @return true if valid
     */
    public boolean validateCiudadPais() {
        if (ciudad == null || pais == null) {
            return false;
        }
        return ciudad.belongsToPais(pais.idPais);
    }

    /**
     * Check if client has orders
     * @return true if has orders
     */
    public boolean hasOrders() {
        long ordenesCount = Orden.count("cliente.idCliente", this.idCliente);
        return ordenesCount > 0;
    }

    @Override
    public String toString() {
        return "Cliente{" +
                "idCliente=" + idCliente +
                ", nombre='" + nombre + '\'' +
                ", correoElectronico='" + correoElectronico + '\'' +
                ", ciudad=" + (ciudad != null ? ciudad.ciudad : "null") +
                ", pais=" + (pais != null ? pais.nombre : "null") +
                '}';
    }
}

// Made with Bob
