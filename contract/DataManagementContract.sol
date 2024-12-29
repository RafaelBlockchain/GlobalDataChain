// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DataManagementContract
 * @dev Contrato para la gestión de datos en la cadena de bloques, que permite almacenar, actualizar y auditar datos de manera segura y transparente.
 */
contract DataManagementContract {
    address public admin;

    // Estructura para representar un registro de datos
    struct DataRecord {
        string dataHash;
        address owner;
        uint256 timestamp;
    }

    // Mapeo para almacenar registros de datos
    mapping(bytes32 => DataRecord) private dataRecords;

    // Eventos
    event DataAdded(bytes32 indexed recordId, string dataHash, address indexed owner, uint256 timestamp);
    event DataUpdated(bytes32 indexed recordId, string oldDataHash, string newDataHash, address indexed owner, uint256 timestamp);
    event DataAudited(bytes32 indexed recordId, string dataHash, address indexed auditor);

    // Modificador para restringir funciones al administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    /**
     * @dev Agrega un nuevo registro de datos.
     * @param recordId Identificador único del registro de datos.
     * @param dataHash Hash del dato que se está registrando.
     */
    function addData(bytes32 recordId, string calldata dataHash) external {
        require(dataRecords[recordId].timestamp == 0, "Record already exists");

        dataRecords[recordId] = DataRecord({
            dataHash: dataHash,
            owner: msg.sender,
            timestamp: block.timestamp
        });

        emit DataAdded(recordId, dataHash, msg.sender, block.timestamp);
    }

    /**
     * @dev Actualiza un registro de datos existente.
     * @param recordId Identificador único del registro de datos.
     * @param newDataHash Nuevo hash del dato que se está actualizando.
     */
    function updateData(bytes32 recordId, string calldata newDataHash) external {
        DataRecord storage record = dataRecords[recordId];
        require(record.timestamp != 0, "Record does not exist");
        require(record.owner == msg.sender, "Only the owner can update this record");

        string memory oldDataHash = record.dataHash;
        record.dataHash = newDataHash;
        record.timestamp = block.timestamp;

        emit DataUpdated(recordId, oldDataHash, newDataHash, msg.sender, block.timestamp);
    }

    /**
     * @dev Audita un registro de datos.
     * @param recordId Identificador único del registro de datos.
     */
    function auditData(bytes32 recordId) external view returns (string memory, address, uint256) {
        DataRecord memory record = dataRecords[recordId];
        require(record.timestamp != 0, "Record does not exist");

        emit DataAudited(recordId, record.dataHash, msg.sender);
        return (record.dataHash, record.owner, record.timestamp);
    }

    /**
     * @dev Cambia la dirección del administrador.
     * @param newAdmin Dirección del nuevo administrador.
     */
    function changeAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "New admin cannot be the zero address");
        admin = newAdmin;
    }
}
