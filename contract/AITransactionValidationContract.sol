// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AITransactionValidationContract is Ownable {
    struct AIPrediction {
        string modelName;
        string predictionData;
        uint256 confidenceScore;
        bool isValid;
    }

    mapping(uint256 => AIPrediction) public predictions;
    uint256 public predictionCount;

    event PredictionValidated(uint256 predictionId, bool isValid);

    // Función para registrar una predicción de IA
    function registerPrediction(
        string calldata _modelName,
        string calldata _predictionData,
        uint256 _confidenceScore
    ) external onlyOwner {
        require(_confidenceScore >= 0 && _confidenceScore <= 100, "Confianza fuera de rango");

        predictionCount++;
        predictions[predictionCount] = AIPrediction({
            modelName: _modelName,
            predictionData: _predictionData,
            confidenceScore: _confidenceScore,
            isValid: false
        });
    }

    // Función para validar una predicción de IA
    function validatePrediction(uint256 _predictionId) external onlyOwner {
        require(predictions[_predictionId].confidenceScore >= 80, "Predicción no confiable");

        predictions[_predictionId].isValid = true;
        emit PredictionValidated(_predictionId, true);
    }

    // Función para invalidar una predicción de IA
    function invalidatePrediction(uint256 _predictionId) external onlyOwner {
        predictions[_predictionId].isValid = false;
        emit PredictionValidated(_predictionId, false);
    }

    // Función para obtener detalles de una predicción
    function getPredictionDetails(uint256 _predictionId) external view returns (string memory, string memory, uint256, bool) {
        AIPrediction memory prediction = predictions[_predictionId];
        return (prediction.modelName, prediction.predictionData, prediction.confidenceScore, prediction.isValid);
    }
}
