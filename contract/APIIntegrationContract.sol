// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract APIIntegrationContract is Ownable {
    // Estructura para almacenar la configuración de una API externa
    struct APIConfig {
        string name; // Nombre de la API
        string endpoint; // Endpoint de la API
        string apiKey; // API key para acceder a la API
        bool isActive; // Indica si la API está activa o no
    }

    // Mapeo para almacenar las configuraciones de APIs por ID
    mapping(uint256 => APIConfig) public apiConfigs;
    uint256 public apiConfigCount;

    // Evento para registrar una nueva configuración de API
    event APIConfigAdded(uint256 indexed apiConfigId, string name, string endpoint, bool isActive);
    
    // Evento para actualizar el estado de una API
    event APIConfigUpdated(uint256 indexed apiConfigId, bool isActive);

    // Evento para eliminar una configuración de API
    event APIConfigRemoved(uint256 indexed apiConfigId);

    // Función para agregar una nueva API externa
    function addAPIConfig(string calldata _name, string calldata _endpoint, string calldata _apiKey) external onlyOwner {
        apiConfigCount++;
        uint256 newConfigId = apiConfigCount;

        apiConfigs[newConfigId] = APIConfig({
            name: _name,
            endpoint: _endpoint,
            apiKey: _apiKey,
            isActive: true
        });

        emit APIConfigAdded(newConfigId, _name, _endpoint, true);
    }

    // Función para actualizar la configuración de una API
    function updateAPIConfig(uint256 _configId, bool _isActive) external onlyOwner {
        require(_configId > 0 && _configId <= apiConfigCount, "Invalid API config ID");

        apiConfigs[_configId].isActive = _isActive;
        emit APIConfigUpdated(_configId, _isActive);
    }

    // Función para eliminar una configuración de API
    function removeAPIConfig(uint256 _configId) external onlyOwner {
        require(_configId > 0 && _configId <= apiConfigCount, "Invalid API config ID");

        delete apiConfigs[_configId];
        emit APIConfigRemoved(_configId);
    }

    // Función para obtener la configuración de una API
    function getAPIConfig(uint256 _configId) external view returns (string memory, string memory, string memory, bool) {
        require(_configId > 0 && _configId <= apiConfigCount, "Invalid API config ID");

        APIConfig memory config = apiConfigs[_configId];
        return (config.name, config.endpoint, config.apiKey, config.isActive);
    }

    // Función para obtener el total de configuraciones de APIs registradas
    function getTotalAPIs() external view returns (uint256) {
        return apiConfigCount;
    }

    // Función para realizar un intercambio de datos con una API externa
    // (Nota: la interacción con la API real no se puede hacer desde dentro del contrato inteligente,
    // pero el contrato puede almacenar los datos y luego la lógica off-chain puede hacer la integración)
    function interactWithAPI(uint256 _configId) external view returns (string memory) {
        require(_configId > 0 && _configId <= apiConfigCount, "Invalid API config ID");
        APIConfig memory config = apiConfigs[_configId];

        require(config.isActive, "API is inactive");

        // Aquí podrías agregar la lógica para interactuar con la API externa
        // Esta parte debe manejarse fuera de la blockchain debido a las limitaciones de Ethereum para hacer solicitudes HTTP directas

        // Como ejemplo, solo devolvemos el endpoint de la API
        return string(abi.encodePacked("Interacting with API: ", config.endpoint));
    }
}
