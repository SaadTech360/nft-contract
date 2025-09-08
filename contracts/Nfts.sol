// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "./ERC1155.sol";

contract NFT {
    ERC1155 public nftContract;
    address public owner;
    
    uint256 private _currentTokenId;
    mapping(uint256 => string) private _ipfsHashes;
    mapping(uint256 => string) private _metadata;
    
    event NFTGenerated(address indexed to, uint256 tokenId, string ipfsHash, string metadata);
    event BatchNFTGenerated(address indexed to, uint256[] tokenIds, string[] ipfsHashes);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    
    constructor(address _nftContractAddress) {
        nftContract = ERC1155(_nftContractAddress);
        owner = msg.sender;
        _currentTokenId = 1;
    }
    
    function generateNFT(
        address to,
        uint256 amount,
        string memory ipfsHash,
        string memory metadata
    ) external onlyOwner returns (uint256) {
        require(to != address(0), "Invalid recipient");
        require(amount > 0, "Amount must be positive");
        require(bytes(ipfsHash).length > 0, "IPFS hash required");
        
        uint256 tokenId = _currentTokenId++;
        

        _ipfsHashes[tokenId] = ipfsHash;
        _metadata[tokenId] = metadata;
        
        string memory tokenURI = string(abi.encodePacked("ipfs://", ipfsHash));
        
        nftContract.mint(to, tokenId, amount, tokenURI);
        
        emit NFTGenerated(to, tokenId, ipfsHash, metadata);
        
        return tokenId;
    }
    
    function generateBatchNFT(
        address to,
        uint256[] memory amounts,
        string[] memory ipfsHashes,
        string[] memory metadata
    ) external onlyOwner returns (uint256[] memory) {
        require(to != address(0), "Invalid recipient");
        require(amounts.length == ipfsHashes.length, "Array length mismatch");
        require(amounts.length == metadata.length, "Array length mismatch");
        
        uint256[] memory tokenIds = new uint256[](amounts.length);
        string[] memory tokenURIs = new string[](amounts.length);
        
        for (uint256 i = 0; i < amounts.length; i++) {
            require(amounts[i] > 0, "Amount must be positive");
            require(bytes(ipfsHashes[i]).length > 0, "IPFS hash required");
            
            uint256 tokenId = _currentTokenId++;
            tokenIds[i] = tokenId;
            
            // Store IPFS hash and metadata
            _ipfsHashes[tokenId] = ipfsHashes[i];
            _metadata[tokenId] = metadata[i];
            
            // Create token URI
            tokenURIs[i] = string(abi.encodePacked("ipfs://", ipfsHashes[i]));
        }
        
        // Mint batch using your ERC1155 contract
        nftContract.mintBatch(to, tokenIds, amounts, tokenURIs);
        
        emit BatchNFTGenerated(to, tokenIds, ipfsHashes);
        
        return tokenIds;
    }
    
    // Get IPFS hash for a token
    function getIPFSHash(uint256 tokenId) external view returns (string memory) {
        return _ipfsHashes[tokenId];
    }
    
    // Get metadata for a token
    function getMetadata(uint256 tokenId) external view returns (string memory) {
        return _metadata[tokenId];
    }
    
    function updateMetadata(uint256 tokenId, string memory newMetadata) external onlyOwner {
        require(bytes(_ipfsHashes[tokenId]).length > 0, "Token does not exist");
        _metadata[tokenId] = newMetadata;
    }
    
    function getCurrentTokenId() external view returns (uint256) {
        return _currentTokenId;
    }
    
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid owner");
        owner = newOwner;
    }
    
    function withdraw() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }
    
    function getNFTContract() external view returns (address) {
        return address(nftContract);
    }
}