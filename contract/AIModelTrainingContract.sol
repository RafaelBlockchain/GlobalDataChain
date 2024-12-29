// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AIModelTrainingContract is Ownable {
    struct TrainingSession {
        string modelName;
        string trainingDataHash;  // Hash de los datos usados
        uint256 startTime;
        uint256 endTime;
        bool isCompleted;
    }

    mapping(uint256 => TrainingSession) public trainingSessions;
    uint256 public sessionCount;

    event ModelTrainingStarted(uint256 sessionId, string modelName, string trainingDataHash);
    event ModelTrainingCompleted(uint256 sessionId, string modelName);

    // Función para iniciar un proceso de entrenamiento de modelo
    function startTraining(string calldata _modelName, string calldata _trainingDataHash) external onlyOwner {
        sessionCount++;
        trainingSessions[sessionCount] = TrainingSession({
            modelName: _modelName,
            trainingDataHash: _trainingDataHash,
            startTime: block.timestamp,
            endTime: 0,
            isCompleted: false
        });

        emit ModelTrainingStarted(sessionCount, _modelName, _trainingDataHash);
    }

    // Función para completar el entrenamiento de un modelo
    function completeTraining(uint256 _sessionId) external onlyOwner {
        require(trainingSessions[_sessionId].isCompleted == false, "Entrenamiento ya completado");

        trainingSessions[_sessionId].endTime = block.timestamp;
        trainingSessions[_sessionId].isCompleted = true;

        emit ModelTrainingCompleted(_sessionId, trainingSessions[_sessionId].modelName);
    }

    // Función para obtener los detalles del entrenamiento de un modelo
    function getTrainingSessionDetails(uint256 _sessionId) external view returns (string memory, string memory, uint256, uint256, bool) {
        TrainingSession memory session = trainingSessions[_sessionId];
        return (session.modelName, session.trainingDataHash, session.startTime, session.endTime, session.isCompleted);
    }
}
