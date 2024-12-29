// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title DataExchangeContract
 * @dev Contrato para facilitar el intercambio de datos entre proveedores y consumidores en la blockchain.
 */
contract DataExchangeContract {
    address public admin;

    // Estructura para representar un paquete de datos
    struct DataPackage {
        address provider;
        uint256 price;
        string metadata;
        bool isAvailable;
    }

    // Mapeo de ID de paquete a datos
    mapping(bytes32 => DataPackage) public dataPackages;

    // Mapeo para rastrear las compras realizadas por los consumidores
    mapping(bytes32 => mapping(address => bool)) public purchases;

    // Eventos
    event DataPackageListed(bytes32 indexed packageId, address indexed provider, uint256 price, string metadata);
    event DataPackagePurchased(bytes32 indexed packageId, address indexed buyer, uint256 price);
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    // Modificador para restringir funciones al administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    /**
     * @dev Lista un nuevo paquete de datos en el contrato.
     * @param packageId Identificador único del paquete.
     * @param price Precio del paquete de datos (en wei).
     * @param metadata Metadatos descriptivos del paquete.
     */
    function listDataPackage(bytes32 packageId, uint256 price, string calldata metadata) external {
        require(price > 0, "Price must be greater than zero");
        require(!dataPackages[packageId].isAvailable, "Package already exists");

        dataPackages[packageId] = DataPackage({
            provider: msg.sender,
            price: price,
            metadata: metadata,
            isAvailable: true
        });

        emit DataPackageListed(packageId, msg.sender, price, metadata);
    }

    /**
     * @dev Compra un paquete de datos.
     * @param packageId Identificador del paquete que se desea comprar.
     */
    function purchaseDataPackage(bytes32 packageId) external payable {
        DataPackage storage dataPackage = dataPackages[packageId];

        require(dataPackage.isAvailable, "Data package is not available");
        require(msg.value == dataPackage.price, "Incorrect payment amount");
        require(!purchases[packageId][msg.sender], "Package already purchased");

        purchases[packageId][msg.sender] = true;

        // Transferir el pago al proveedor
        payable(dataPackage.provider).transfer(msg.value);

        emit DataPackagePurchased(packageId, msg.sender, dataPackage.price);
    }

    /**
     * @dev Cambia la dirección del administrador.
     * @param newAdmin Dirección del nuevo administrador.
     */
    function changeAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "New admin cannot be the zero address");
        address oldAdmin = admin;
        admin = newAdmin;

        emit AdminChanged(oldAdmin, newAdmin);
    }
}
