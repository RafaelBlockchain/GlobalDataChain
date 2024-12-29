// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title TransactionFeeContract
 * @dev Contrato para gestionar y cobrar tarifas por transacciones realizadas en el sistema.
 */
contract TransactionFeeContract {
    address public admin;
    uint256 public feePercentage; // Tarifa en base a un porcentaje (por ejemplo, 3 = 3%)

    // Mapeo para rastrear los ingresos generados por las tarifas
    uint256 public totalFeesCollected;

    // Eventos
    event FeeUpdated(uint256 oldFee, uint256 newFee);
    event FeeCollected(address indexed payer, uint256 amount);
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    // Modificador para funciones restringidas al administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    constructor(uint256 initialFeePercentage) {
        require(initialFeePercentage > 0, "Initial fee must be greater than zero");
        admin = msg.sender;
        feePercentage = initialFeePercentage;
    }

    /**
     * @dev Calcula y cobra la tarifa basada en el monto proporcionado.
     * @param transactionAmount Monto de la transacción sobre el cual se aplica la tarifa.
     */
    function collectFee(uint256 transactionAmount) external payable {
        require(transactionAmount > 0, "Transaction amount must be greater than zero");
        uint256 fee = (transactionAmount * feePercentage) / 100;
        require(msg.value == fee, "Incorrect fee amount sent");

        totalFeesCollected += fee;

        emit FeeCollected(msg.sender, fee);
    }

    /**
     * @dev Actualiza el porcentaje de tarifa.
     * @param newFeePercentage Nuevo porcentaje de tarifa.
     */
    function updateFee(uint256 newFeePercentage) external onlyAdmin {
        require(newFeePercentage > 0, "Fee percentage must be greater than zero");
        uint256 oldFee = feePercentage;
        feePercentage = newFeePercentage;

        emit FeeUpdated(oldFee, newFeePercentage);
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

    /**
     * @dev Retira las tarifas recolectadas al administrador.
     */
    function withdrawFees() external onlyAdmin {
        uint256 amount = totalFeesCollected;
        require(amount > 0, "No fees to withdraw");

        totalFeesCollected = 0;
        payable(admin).transfer(amount);
    }
}
