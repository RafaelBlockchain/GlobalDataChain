// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract DataComplianceContract is Ownable {
    // Estructura para almacenar el consentimiento de los usuarios
    struct UserConsent {
        address user;
        uint256 timestamp;
        string policyVersion; // Versión de la política aceptada
        bool consentGiven; // Indica si el usuario ha dado su consentimiento
    }

    // Mapeo para almacenar el consentimiento de cada usuario por dirección
    mapping(address => UserConsent) public userConsents;

    // Evento para registrar el consentimiento de un usuario
    event UserConsentGiven(address indexed user, uint256 timestamp, string policyVersion);
    event UserConsentRevoked(address indexed user, uint256 timestamp);

    // Mapeo de auditoría para almacenar las acciones de cumplimiento
    mapping(uint256 => string) public complianceActions;
    uint256 public complianceActionCount;

    // Eventos de auditoría
    event ComplianceActionLogged(uint256 actionId, address indexed user, string actionDescription, uint256 timestamp);

    // Función para que un usuario dé su consentimiento a una política de privacidad
    function giveConsent(string calldata _policyVersion) external {
        UserConsent storage consent = userConsents[msg.sender];
        
        // Verificar si el usuario ya ha dado su consentimiento
        require(!consent.consentGiven, "Consent already given");

        // Registrar el consentimiento
        consent.user = msg.sender;
        consent.timestamp = block.timestamp;
        consent.policyVersion = _policyVersion;
        consent.consentGiven = true;

        emit UserConsentGiven(msg.sender, block.timestamp, _policyVersion);
    }

    // Función para que un usuario retire su consentimiento
    function revokeConsent() external {
        UserConsent storage consent = userConsents[msg.sender];
        
        // Verificar si el usuario ha dado su consentimiento previamente
        require(consent.consentGiven, "Consent not given yet");

        // Revocar el consentimiento
        consent.consentGiven = false;

        emit UserConsentRevoked(msg.sender, block.timestamp);
    }

    // Función para verificar si un usuario ha dado su consentimiento
    function isConsentGiven(address _user) external view returns (bool) {
        return userConsents[_user].consentGiven;
    }

    // Función para registrar una acción de cumplimiento (por ejemplo, revisión de datos, auditoría)
    function logComplianceAction(address _user, string calldata _actionDescription) external onlyOwner {
        complianceActionCount++;
        uint256 actionId = complianceActionCount;
        
        // Registrar la acción de cumplimiento
        complianceActions[actionId] = _actionDescription;

        emit ComplianceActionLogged(actionId, _user, _actionDescription, block.timestamp);
    }

    // Función para obtener el número total de acciones de cumplimiento registradas
    function getTotalComplianceActions() external view returns (uint256) {
        return complianceActionCount;
    }

    // Función para obtener el detalle de una acción de cumplimiento
    function getComplianceAction(uint256 _actionId) external view returns (string memory) {
        require(_actionId > 0 && _actionId <= complianceActionCount, "Invalid action ID");
        return complianceActions[_actionId];
    }
}
