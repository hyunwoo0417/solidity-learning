// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

abstract contract ManagedAccess {
    address public owner;
    address[] public managers;
    mapping(address => bool) public isManager;
    mapping(address => bool) public confirmed;

    constructor(address _owner, address[] memory _managers) {
        require(_managers.length >= 3, "At least 3 managers required");
        owner = _owner;
        for (uint256 i = 0; i < _managers.length; i++) {
            managers.push(_managers[i]);
            isManager[_managers[i]] = true;
        }
    }

    modifier onlyManager() {
        require(isManager[msg.sender], "You are not a manager");
        _;
    }

    modifier onlyAllConfirmed() {
        require(isManager[msg.sender], "You are not a manager");
        for (uint256 i = 0; i < managers.length; i++) {
            require(confirmed[managers[i]], "Not all confirmed yet");
        }
        for (uint256 i = 0; i < managers.length; i++) {
            confirmed[managers[i]] = false;
        }
        _;
    }

    function confirm() external onlyManager {
        confirmed[msg.sender] = true;
    }

    function addManager(address _manager) external onlyManager {
        require(!isManager[_manager], "Already a manager");
        managers.push(_manager);
        isManager[_manager] = true;
    }
}


// abstract contract ManagedAccess {
//     address public owner;
//     address public manager;

//     constructor(address _owner, address _manager) {
//         owner = _owner;
//         manager = _manager;
//     }

//     modifier onlyAllConfirmed() {
//         require(msg.sender == owner, "You are not authorized");
//         _;
//     }

//     modifier onlyManager() {
//         require(msg.sender == manager, "You are not authorized");
//         _;
//     }
// }