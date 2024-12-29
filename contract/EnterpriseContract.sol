// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

// Contrato EnterpriseContract para licencias personalizadas
contract EnterpriseContract is Ownable {
    using SafeMath for uint256;

    // Estructura para una licencia empresarial
    struct EnterpriseLicense {
        uint256 licenseId;
        address companyAddress;
        uint256 price; // Precio de la licencia
        uint256 validityPeriod; // Periodo de validez de la licencia (en días)
        uint256 maxUsers; // Máximo número de usuarios autorizados
        uint256 expirationDate; // Fecha de expiración de la licencia
        bool active; // Estado de la licencia
    }

    // Mapeo de licencias empresariales por ID de licencia
    mapping(uint256 => EnterpriseLicense) public enterpriseLicenses;

    // Contador de licencias
    uint256 private licenseCounter;

    // Eventos
    event LicenseCreated(uint256 licenseId, address indexed companyAddress, uint256 price, uint256 validityPeriod, uint256 maxUsers);
    event LicenseRenewed(uint256 licenseId, uint256 newExpirationDate);
    event LicenseCancelled(uint256 licenseId);
    event LicenseUpgraded(uint256 licenseId, uint256 newMaxUsers, uint256 newValidityPeriod);

    // Constructor
    constructor() {
        licenseCounter = 0; // Inicializa el contador de licencias
    }

    // Función para crear una nueva licencia empresarial
    function createLicense(uint256 price, uint256 validityPeriodInDays, uint256 maxUsers) external payable returns (uint256) {
        require(msg.value == price, "Insufficient payment for the license");

        licenseCounter = licenseCounter.add(1);
        uint256 licenseId = licenseCounter;

        uint256 expirationDate = block.timestamp.add(validityPeriodInDays * 1 days);

        enterpriseLicenses[licenseId] = EnterpriseLicense({
            licenseId: licenseId,
            companyAddress: msg.sender,
            price: price,
            validityPeriod: validityPeriodInDays,
            maxUsers: maxUsers,
            expirationDate: expirationDate,
            active: true
        });

        emit LicenseCreated(licenseId, msg.sender, price, validityPeriodInDays, maxUsers);

        return licenseId;
    }

    // Función para renovar una licencia empresarial
    function renewLicense(uint256 licenseId, uint256 additionalValidityInDays) external payable {
        EnterpriseLicense storage license = enterpriseLicenses[licenseId];
        require(license.active, "License is not active");
        require(license.companyAddress == msg.sender, "Only the company can renew the license");
        require(msg.value == license.price, "Insufficient payment for renewal");

        uint256 newExpirationDate = license.expirationDate.add(additionalValidityInDays * 1 days);
        license.expirationDate = newExpirationDate;

        emit LicenseRenewed(licenseId, newExpirationDate);
    }

    // Función para cancelar una licencia empresarial
    function cancelLicense(uint256 licenseId) external {
        EnterpriseLicense storage license = enterpriseLicenses[licenseId];
        require(license.active, "License is not active");
        require(license.companyAddress == msg.sender, "Only the company can cancel the license");

        license.active = false;

        emit LicenseCancelled(licenseId);
    }

    // Función para actualizar una licencia empresarial (por ejemplo, aumentar el número de usuarios)
    function upgradeLicense(uint256 licenseId, uint256 newMaxUsers, uint256 newValidityPeriodInDays) external payable {
        EnterpriseLicense storage license = enterpriseLicenses[licenseId];
        require(license.active, "License is not active");
        require(license.companyAddress == msg.sender, "Only the company can upgrade the license");
        require(msg.value == license.price, "Insufficient payment for upgrade");

        license.maxUsers = newMaxUsers;
        license.validityPeriod = newValidityPeriodInDays;
        license.expirationDate = block.timestamp.add(newValidityPeriodInDays * 1 days);

        emit LicenseUpgraded(licenseId, newMaxUsers, newValidityPeriodInDays);
    }

    // Función para verificar si una licencia empresarial sigue siendo válida
    function isLicenseValid(uint256 licenseId) external view returns (bool) {
        EnterpriseLicense memory license = enterpriseLicenses[licenseId];
        return license.active && block.timestamp < license.expirationDate;
    }

    // Función para obtener la información de una licencia empresarial
    function getLicenseInfo(uint256 licenseId) external view returns (EnterpriseLicense memory) {
        return enterpriseLicenses[licenseId];
    }

    // Función para retirar fondos del contrato (sólo el dueño)
    function withdrawFunds() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
}
