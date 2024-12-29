// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Importa el estándar BEP-20
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

// Contrato DataToken, basado en BEP-20 y ERC-20
contract DataToken is ERC20Capped, Ownable {

    // Variables de configuración
    uint256 private initialSupply = 1000000 * (10 ** uint256(decimals())); // Total Supply: 1,000,000 tokens (ajustado por decimales)
    
    // Constructor del contrato
    constructor() ERC20("DataToken", "DTK") ERC20Capped(initialSupply) {
        // Mínimo de supply inicial se asigna al creador del contrato (el dueño)
        _mint(msg.sender, initialSupply);
    }

    // Función para la transferencia de tokens
    function transfer(address recipient, uint256 amount) public override returns (bool) {
        return super.transfer(recipient, amount);
    }

    // Función para aprobar un gasto de tokens
    function approve(address spender, uint256 amount) public override returns (bool) {
        return super.approve(spender, amount);
    }

    // Función para transferir desde otro contrato (usado por contratos inteligentes y dApps)
    function transferFrom(address sender, address recipient, uint256 amount) public override returns (bool) {
        return super.transferFrom(sender, recipient, amount);
    }

    // Función para la emisión de nuevos tokens, sólo el propietario puede emitir
    function mint(address account, uint256 amount) public onlyOwner {
        _mint(account, amount);
    }

    // Función para quemar tokens (destrucción de tokens, reduciendo la oferta total)
    function burn(uint256 amount) public onlyOwner {
        _burn(msg.sender, amount);
    }

    // Override de la función de transferencia para ajustarse al límite de supply
    function _mint(address account, uint256 amount) internal override(ERC20, ERC20Capped) {
        super._mint(account, amount);
    }

    // Override de la función de quema para ajustarse al límite de supply
    function _burn(address account, uint256 amount) internal override(ERC20) {
        super._burn(account, amount);
    }
}

