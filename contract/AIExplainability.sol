// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IModelAudit {
    function recordAudit(address user, uint256 modelId, string memory action) external;
}

interface IModelAccessControl {
    function hasAccess(address user, uint256 modelId) external view returns (bool);
}

contract AIExplainability {
    // Dirección del contrato de auditoría de modelos
    IModelAudit public modelAudit;
    IModelAccessControl public modelAccessControl;

    // Estructura para almacenar la explicación del modelo
    struct AIExplainabilityInfo {
        uint256 modelId;
        string explanation;
        address modelOwner;
        bool isExplanationAvailable;
    }

    // Mapeo de los modelos a sus explicaciones
    mapping(uint256 => AIExplainabilityInfo) public explainabilityInfo;

    // Evento emitido cuando se añade una explicación a un modelo
    event ExplanationAdded(uint256 modelId, string explanation, address modelOwner);

    // Evento emitido cuando se recupera la explicación de un modelo
    event ExplanationRetrieved(uint256 modelId, address user);

    // Modificador para verificar que el modelo esté registrado
    modifier modelRegistered(uint256 modelId) {
        require(explainabilityInfo[modelId].modelOwner != address(0), "Model not registered");
        _;
    }

    // Constructor del contrato
    constructor(address _modelAudit, address _modelAccessControl) {
        modelAudit = IModelAudit(_modelAudit);
        modelAccessControl = IModelAccessControl(_modelAccessControl);
    }

    // Función para agregar una explicación a un modelo de IA
    function addExplanation(uint256 modelId, string memory explanation) external modelRegistered(modelId) {
        // Solo el propietario del modelo puede agregar la explicación
        require(msg.sender == explainabilityInfo[modelId].modelOwner, "Only owner can add explanation");

        // Actualizamos la información de la explicabilidad
        explainabilityInfo[modelId].explanation = explanation;
        explainabilityInfo[modelId].isExplanationAvailable = true;

        // Emitimos el evento de explicación añadida
        emit ExplanationAdded(modelId, explanation, msg.sender);

        // Registrar la auditoría de la acción
        modelAudit.recordAudit(msg.sender, modelId, "Explanation added");
    }

    // Función para recuperar la explicación de un modelo de IA
    function retrieveExplanation(uint256 modelId) external modelRegistered(modelId) {
        // Verificamos si el usuario tiene acceso al modelo
        require(modelAccessControl.hasAccess(msg.sender, modelId), "Access denied");

        // Verificamos si la explicación está disponible
        require(explainabilityInfo[modelId].isExplanationAvailable, "No explanation available");

        // Emitimos el evento de recuperación de explicación
        emit ExplanationRetrieved(modelId, msg.sender);

        // Registrar la auditoría de la acción
        modelAudit.recordAudit(msg.sender, modelId, "Explanation retrieved");
    }

    // Función para verificar si la explicación de un modelo está disponible
    function isExplanationAvailable(uint256 modelId) external view modelRegistered(modelId) returns (bool) {
        return explainabilityInfo[modelId].isExplanationAvailable;
    }

    // Función para obtener la explicación de un modelo (solo para los propietarios y usuarios con acceso)
    function getExplanation(uint256 modelId) external view modelRegistered(modelId) returns (string memory) {
        require(modelAccessControl.hasAccess(msg.sender, modelId), "Access denied");
        require(explainabilityInfo[modelId].isExplanationAvailable, "No explanation available");

        return explainabilityInfo[modelId].explanation;
    }
}
