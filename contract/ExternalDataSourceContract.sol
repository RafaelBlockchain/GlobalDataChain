// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract ExternalDataSourceContract is Ownable {
    // Estructura para almacenar la configuración de una fuente de datos externa
    struct DataSource {
        string name; // Nombre de la fuente de datos
        string dataType; // Tipo de datos (por ejemplo, JSON, CSV, etc.)
        string endpoint; // URL del endpoint de la fuente de datos
        string apiKey; // API key para acceder a la fuente de datos (si es necesario)
        bool isActive; // Indica si la fuente de datos está activa o no
    }

    // Mapeo para almacenar las fuentes de datos por ID
    mapping(uint256 => DataSource) public dataSources;
    uint256 public dataSourceCount;

    // Evento para registrar una nueva fuente de datos externa
    event DataSourceAdded(uint256 indexed dataSourceId, string name, string endpoint, bool isActive);

    // Evento para actualizar el estado de una fuente de datos externa
    event DataSourceUpdated(uint256 indexed dataSourceId, bool isActive);

    // Evento para eliminar una fuente de datos externa
    event DataSourceRemoved(uint256 indexed dataSourceId);

    // Función para agregar una nueva fuente de datos externa
    function addDataSource(
        string calldata _name,
        string calldata _dataType,
        string calldata _endpoint,
        string calldata _apiKey
    ) external onlyOwner {
        dataSourceCount++;
        uint256 newDataSourceId = dataSourceCount;

        dataSources[newDataSourceId] = DataSource({
            name: _name,
            dataType: _dataType,
            endpoint: _endpoint,
            apiKey: _apiKey,
            isActive: true
        });

        emit DataSourceAdded(newDataSourceId, _name, _endpoint, true);
    }

    // Función para actualizar la configuración de una fuente de datos externa
    function updateDataSource(uint256 _dataSourceId, bool _isActive) external onlyOwner {
        require(_dataSourceId > 0 && _dataSourceId <= dataSourceCount, "Invalid DataSource ID");

        dataSources[_dataSourceId].isActive = _isActive;
        emit DataSourceUpdated(_dataSourceId, _isActive);
    }

    // Función para eliminar una fuente de datos externa
    function removeDataSource(uint256 _dataSourceId) external onlyOwner {
        require(_dataSourceId > 0 && _dataSourceId <= dataSourceCount, "Invalid DataSource ID");

        delete dataSources[_dataSourceId];
        emit DataSourceRemoved(_dataSourceId);
    }

    // Función para obtener la configuración de una fuente de datos externa
    function getDataSource(uint256 _dataSourceId) external view returns (
        string memory name,
        string memory dataType,
        string memory endpoint,
        string memory apiKey,
        bool isActive
    ) {
        require(_dataSourceId > 0 && _dataSourceId <= dataSourceCount, "Invalid DataSource ID");

        DataSource memory dataSource = dataSources[_dataSourceId];
        return (dataSource.name, dataSource.dataType, dataSource.endpoint, dataSource.apiKey, dataSource.isActive);
    }

    // Función para obtener el total de fuentes de datos registradas
    function getTotalDataSources() external view returns (uint256) {
        return dataSourceCount;
    }

    // Función para interactuar con una fuente de datos externa
    // (Nota: la interacción con la fuente real debe ser gestionada off-chain)
    function interactWithDataSource(uint256 _dataSourceId) external view returns (string memory) {
        require(_dataSourceId > 0 && _dataSourceId <= dataSourceCount, "Invalid DataSource ID");
        DataSource memory dataSource = dataSources[_dataSourceId];

        require(dataSource.isActive, "DataSource is inactive");

        // Aquí podrías agregar la lógica para interactuar con la fuente de datos
        // En un contrato real, esta interacción debe ser gestionada fuera de la cadena
        // (off-chain), por ejemplo, mediante un oráculo que recupere datos y registre los resultados

        // Para este ejemplo, simplemente devolvemos el endpoint de la fuente de datos
        return string(abi.encodePacked("Interacting with data source at endpoint: ", dataSource.endpoint));
    }
}
