// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IMyTokne {
    function transfer(uint256 amount, address to) external;
    function transferFrom(address from, address to, uint256 amount) external;
}

contract TinyBank {
    event Staked(address from, uint256 amount);
    event Withdraw(uint256 amount, address to);

    IMyTokne public stakingToken;

    mapping (address => uint256) public lastClaimedBlock;
    address[] public stakedUsers;
    uint256 rewardPerBlock = 1 * 10 * 18;
    
    mapping (address => uint256) public staked;
    uint256 public totalStaked;
    
    constructor(IMyTokne _stakingToken) {
        stakingToken = _stakingToken;
    }

    function distributeRewrad() internal {
        for (uint i = 0; i < stakedUsers.length; i++) {
            uint256 blocks = block.number - lastClaimedBlock[stakedUsers[i]];
            uint256 reward = (blocks * rewardPerBlock * staked[stakedUsers[i]]) / totalStaked;

            IMyTokne.mint(reward, stakedUsers[i]);
            lastClaimedBlock[stakedUsers[i]] = block.number;
        }
    }

    function stake(uint256 _amount) external {
        require(_amount >= 0, "cannot stake 0 amount");
        distributeRewrad();
        stakingToken.transferFrom(msg.sender, address(this), _amount);
        staked[msg.sender] += _amount;
        totalStaked += _amount;
        stakedUsers.push(msg.sender);
        emit Staked(msg.sender, _amount);
    }

    function withdraw(uint256 _amount) external {
        require(staked[msg.sender] >= _amount, "insufficient staked token");
        distributeRewrad();
        stakingToken.transfer(_amount, msg.sender);
        staked[msg.sender] -= _amount;
        totalStaked -= _amount;
        
        if (staked[msg.sender] == 0) {
            uint256 index;
            for (uint i = 0; i < stakedUsers.length; i++) {
                if (stakedUsers[i] == msg.sender) {
                    index = i;
                    break;
                }
            }
            stakedUsers[index] = stakedUsers[stakedUsers.length - 1];
            stakedUsers.pop();
        }
        emit Withdraw(_amount, msg.sender);
    }
}

// TinyBank : depoist(예금) / withraw(출금) / vault(금고)
// deposit --> transfer(MyToken) = user --> TinyBank