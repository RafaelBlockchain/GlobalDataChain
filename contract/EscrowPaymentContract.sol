// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract EscrowPaymentContract is Ownable {
    // Definición de las partes involucradas
    address public buyer;
    address public seller;

    // El token utilizado para el pago (ERC-20)
    IERC20 public paymentToken;

    // Cantidad acordada para el pago
    uint256 public paymentAmount;

    // Estado de la transacción (por ejemplo, '0' = en espera, '1' = completada, '2' = cancelada)
    enum State { Pending, Completed, Cancelled }
    State public currentState;

    // Eventos
    event PaymentDeposited(address indexed buyer, uint256 amount);
    event PaymentReleased(address indexed seller, uint256 amount);
    event PaymentCancelled(address indexed buyer, uint256 amount);

    // Constructor
    constructor(IERC20 _paymentToken, uint256 _paymentAmount, address _seller) {
        paymentToken = _paymentToken;
        paymentAmount = _paymentAmount;
        seller = _seller;
        currentState = State.Pending;  // Estado inicial es 'Pending'
    }

    // Función para el comprador de depositar el pago en custodia
    function depositPayment() external {
        require(msg.sender == buyer || buyer == address(0), "Only buyer can deposit payment");
        require(currentState == State.Pending, "Cannot deposit in current state");
        require(paymentToken.transferFrom(msg.sender, address(this), paymentAmount), "Payment transfer failed");

        buyer = msg.sender;  // Establecer al comprador
        emit PaymentDeposited(msg.sender, paymentAmount);
    }

    // Función para que el vendedor libere el pago una vez se cumplan las condiciones
    function releasePayment() external {
        require(msg.sender == seller, "Only seller can release payment");
        require(currentState == State.Pending, "Cannot release payment in current state");

        // Cambiar el estado a 'Completed' antes de liberar el pago
        currentState = State.Completed;
        require(paymentToken.transfer(seller, paymentAmount), "Payment transfer failed");

        emit PaymentReleased(seller, paymentAmount);
    }

    // Función para que el comprador cancele el pago antes de la liberación
    function cancelPayment() external {
        require(msg.sender == buyer, "Only buyer can cancel the payment");
        require(currentState == State.Pending, "Cannot cancel in current state");

        // Cambiar el estado a 'Cancelled' antes de realizar el reembolso
        currentState = State.Cancelled;
        require(paymentToken.transfer(buyer, paymentAmount), "Refund failed");

        emit PaymentCancelled(buyer, paymentAmount);
    }

    // Función para consultar el estado del contrato
    function getContractState() external view returns (State) {
        return currentState;
    }

    // Función para obtener el saldo del contrato
    function getContractBalance() external view returns (uint256) {
        return paymentToken.balanceOf(address(this));
    }

    // Función para que el propietario retire los fondos en caso de emergencia
    function withdrawFunds(uint256 amount) external onlyOwner {
        require(amount > 0, "Amount must be greater than zero");
        uint256 contractBalance = paymentToken.balanceOf(address(this));
        require(amount <= contractBalance, "Insufficient funds in contract");

        // Retirar fondos del contrato
        require(paymentToken.transfer(owner(), amount), "Withdrawal failed");
    }
}
