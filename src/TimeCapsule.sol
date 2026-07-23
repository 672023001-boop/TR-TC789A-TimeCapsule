// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
 
contract TimeCapsule {
    struct Capsule {
        address owner;
        string message;
        uint256 unlockTime;
        bool opened;
    }
 
    mapping(uint256 => Capsule) private capsules;
    uint256 public capsuleCount;
 
    event CapsuleSealed(uint256 indexed capsuleId, address indexed owner, uint256 unlockTime);
    event CapsuleOpened(uint256 indexed capsuleId, address indexed opener);
 
    // WRITE: menyimpan pesan & batas waktu buka
    function sealMessage(string memory _message, uint256 _unlockTimestamp)
        public
        returns (uint256 capsuleId)
    {
        require(_unlockTimestamp > block.timestamp, "Unlock time must be in the future");
        require(bytes(_message).length > 0, "Message cannot be empty");
        capsuleId = capsuleCount;
        capsules[capsuleId] = Capsule({
            owner: msg.sender,
            message: _message,
            unlockTime: _unlockTimestamp,
            opened: false
        });
        capsuleCount++;
        emit CapsuleSealed(capsuleId, msg.sender, _unlockTimestamp);
    }
 
    // READ: membaca pesan; revert jika waktu belum tiba
    function readMessage(uint256 _capsuleId) public returns (string memory) {
        Capsule storage cap = capsules[_capsuleId];
        require(cap.owner != address(0), "Capsule does not exist");
        require(block.timestamp >= cap.unlockTime, "Capsule is still locked");
        if (!cap.opened) {
            cap.opened = true;
            emit CapsuleOpened(_capsuleId, msg.sender);
        }
        return cap.message;
    }
 
    // Bantuan tambahan (view) untuk cek status tanpa membuka kapsul
    function getCapsuleStatus(uint256 _capsuleId)
        public
        view
        returns (address owner, uint256 unlockTime, bool opened, bool isUnlocked)
    {
        Capsule storage cap = capsules[_capsuleId];
        return (cap.owner, cap.unlockTime, cap.opened, block.timestamp >= cap.unlockTime);
    }
}
