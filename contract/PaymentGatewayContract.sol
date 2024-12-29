// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract PaymentGatewayContract is Ownable {
    // El token que se utilizará para los pagos (ERC-20)
    IERC20 public paymentToken;

    // Definir un porcentaje de comisión sobre cada transacción
    uint256 public feePercentage;  // Porcentaje de comisión, por ejemplo 2% = 200

    // Evento que se emite cuando se recibe un pago
    event PaymentReceived(address indexed payer, uint256 amount);
    event PaymentTransferred(address indexed recipient, uint256 amount);
    event PaymentRefunded(address indexed payer, uint256 amount);

    // Constructor que establece el token de pago y la comisión
    constructor(IERC20 _paymentToken, uint256 _feePercentage) {
        paymentToken = _paymentToken;
        feePercentage = _feePercentage;
    }

    // Función para establecer la comisión, solo puede ser llamada por el propietario
    function setFeePercentage(uint256 _feePercentage) external onlyOwner {
        require(_feePercentage <= 10000, "Fee cannot be more than 100%");
        feePercentage = _feePercentage;
    }

    // Función para recibir un pago en tokens
    function receivePayment(uint256 amount) external {
        require(amount > 0, "Payment amount must be greater than zero");

        // Transferir los tokens del pagador al contrato
        require(paymentToken.transferFrom(msg.sender, address(this), amount), "Payment failed");

        // Emitir evento de pago recibido
        emit PaymentReceived(msg.sender, amount);
    }

    // Función para transferir el pago a un destinatario, descontando la comisión
    function transferPayment(address recipient, uint256 amount) external onlyOwner {
        require(recipient != address(0), "Recipient address cannot be zero");
        require(amount > 0, "Amount must be greater than zero");

        uint256 fee = (amount * feePercentage) / 10000;
        uint256 amountAfterFee = amount - fee;

        // Realizar la transferencia al destinatario
        require(paymentToken.transfer(recipient, amountAfterFee), "Payment transfer failed");

        // Emitir evento de transferencia
        emit PaymentTransferred(recipient, amountAfterFee);
    }

    // Función para reembolsar el pago al pagador (solo si es necesario)
    function refundPayment(address payer, uint256 amount) external onlyOwner {
        require(payer != address(0), "Payer address cannot be zero");
        require(amount > 0, "Amount must be greater than zero");

        // Reembolsar la cantidad al pagador
        require(paymentToken.transfer(payer, amount), "Refund failed");

        // Emitir evento de reembolso
        emit PaymentRefunded(payer, amount);
    }

    // Función para consultar el saldo de tokens en el contrato
    function getContractBalance() external view returns (uint256) {
        return paymentToken.balanceOf(address(this));
    }

    // Función para que el propietario retire fondos del contrato
    function withdrawFunds(uint256 amount) external onlyOwner {
        require(amount > 0, "Amount must be greater than zero");
        uint256 contractBalance = paymentToken.balanceOf(address(this));
        require(amount <= contractBalance, "Insufficient funds in contract");

        // Retirar fondos al propietario
        require(paymentToken.transfer(owner(), amount), "Withdrawal failed");
    }
}
