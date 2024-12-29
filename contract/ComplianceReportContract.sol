// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract ComplianceReportContract is Ownable {
    // Estructura para los informes de cumplimiento
    struct ComplianceReport {
        uint256 id;
        address submitter;
        uint256 timestamp;
        string details; // Detalles del informe (puede ser una descripción o enlace a documento)
        bool isVerified;
        string verifierComments; // Comentarios del verificador, si es necesario
    }

    // Mapeo de informes por ID
    mapping(uint256 => ComplianceReport) public reports;

    // Contador para los ID de los informes
    uint256 public reportCount;

    // Eventos
    event ReportCreated(uint256 indexed reportId, address indexed submitter, uint256 timestamp);
    event ReportVerified(uint256 indexed reportId, address indexed verifier, string comments);
    event ReportUpdated(uint256 indexed reportId, string newDetails);
    event ReportStatusChanged(uint256 indexed reportId, bool isVerified);

    // Constructor
    constructor() {
        reportCount = 0; // Inicializar contador de informes
    }

    // Función para crear un informe de cumplimiento
    function createReport(string calldata _details) external {
        reportCount++; // Incrementar el contador de informes
        uint256 reportId = reportCount;

        // Crear un nuevo informe
        reports[reportId] = ComplianceReport({
            id: reportId,
            submitter: msg.sender,
            timestamp: block.timestamp,
            details: _details,
            isVerified: false,
            verifierComments: ""
        });

        emit ReportCreated(reportId, msg.sender, block.timestamp);
    }

    // Función para que un verificador marque un informe como verificado
    function verifyReport(uint256 _reportId, string calldata _comments) external onlyOwner {
        require(_reportId > 0 && _reportId <= reportCount, "Invalid report ID");
        ComplianceReport storage report = reports[_reportId];

        // Verificar que el informe no haya sido ya verificado
        require(!report.isVerified, "Report already verified");

        // Marcar el informe como verificado
        report.isVerified = true;
        report.verifierComments = _comments;

        emit ReportVerified(_reportId, msg.sender, _comments);
    }

    // Función para que un submitter actualice los detalles de su informe (si aún no está verificado)
    function updateReport(uint256 _reportId, string calldata _newDetails) external {
        require(_reportId > 0 && _reportId <= reportCount, "Invalid report ID");
        ComplianceReport storage report = reports[_reportId];

        // Solo el submitter puede actualizar los detalles si el informe no está verificado
        require(report.submitter == msg.sender, "You are not the submitter");
        require(!report.isVerified, "Cannot update a verified report");

        // Actualizar los detalles del informe
        report.details = _newDetails;

        emit ReportUpdated(_reportId, _newDetails);
    }

    // Función para cambiar el estado de verificación del informe
    function setReportVerificationStatus(uint256 _reportId, bool _status) external onlyOwner {
        require(_reportId > 0 && _reportId <= reportCount, "Invalid report ID");
        ComplianceReport storage report = reports[_reportId];

        // Cambiar el estado de verificación
        report.isVerified = _status;

        emit ReportStatusChanged(_reportId, _status);
    }

    // Función para obtener detalles de un informe
    function getReport(uint256 _reportId) external view returns (ComplianceReport memory) {
        require(_reportId > 0 && _reportId <= reportCount, "Invalid report ID");
        return reports[_reportId];
    }

    // Función para obtener el número total de informes creados
    function getTotalReports() external view returns (uint256) {
        return reportCount;
    }
}
