// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

// Contrato DataEncryptionContract para cifrado y descifrado de datos
contract DataEncryptionContract is Ownable {
    using ECDSA for bytes32;

    // Mapeo de direcciones a claves públicas para los usuarios
    mapping(address => bytes) public userPublicKeys;

    // Evento para registrar una nueva clave pública para un usuario
    event PublicKeyRegistered(address indexed user, bytes publicKey);
    
    // Evento para cifrado de datos
    event DataEncrypted(address indexed user, bytes encryptedData);

    // Evento para descifrado de datos
    event DataDecrypted(address indexed user, bytes decryptedData);

    // Constructor
    constructor() {}

    // Función para registrar la clave pública de un usuario
    function registerPublicKey(bytes calldata publicKey) external {
        require(publicKey.length > 0, "Public key cannot be empty");
        userPublicKeys[msg.sender] = publicKey;
        emit PublicKeyRegistered(msg.sender, publicKey);
    }

    // Función para cifrar datos usando la clave pública del usuario
    function encryptData(address user, bytes calldata data) external view onlyOwner returns (bytes memory) {
        bytes memory publicKey = userPublicKeys[user];
        require(publicKey.length > 0, "Public key not registered for user");

        // Aquí se implementaría el cifrado de los datos utilizando la clave pública (por ejemplo, con un algoritmo de cifrado como RSA o ECC).
        // Dado que Solidity no soporta cifrado avanzado, este paso es solo ilustrativo y debe realizarse fuera de la cadena.
        
        // Ejemplo de datos cifrados
        bytes memory encryptedData = _simpleEncrypt(data);
        emit DataEncrypted(user, encryptedData);
        return encryptedData;
    }

    // Función para descifrar los datos utilizando la clave privada (por ejemplo, el propietario en este caso)
    function decryptData(bytes calldata encryptedData) external onlyOwner returns (bytes memory) {
        // Aquí se implementaría el descifrado de los datos usando la clave privada del propietario o de otro servicio autorizado.
        bytes memory decryptedData = _simpleDecrypt(encryptedData);
        emit DataDecrypted(msg.sender, decryptedData);
        return decryptedData;
    }

    // Función privada para simular el cifrado de datos (solo para fines ilustrativos)
    function _simpleEncrypt(bytes memory data) private pure returns (bytes memory) {
        // Este es un ejemplo simple de cifrado, en un caso real usarías un algoritmo como RSA o AES
        bytes memory encryptedData = new bytes(data.length);
        for (uint256 i = 0; i < data.length; i++) {
            encryptedData[i] = data[i] ^ 0xFF; // Operación XOR simple como ejemplo
        }
        return encryptedData;
    }

    // Función privada para simular el descifrado de datos (solo para fines ilustrativos)
    function _simpleDecrypt(bytes memory encryptedData) private pure returns (bytes memory) {
        // Operación XOR inversa para descifrado
        return _simpleEncrypt(encryptedData); // XOR es reversible
    }

    // Función para obtener la clave pública de un usuario
    function getPublicKey(address user) external view returns (bytes memory) {
        return userPublicKeys[user];
    }
}
