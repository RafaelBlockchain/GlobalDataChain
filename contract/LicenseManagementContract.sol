// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/math/SafeMath.sol";

// Contrato LicenseManagementContract
contract LicenseManagementContract is Ownable {
    using SafeMath for uint256;

    // Estructura para una licencia
    struct License {
        uint256 licenseId;
        address holder;
        uint256 price;
        uint256 expirationDate;
        bool active;
    }

    // Mapeo de las licencias (por ID de licencia)
    mapping(uint256 => License) public licenses;

    // Contador de licencias
    uint256 private licenseCounter;

    // Eventos
    event LicenseIssued(uint256 licenseId, address indexed holder, uint256 price, uint256 expirationDate);
    event LicenseRenewed(uint256 licenseId, uint256 newExpirationDate);
    event LicenseRevoked(uint256 licenseId);
    event LicenseTransferred(uint256 licenseId, address indexed newHolder);

    // Constructor
    constructor() {
        licenseCounter = 0; // Inicializa el contador de licencias
    }

    // Función para emitir una nueva licencia
    function issueLicense(address holder, uint256 price, uint256 durationInDays) external onlyOwner returns (uint256) {
        uint256 expirationDate = block.timestamp + durationInDays * 1 days;
        licenseCounter = licenseCounter.add(1);
        uint256 licenseId = licenseCounter;

        licenses[licenseId] = License({
            licenseId: licenseId,
            holder: holder,
            price: price,
            expirationDate: expirationDate,
            active: true
        });

        emit LicenseIssued(licenseId, holder, price, expirationDate);

        return licenseId;
    }

    // Función para renovar una licencia
    function renewLicense(uint256 licenseId, uint256 additionalDurationInDays) external onlyOwner {
        License storage license = licenses[licenseId];
        require(license.active, "License is not active");
        require(license.holder != address(0), "License holder not found");

        uint256 newExpirationDate = license.expirationDate.add(additionalDurationInDays * 1 days);
        license.expirationDate = newExpirationDate;

        emit LicenseRenewed(licenseId, newExpirationDate);
    }

    // Función para revocar una licencia
    function revokeLicense(uint256 licenseId) external onlyOwner {
        License storage license = licenses[licenseId];
        require(license.active, "License is not active");

        license.active = false;

        emit LicenseRevoked(licenseId);
    }

    // Función para transferir una licencia a otro usuario
    function transferLicense(uint256 licenseId, address newHolder) external {
        License storage license = licenses[licenseId];
        require(license.active, "License is not active");
        require(msg.sender == license.holder, "Only the license holder can transfer it");

        license.holder = newHolder;

        emit LicenseTransferred(licenseId, newHolder);
    }

    // Función para verificar si una licencia es válida
    function isLicenseValid(uint256 licenseId) external view returns (bool) {
        License memory license = licenses[licenseId];
        return license.active && block.timestamp < license.expirationDate;
    }

    // Función para obtener la información de una licencia
    function getLicenseInfo(uint256 licenseId) external view returns (License memory) {
        return licenses[licenseId];
    }
}
