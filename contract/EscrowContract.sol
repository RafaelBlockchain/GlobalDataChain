// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract EscrowContract is Ownable {
    // Definición de las partes involucradas en el contrato de custodia
    enum EscrowStatus { Pending, Completed, Canceled }
    
    struct Escrow {
        address buyer;
        address seller;
        uint256 amount;
        EscrowStatus status;
        bool buyerConfirmed;
        bool sellerConfirmed;
    }

    // Mapeo de ID de escrow a contrato de custodia
    mapping(uint256 => Escrow) public escrows;

    // Token de pago (ERC-20)
    IERC20 public paymentToken;

    // Contador para generar ID único para cada transacción de custodia
    uint256 public escrowIdCounter;

    // Eventos
    event EscrowCreated(uint256 indexed escrowId, address indexed buyer, address indexed seller, uint256 amount);
    event EscrowCompleted(uint256 indexed escrowId);
    event EscrowCanceled(uint256 indexed escrowId);
    event EscrowRefunded(uint256 indexed escrowId);

    // Constructor que establece el token de pago
    constructor(IERC20 _paymentToken) {
        paymentToken = _paymentToken;
    }

    // Crear un nuevo contrato de custodia
    function createEscrow(address seller, uint256 amount) external {
        require(seller != address(0), "Seller address cannot be zero");
        require(amount > 0, "Amount must be greater than zero");

        // Transferir la cantidad de tokens desde el comprador al contrato de custodia
        require(paymentToken.transferFrom(msg.sender, address(this), amount), "Payment transfer failed");

        // Incrementar el contador de escrows
        escrowIdCounter++;

        // Crear el escrow
        escrows[escrowIdCounter] = Escrow({
            buyer: msg.sender,
            seller: seller,
            amount: amount,
            status: EscrowStatus.Pending,
            buyerConfirmed: false,
            sellerConfirmed: false
        });

        // Emitir el evento de creación de escrow
        emit EscrowCreated(escrowIdCounter, msg.sender, seller, amount);
    }

    // Función para que el comprador confirme la recepción de la entrega
    function confirmBuyer(uint256 escrowId) external {
        Escrow storage escrow = escrows[escrowId];
        require(escrow.buyer == msg.sender, "Only the buyer can confirm");
        require(escrow.status == EscrowStatus.Pending, "Escrow is not pending");
        
        escrow.buyerConfirmed = true;

        // Si ambas partes confirman, se completa el escrow
        if (escrow.sellerConfirmed) {
            completeEscrow(escrowId);
        }
    }

    // Función para que el vendedor confirme la entrega
    function confirmSeller(uint256 escrowId) external {
        Escrow storage escrow = escrows[escrowId];
        require(escrow.seller == msg.sender, "Only the seller can confirm");
        require(escrow.status == EscrowStatus.Pending, "Escrow is not pending");
        
        escrow.sellerConfirmed = true;

        // Si ambas partes confirman, se completa el escrow
        if (escrow.buyerConfirmed) {
            completeEscrow(escrowId);
        }
    }

    // Completar el escrow y liberar los fondos
    function completeEscrow(uint256 escrowId) internal {
        Escrow storage escrow = escrows[escrowId];
        require(escrow.status == EscrowStatus.Pending, "Escrow is not pending");
        require(escrow.buyerConfirmed && escrow.sellerConfirmed, "Both parties must confirm");

        // Liberar los fondos al vendedor
        require(paymentToken.transfer(escrow.seller, escrow.amount), "Payment transfer failed");

        // Marcar el escrow como completado
        escrow.status = EscrowStatus.Completed;

        emit EscrowCompleted(escrowId);
    }

    // Función para cancelar un escrow antes de la confirmación de ambas partes
    function cancelEscrow(uint256 escrowId) external {
        Escrow storage escrow = escrows[escrowId];
        require(escrow.status == EscrowStatus.Pending, "Escrow is not pending");
        require(escrow.buyer == msg.sender || escrow.seller == msg.sender, "Only buyer or seller can cancel");

        // Si el comprador o vendedor cancela, se reembolsan los fondos al comprador
        escrow.status = EscrowStatus.Canceled;

        // Reembolsar los fondos al comprador
        require(paymentToken.transfer(escrow.buyer, escrow.amount), "Refund failed");

        emit EscrowCanceled(escrowId);
    }

    // Función para reembolsar los fondos en caso de disputa o problemas
    function refundEscrow(uint256 escrowId) external onlyOwner {
        Escrow storage escrow = escrows[escrowId];
        require(escrow.status == EscrowStatus.Pending, "Escrow is not pending");

        // Marcar el escrow como reembolsado
        escrow.status = EscrowStatus.Canceled;

        // Reembolsar los fondos al comprador
        require(paymentToken.transfer(escrow.buyer, escrow.amount), "Refund failed");

        emit EscrowRefunded(escrowId);
    }

    // Función para obtener información de un escrow
    function getEscrowDetails(uint256 escrowId) external view returns (address buyer, address seller, uint256 amount, EscrowStatus status, bool buyerConfirmed, bool sellerConfirmed) {
        Escrow storage escrow = escrows[escrowId];
        return (escrow.buyer, escrow.seller, escrow.amount, escrow.status, escrow.buyerConfirmed, escrow.sellerConfirmed);
    }
}
