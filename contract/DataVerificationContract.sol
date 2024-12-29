// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DataVerificationContract
 * @dev Contrato para la verificación y validación de datos almacenados en la blockchain.
 */
contract DataVerificationContract {
    address public admin;

    // Estructura para almacenar resultados de verificación
    struct VerificationResult {
        bool isVerified;
        address verifier;
        uint256 timestamp;
        string comments;
    }

    // Mapeo para almacenar resultados de verificación asociados a un ID de dato
    mapping(bytes32 => VerificationResult) public verifications;

    // Eventos
    event DataVerified(bytes32 indexed recordId, bool isVerified, address indexed verifier, uint256 timestamp, string comments);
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
     * @dev Verifica un registro de datos.
     * @param recordId Identificador único del registro de datos.
     * @param isVerified Resultado de la verificación (verdadero o falso).
     * @param comments Comentarios adicionales sobre la verificación.
     */
    function verifyData(bytes32 recordId, bool isVerified, string calldata comments) external onlyAdmin {
        require(verifications[recordId].timestamp == 0, "Data has already been verified");

        verifications[recordId] = VerificationResult({
            isVerified: isVerified,
            verifier: msg.sender,
            timestamp: block.timestamp,
            comments: comments
        });

        emit DataVerified(recordId, isVerified, msg.sender, block.timestamp, comments);
    }

    /**
     * @dev Obtiene el resultado de la verificación de un registro de datos.
     * @param recordId Identificador único del registro de datos.
     * @return Resultado de la verificación, incluyendo si está verificado, el verificador, el timestamp y los comentarios.
     */
    function getVerificationResult(bytes32 recordId) external view returns (bool, address, uint256, string memory) {
        VerificationResult memory result = verifications[recordId];
        require(result.timestamp != 0, "Data has not been verified");

        return (result.isVerified, result.verifier, result.timestamp, result.comments);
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
