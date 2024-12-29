// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract AIDataGovernanceContract is Ownable {
    struct DataPolicy {
        string policyName;
        string dataUsageRights;
        bool isActive;
    }

    mapping(uint256 => DataPolicy) public dataPolicies;
    uint256 public policyCount;

    event DataPolicyCreated(uint256 policyId, string policyName);
    event DataPolicyUpdated(uint256 policyId, string newDataUsageRights);
    event DataPolicyDeactivated(uint256 policyId);

    // Función para crear una nueva política de gobernanza de datos
    function createPolicy(string calldata _policyName, string calldata _dataUsageRights) external onlyOwner {
        policyCount++;
        dataPolicies[policyCount] = DataPolicy({
            policyName: _policyName,
            dataUsageRights: _dataUsageRights,
            isActive: true
        });

        emit DataPolicyCreated(policyCount, _policyName);
    }

    // Función para actualizar una política existente
    function updatePolicy(uint256 _policyId, string calldata _newDataUsageRights) external onlyOwner {
        require(dataPolicies[_policyId].isActive, "Política no activa");
        dataPolicies[_policyId].dataUsageRights = _newDataUsageRights;

        emit DataPolicyUpdated(_policyId, _newDataUsageRights);
    }

    // Función para desactivar una política
    function deactivatePolicy(uint256 _policyId) external onlyOwner {
        require(dataPolicies[_policyId].isActive, "Política no activa");
        dataPolicies[_policyId].isActive = false;

        emit DataPolicyDeactivated(_policyId);
    }

    // Función para obtener detalles de una política
    function getPolicyDetails(uint256 _policyId) external view returns (string memory, string memory, bool) {
        DataPolicy memory policy = dataPolicies[_policyId];
        return (policy.policyName, policy.dataUsageRights, policy.isActive);
    }
}
