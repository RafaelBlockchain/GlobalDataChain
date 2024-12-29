// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AIPerformanceMonitoringContract is Ownable {
    struct PerformanceMetrics {
        uint256 accuracy;
        uint256 recall;
        uint256 f1Score;
        bool isOptimal;
    }

    mapping(string => PerformanceMetrics) public modelPerformance;

    event ModelPerformanceMonitored(string modelName, uint256 accuracy, uint256 recall, uint256 f1Score, bool isOptimal);

    // Función para registrar métricas de desempeño
    function registerPerformanceMetrics(string calldata _modelName, uint256 _accuracy, uint256 _recall, uint256 _f1Score) external onlyOwner {
        bool isOptimal = _accuracy >= 80 && _f1Score >= 80;
        modelPerformance[_modelName] = PerformanceMetrics({
            accuracy: _accuracy,
            recall: _recall,
            f1Score: _f1Score,
            isOptimal: isOptimal
        });

        emit ModelPerformanceMonitored(_modelName, _accuracy, _recall, _f1Score, isOptimal);
    }

    // Función para obtener las métricas de desempeño de un modelo
    function getModelPerformance(string calldata _modelName) external view returns (uint256, uint256, uint256, bool) {
        PerformanceMetrics memory metrics = modelPerformance[_modelName];
        return (metrics.accuracy, metrics.recall, metrics.f1Score, metrics.isOptimal);
    }
}
