// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AIModelVerificationContract is Ownable {
    struct AIModel {
        string modelName;
        string version;
        bool isVerified;
        string verificationDetails;
    }

    mapping(string => AIModel) public models;

    event ModelVerified(string modelName, string version, string details);
    event ModelInvalidated(string modelName, string version);

    // Función para registrar un modelo de IA
    function registerModel(string calldata _modelName, string calldata _version) external onlyOwner {
        models[_modelName] = AIModel({
            modelName: _modelName,
            version: _version,
            isVerified: false,
            verificationDetails: ""
        });
    }

    // Función para verificar un modelo de IA
    function verifyModel(string calldata _modelName, string calldata _details) external onlyOwner {
        require(bytes(models[_modelName].modelName).length != 0, "Modelo no registrado");

        models[_modelName].isVerified = true;
        models[_modelName].verificationDetails = _details;

        emit ModelVerified(_modelName, models[_modelName].version, _details);
    }

    // Función para invalidar un modelo de IA
    function invalidateModel(string calldata _modelName) external onlyOwner {
        require(bytes(models[_modelName].modelName).length != 0, "Modelo no registrado");

        models[_modelName].isVerified = false;
        emit ModelInvalidated(_modelName, models[_modelName].version);
    }

    // Función para obtener los detalles de un modelo de IA
    function getModelDetails(string calldata _modelName) external view returns (string memory, string memory, bool, string memory) {
        require(bytes(models[_modelName].modelName).length != 0, "Modelo no registrado");

        AIModel memory model = models[_modelName];
        return (model.modelName, model.version, model.isVerified, model.verificationDetails);
    }
}
