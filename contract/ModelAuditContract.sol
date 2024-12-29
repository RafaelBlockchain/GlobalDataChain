// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title ModelAuditContract
 * @dev Contrato para auditar y registrar la integridad y uso de modelos de datos en la blockchain.
 */
contract ModelAuditContract {
    address public admin;

    // Estructura para registrar auditorías de modelos
    struct ModelAudit {
        address auditor;
        uint256 timestamp;
        string modelName;
        string details;
        bool isCompliant;
    }

    // Mapeo para almacenar el historial de auditorías de cada modelo
    mapping(bytes32 => ModelAudit[]) public modelAuditLogs;

    // Eventos
    event ModelAudited(bytes32 indexed modelId, string modelName, bool isCompliant, address indexed auditor, uint256 timestamp, string details);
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
     * @dev Audita un modelo de datos.
     * @param modelId Identificador único del modelo.
     * @param modelName Nombre del modelo auditado.
     * @param details Detalles de la auditoría realizada.
     * @param isCompliant Indica si el modelo cumple con los estándares.
     */
    function auditModel(bytes32 modelId, string calldata modelName, string calldata details, bool isCompliant) external onlyAdmin {
        ModelAudit memory newAudit = ModelAudit({
            auditor: msg.sender,
            timestamp: block.timestamp,
            modelName: modelName,
            details: details,
            isCompliant: isCompliant
        });

        modelAuditLogs[modelId].push(newAudit);

        emit ModelAudited(modelId, modelName, isCompliant, msg.sender, block.timestamp, details);
    }

    /**
     * @dev Obtiene el historial de auditoría de un modelo de datos.
     * @param modelId Identificador único del modelo.
     * @return Lista de auditorías asociadas al modelo.
     */
    function getModelAuditHistory(bytes32 modelId) external view returns (ModelAudit[] memory) {
        return modelAuditLogs[modelId];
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
