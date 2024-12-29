// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IModelAudit {
    function recordAudit(address user, uint256 modelId, string memory action) external;
}

interface IModelAccessControl {
    function hasAccess(address user, uint256 modelId) external view returns (bool);
}

contract AIModelValidation {
    // Dirección del contrato de auditoría de modelos
    IModelAudit public modelAudit;
    IModelAccessControl public modelAccessControl;

    // Estructura de los modelos de IA
    struct AIModel {
        uint256 modelId;
        address owner;
        string modelName;
        string modelHash; // Hash del modelo para verificar la integridad
        bool isRegistered;
        bool isValidated; // Validación del modelo
    }

    // Estructura de los validadores
    struct Validator {
        address validatorAddress;
        uint256 modelId;
        bool isApproved; // Validación aprobada o rechazada
    }

    // Mapeo de los modelos registrados
    mapping(uint256 => AIModel) public aiModels;
    // Mapeo de validadores por modelo
    mapping(uint256 => Validator[]) public modelValidators;

    // Evento cuando un modelo es validado
    event ModelValidated(uint256 modelId, address validator);

    // Evento cuando un modelo es registrado
    event ModelRegistered(uint256 modelId, string modelName, address owner);

    // Modificador para verificar si el modelo está registrado
    modifier modelRegistered(uint256 modelId) {
        require(aiModels[modelId].isRegistered, "Model not registered");
        _;
    }

    // Modificador para verificar si el modelo está validado
    modifier modelValidated(uint256 modelId) {
        require(aiModels[modelId].isValidated, "Model not validated");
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
            isRegistered: true,
            isValidated: false
        });

        emit ModelRegistered(modelId, modelName, msg.sender);
    }

    // Función para registrar un validador para un modelo
    function registerValidator(uint256 modelId, address validatorAddress) external modelRegistered(modelId) {
        require(msg.sender == aiModels[modelId].owner, "Only owner can register validators");

        modelValidators[modelId].push(Validator({
            validatorAddress: validatorAddress,
            modelId: modelId,
            isApproved: false
        }));
    }

    // Función para validar un modelo de IA
    function validateModel(uint256 modelId) external modelRegistered(modelId) {
        require(isValidator(msg.sender, modelId), "Not a registered validator");

        // Si el modelo pasa la validación, se marca como validado
        for (uint256 i = 0; i < modelValidators[modelId].length; i++) {
            if (modelValidators[modelId][i].validatorAddress == msg.sender) {
                modelValidators[modelId][i].isApproved = true;
                break;
            }
        }

        bool allValidatorsApproved = true;
        for (uint256 i = 0; i < modelValidators[modelId].length; i++) {
            if (!modelValidators[modelId][i].isApproved) {
                allValidatorsApproved = false;
                break;
            }
        }

        if (allValidatorsApproved) {
            aiModels[modelId].isValidated = true;
            // Registrar la auditoría de validación exitosa
            modelAudit.recordAudit(msg.sender, modelId, "Validated");

            emit ModelValidated(modelId, msg.sender);
        }
    }

    // Función para verificar si un usuario es un validador del modelo
    function isValidator(address user, uint256 modelId) public view returns (bool) {
        for (uint256 i = 0; i < modelValidators[modelId].length; i++) {
            if (modelValidators[modelId][i].validatorAddress == user) {
                return true;
            }
        }
        return false;
    }

    // Función para permitir el uso del modelo solo si está validado
    function useModel(uint256 modelId) external modelRegistered(modelId) modelValidated(modelId) {
        require(modelAccessControl.hasAccess(msg.sender, modelId), "Access denied");

        // Registrar la auditoría de uso del modelo
        modelAudit.recordAudit(msg.sender, modelId, "Used");

        // Emitir evento
        emit ModelUsed(modelId, msg.sender);
    }

    // Evento cuando el modelo es usado
    event ModelUsed(uint256 modelId, address user);

    // Función para obtener los detalles de un modelo
    function getModelDetails(uint256 modelId) external view returns (AIModel memory) {
        return aiModels[modelId];
    }
}
