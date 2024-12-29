// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IModelAudit {
    function recordAudit(address user, uint256 modelId, string memory action) external;
}

interface IModelAccessControl {
    function hasAccess(address user, uint256 modelId) external view returns (bool);
}

contract AIModelSecurity {
    // Dirección de la entidad encargada de la auditoría de modelos
    IModelAudit public modelAudit;
    IModelAccessControl public modelAccessControl;

    // Estructura para almacenar los modelos de IA
    struct AIModel {
        uint256 modelId;
        address owner;
        string modelName;
        string modelHash; // Hash del modelo para verificar integridad
        bool isRegistered;
    }

    // Mapeo de modelos registrados
    mapping(uint256 => AIModel) public aiModels;

    // Evento cuando un modelo es registrado
    event ModelRegistered(uint256 modelId, string modelName, address owner);

    // Evento cuando un modelo es utilizado
    event ModelUsed(uint256 modelId, address user);

    // Modificador para restringir el acceso al propietario del modelo
    modifier onlyOwner(uint256 modelId) {
        require(aiModels[modelId].owner == msg.sender, "Not the owner of this model");
        _;
    }

    // Modificador para verificar que el modelo está registrado
    modifier modelRegistered(uint256 modelId) {
        require(aiModels[modelId].isRegistered, "Model not registered");
        _;
    }

    // Constructor del contrato
    constructor(address _modelAudit, address _modelAccessControl) {
        modelAudit = IModelAudit(_modelAudit);
        modelAccessControl = IModelAccessControl(_modelAccessControl);
    }

    // Función para registrar un modelo de IA
    function registerModel(uint256 modelId, string memory modelName, string memory modelHash) external {
        require(!aiModels[modelId].isRegistered, "Model already registered");
        
        aiModels[modelId] = AIModel({
            modelId: modelId,
            owner: msg.sender,
            modelName: modelName,
            modelHash: modelHash,
            isRegistered: true
        });

        emit ModelRegistered(modelId, modelName, msg.sender);
    }

    // Función para permitir el uso de un modelo de IA
    function useModel(uint256 modelId) external modelRegistered(modelId) {
        require(modelAccessControl.hasAccess(msg.sender, modelId), "Access denied");

        // Registrar la auditoría de uso del modelo
        modelAudit.recordAudit(msg.sender, modelId, "Used");

        emit ModelUsed(modelId, msg.sender);
    }

    // Función para actualizar la información de un modelo (solo el propietario puede hacerlo)
    function updateModel(uint256 modelId, string memory newModelName, string memory newModelHash) external onlyOwner(modelId) {
        aiModels[modelId].modelName = newModelName;
        aiModels[modelId].modelHash = newModelHash;

        // Registrar la auditoría de actualización del modelo
        modelAudit.recordAudit(msg.sender, modelId, "Updated");
    }

    // Función para verificar la integridad de un modelo (hash)
    function verifyModelIntegrity(uint256 modelId, string memory currentModelHash) external view modelRegistered(modelId) returns (bool) {
        return keccak256(abi.encodePacked(aiModels[modelId].modelHash)) == keccak256(abi.encodePacked(currentModelHash));
    }

    // Función para desregistrar un modelo (solo el propietario puede hacerlo)
    function deregisterModel(uint256 modelId) external onlyOwner(modelId) {
        aiModels[modelId].isRegistered = false;

        // Registrar la auditoría de desregistro del modelo
        modelAudit.recordAudit(msg.sender, modelId, "Deregistered");
    }

    // Función para verificar los detalles del modelo
    function getModelDetails(uint256 modelId) external view returns (AIModel memory) {
        return aiModels[modelId];
    }
}
