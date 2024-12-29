// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AIDataAnalysisContract is Ownable {
    struct DataAnalysis {
        string modelName;
        string analysisResult;
        uint256 analysisTimestamp;
    }

    mapping(uint256 => DataAnalysis) public analyses;
    uint256 public analysisCount;

    event DataAnalysisCompleted(uint256 analysisId, string result);

    // Función para registrar un análisis de datos
    function registerDataAnalysis(string calldata _modelName, string calldata _analysisResult) external onlyOwner {
        analysisCount++;
        analyses[analysisCount] = DataAnalysis({
            modelName: _modelName,
            analysisResult: _analysisResult,
            analysisTimestamp: block.timestamp
        });

        emit DataAnalysisCompleted(analysisCount, _analysisResult);
    }

    // Función para obtener detalles de un análisis de datos
    function getAnalysisDetails(uint256 _analysisId) external view returns (string memory, string memory, uint256) {
        DataAnalysis memory analysis = analyses[_analysisId];
        return (analysis.modelName, analysis.analysisResult, analysis.analysisTimestamp);
    }
}
