// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DataAuditContract
 * @dev Contrato para auditar la integridad y el historial de datos registrados en la blockchain.
 */
contract DataAuditContract {
    address public admin;

    // Estructura para representar un evento de auditoría
    struct AuditRecord {
        address auditor;
        uint256 timestamp;
        string details;
    }

    // Mapeo de ID de datos a su historial de auditoría
    mapping(bytes32 => AuditRecord[]) public auditLogs;

    // Eventos
    event DataAudited(bytes32 indexed recordId, address indexed auditor, uint256 timestamp, string details);
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    // Modificador para restringir funciones al administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    /**
     * @dev Registra un evento de auditoría para un registro de datos.
     * @param recordId Identificador único del registro de datos.
     * @param details Detalles de la auditoría realizada.
     */
    function auditData(bytes32 recordId, string calldata details) external onlyAdmin {
        AuditRecord memory newAudit = AuditRecord({
            auditor: msg.sender,
            timestamp: block.timestamp,
            details: details
        });

        auditLogs[recordId].push(newAudit);

        emit DataAudited(recordId, msg.sender, block.timestamp, details);
    }

    /**
     * @dev Obtiene el historial de auditoría de un registro de datos.
     * @param recordId Identificador único del registro de datos.
     * @return Lista de registros de auditoría asociados al ID de datos.
     */
    function getAuditHistory(bytes32 recordId) external view returns (AuditRecord[] memory) {
        return auditLogs[recordId];
    }

    /**
     * @dev Cambia la dirección del administrador.
     * @param newAdmin Dirección del nuevo administrador.
     */
    function changeAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "New admin cannot be the zero address");
        address oldAdmin = admin;
        admin = newAdmin;

        emit AdminChanged(oldAdmin, newAdmin);
    }
}
