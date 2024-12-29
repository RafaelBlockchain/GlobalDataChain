// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

// Contrato PrivacyManagementContract para gestionar la privacidad de los usuarios
contract PrivacyManagementContract is Ownable {
    using SafeMath for uint256;

    // Estructura para representar las preferencias de privacidad de un usuario
    struct PrivacySettings {
        bool isDataCollectionEnabled; // Si el usuario permite la recolección de datos
        bool isDataSharingEnabled; // Si el usuario permite compartir datos con terceros
        uint256 consentTimestamp; // Fecha y hora del consentimiento del usuario
    }

    // Mapeo de direcciones de usuarios a sus configuraciones de privacidad
    mapping(address => PrivacySettings) public userPrivacySettings;

    // Eventos
    event PrivacySettingsUpdated(address indexed user, bool dataCollectionEnabled, bool dataSharingEnabled, uint256 consentTimestamp);
    event DataCollectionToggled(address indexed user, bool enabled);
    event DataSharingToggled(address indexed user, bool enabled);

    // Constructor
    constructor() {}

    // Función para permitir que un usuario actualice sus preferencias de privacidad
    function updatePrivacySettings(bool _dataCollectionEnabled, bool _dataSharingEnabled) external {
        PrivacySettings storage settings = userPrivacySettings[msg.sender];
        
        // Actualizar las preferencias de privacidad
        settings.isDataCollectionEnabled = _dataCollectionEnabled;
        settings.isDataSharingEnabled = _dataSharingEnabled;
        settings.consentTimestamp = block.timestamp;

        emit PrivacySettingsUpdated(msg.sender, _dataCollectionEnabled, _dataSharingEnabled, block.timestamp);
    }

    // Función para habilitar o deshabilitar la recolección de datos para el usuario
    function toggleDataCollection(bool _enabled) external {
        PrivacySettings storage settings = userPrivacySettings[msg.sender];
        settings.isDataCollectionEnabled = _enabled;

        emit DataCollectionToggled(msg.sender, _enabled);
    }

    // Función para habilitar o deshabilitar el intercambio de datos para el usuario
    function toggleDataSharing(bool _enabled) external {
        PrivacySettings storage settings = userPrivacySettings[msg.sender];
        settings.isDataSharingEnabled = _enabled;

        emit DataSharingToggled(msg.sender, _enabled);
    }

    // Función para obtener las configuraciones de privacidad de un usuario
    function getPrivacySettings(address user) external view returns (PrivacySettings memory) {
        return userPrivacySettings[user];
    }

    // Función para verificar si un usuario ha dado su consentimiento para compartir datos
    function hasConsentedToShareData(address user) external view returns (bool) {
        return userPrivacySettings[user].isDataSharingEnabled;
    }

    // Función para verificar si la recolección de datos está habilitada para un usuario
    function isDataCollectionEnabled(address user) external view returns (bool) {
        return userPrivacySettings[user].isDataCollectionEnabled;
    }

    // Función para obtener el tiempo en que el usuario dio su consentimiento
    function getConsentTimestamp(address user) external view returns (uint256) {
        return userPrivacySettings[user].consentTimestamp;
    }

    // Función para retirar fondos del contrato (sólo el dueño)
    function withdrawFunds() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
}
