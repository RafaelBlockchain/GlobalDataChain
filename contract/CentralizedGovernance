// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title CentralizedGovernance
 * @dev Contrato de gobernanza centralizada para administrar y controlar aspectos clave del sistema.
 */
contract CentralizedGovernance {
    address public admin;

    // Eventos
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);
    event ActionApproved(bytes32 indexed actionId, string description, address indexed approver);
    event FundsWithdrawn(address indexed to, uint256 amount);

    // Modificador para restringir funciones al administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    constructor() {
        admin = msg.sender;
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
     * @dev Aprueba una acción específica en el sistema.
     * @param actionId Identificador único de la acción.
     * @param description Descripción de la acción.
     */
    function approveAction(bytes32 actionId, string calldata description) external onlyAdmin {
        emit ActionApproved(actionId, description, msg.sender);
    }

    /**
     * @dev Permite al administrador retirar fondos del contrato.
     * @param to Dirección a la que se enviarán los fondos.
     * @param amount Monto a retirar.
     */
    function withdrawFunds(address payable to, uint256 amount) external onlyAdmin {
        require(address(this).balance >= amount, "Insufficient balance in the contract");
        require(to != address(0), "Cannot send funds to the zero address");

        to.transfer(amount);
        emit FundsWithdrawn(to, amount);
    }

    /**
     * @dev Función para recibir fondos en el contrato.
     */
    receive() external payable {}

    /**
     * @dev Devuelve el balance del contrato.
     * @return Balance actual del contrato.
     */
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
