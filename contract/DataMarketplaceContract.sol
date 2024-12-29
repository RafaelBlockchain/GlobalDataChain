// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DataMarketplaceContract is Ownable {
    // Estructura para representar un producto de datos en el marketplace
    struct DataProduct {
        address seller;
        string dataDescription;
        uint256 price;
        bool isActive;
    }

    // Mapeo de ID de producto a DataProduct
    mapping(uint256 => DataProduct) public dataProducts;

    // ID único para los productos de datos
    uint256 public productIdCounter;

    // Token de pago para el marketplace (por ejemplo, un ERC-20 token)
    IERC20 public paymentToken;

    // Evento cuando un nuevo producto de datos es publicado
    event DataProductPublished(uint256 productId, address indexed seller, string dataDescription, uint256 price);

    // Evento cuando un producto de datos es comprado
    event DataProductPurchased(uint256 productId, address indexed buyer, uint256 price);

    // Evento cuando un producto de datos es desactivado
    event DataProductDeactivated(uint256 productId);

    // Constructor
    constructor(IERC20 _paymentToken) {
        paymentToken = _paymentToken;
    }

    // Función para publicar un nuevo producto de datos en el marketplace
    function publishDataProduct(string calldata dataDescription, uint256 price) external {
        require(bytes(dataDescription).length > 0, "Data description cannot be empty");
        require(price > 0, "Price must be greater than zero");

        productIdCounter++;

        DataProduct memory newProduct = DataProduct({
            seller: msg.sender,
            dataDescription: dataDescription,
            price: price,
            isActive: true
        });

        dataProducts[productIdCounter] = newProduct;

        emit DataProductPublished(productIdCounter, msg.sender, dataDescription, price);
    }

    // Función para comprar un producto de datos
    function purchaseDataProduct(uint256 productId) external {
        DataProduct storage product = dataProducts[productId];
        require(product.isActive, "Product is no longer available");
        require(product.seller != msg.sender, "Seller cannot purchase their own data");

        uint256 price = product.price;
        address seller = product.seller;

        // Transferir tokens del comprador al vendedor
        require(paymentToken.transferFrom(msg.sender, seller, price), "Payment transfer failed");

        // Desactivar el producto después de la compra
        product.isActive = false;

        emit DataProductPurchased(productId, msg.sender, price);
    }

    // Función para desactivar un producto de datos (por ejemplo, cuando el vendedor ya no quiere venderlo)
    function deactivateDataProduct(uint256 productId) external {
        DataProduct storage product = dataProducts[productId];
        require(product.seller == msg.sender, "Only the seller can deactivate the product");
        require(product.isActive, "Product is already inactive");

        product.isActive = false;

        emit DataProductDeactivated(productId);
    }

    // Función para obtener información sobre un producto de datos
    function getDataProductInfo(uint256 productId) external view returns (address seller, string memory dataDescription, uint256 price, bool isActive) {
        DataProduct storage product = dataProducts[productId];
        return (product.seller, product.dataDescription, product.price, product.isActive);
    }

    // Función para retirar los tokens recolectados por el propietario del contrato (si aplica)
    function withdrawTokens(uint256 amount) external onlyOwner {
        require(paymentToken.transfer(msg.sender, amount), "Withdraw failed");
    }
}
