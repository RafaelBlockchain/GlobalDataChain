// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title TokenRewardsContract
 * @dev Contrato para gestionar la distribución de recompensas en tokens dentro del ecosistema.
 */
interface IToken {
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract TokenRewardsContract {
    address public admin;
    address public rewardToken; // Dirección del token utilizado para recompensas

    // Registro de recompensas pendientes para los usuarios
    mapping(address => uint256) public rewards;

    // Eventos
    event RewardAssigned(address indexed user, uint256 amount);
    event RewardClaimed(address indexed user, uint256 amount);
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);
    event TokenAddressUpdated(address indexed oldToken, address indexed newToken);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only the admin can perform this action");
        _;
    }

    constructor(address _rewardToken) {
        require(_rewardToken != address(0), "Invalid token address");
        admin = msg.sender;
        rewardToken = _rewardToken;
    }

    /**
     * @dev Asigna recompensas a un usuario.
     * @param user Dirección del usuario que recibirá la recompensa.
     * @param amount Cantidad de tokens a asignar como recompensa.
     */
    function assignReward(address user, uint256 amount) external onlyAdmin {
        require(user != address(0), "Invalid user address");
        require(amount > 0, "Amount must be greater than zero");

        rewards[user] += amount;

        emit RewardAssigned(user, amount);
    }

    /**
     * @dev Permite a un usuario reclamar sus recompensas acumuladas.
     */
    function claimReward() external {
        uint256 reward = rewards[msg.sender];
        require(reward > 0, "No rewards to claim");

        rewards[msg.sender] = 0;
        IToken(rewardToken).transfer(msg.sender, reward);

        emit RewardClaimed(msg.sender, reward);
    }

    /**
     * @dev Cambia la dirección del administrador.
     * @param newAdmin Nueva dirección del administrador.
     */
    function changeAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "New admin cannot be the zero address");
        address oldAdmin = admin;
        admin = newAdmin;

        emit AdminChanged(oldAdmin, newAdmin);
    }

    /**
     * @dev Actualiza la dirección del token de recompensas.
     * @param newToken Nueva dirección del contrato del token de recompensas.
     */
    function updateRewardToken(address newToken) external onlyAdmin {
        require(newToken != address(0), "Invalid token address");
        address oldToken = rewardToken;
        rewardToken = newToken;

        emit TokenAddressUpdated(oldToken, newToken);
    }

    /**
     * @dev Verifica el balance del contrato en el token de recompensas.
     * @return El balance actual del contrato en el token de recompensas.
     */
    function contractBalance() external view returns (uint256) {
        return IToken(rewardToken).balanceOf(address(this));
    }
}
