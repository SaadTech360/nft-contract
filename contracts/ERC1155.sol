// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC1155} from "./interfaces/IERC1155.sol";
import {Events} from "./libs/events.sol";

contract ERC1155 is IERC1155 {
    string public name;
    string public symbol;

    mapping(uint256 => string) private _tokenURIs;

    mapping(address => mapping(uint256 => uint256)) private _balances;

    mapping(address => mapping(address => bool)) private _operatorApprovals;

    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        owner = msg.sender;
    }

    function mint(
        address to,
        uint256 tokenId,
        uint256 amount,
        string memory tokenURI
    ) external onlyOwner {
        require(to != address(0), "Cant Mint to zero address");
        require(amount > 0, "Amount must be greater than Zero");

        _balances[to][tokenId] += amount;
        _setTokenURI(tokenId, tokenURI);

        emit Events.TransferSingle(msg.sender, address(0), to, tokenId, amount);
    }

    function mintBatch(
        address to,
        uint256[] memory tokenIds,
        uint256[] memory amounts,
        string[] memory tokenURIs
    ) external onlyOwner {
        require(to != address(0), "Cant Mint to zero address");

        for (uint256 i = 0; i < tokenIds.length; i++) {
            require(amounts[i] > 0, "Amount must be positive");
            _balances[to][tokenIds[i]] += amounts[i];
            _setTokenURI(tokenIds[i], tokenURIs[i]);
        }

        emit Events.TransferBatch(
            msg.sender,
            address(0),
            to,
            tokenIds,
            amounts
        );
    }

    function setTokenURI(
        uint256 tokenId,
        string memory tokenURI
    ) external onlyOwner {
        _setTokenURI(tokenId, tokenURI);
    }

    function balanceOf(
        address account,
        uint256 id
    ) public view returns (uint256) {
        return _balances[account][id];
    }

    function balanceOfBatch(
        address[] memory accounts,
        uint256[] memory ids
    ) public view returns (uint256[] memory) {
        uint256[] memory batchBalances = new uint256[](accounts.length);

        for (uint256 i = 0; i < accounts.length; i++) {
            batchBalances[i] = balanceOf(accounts[i], ids[i]);
        }

        return batchBalances;
    }

    function setApprovalForAll(address operator, bool approved) public {
        require(msg.sender != operator, "Approve to caller");
        _operatorApprovals[msg.sender][operator] = approved;
        emit Events.ApprovalForAll(msg.sender, operator, approved);
    }

    function isApprovedForAll(
        address account,
        address operator
    ) public view returns (bool) {
        return _operatorApprovals[account][operator];
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public {
        require(
            from == msg.sender || isApprovedForAll(from, msg.sender),
            "Not approved"
        );
        require(to != address(0), "Cant Transfer to zero address");
        require(_balances[from][id] >= amount, "Insufficient balance");

        _balances[from][id] -= amount;
        _balances[to][id] += amount;

        emit Events.TransferSingle(msg.sender, from, to, id, amount);

        _doSafeTransferAcceptanceCheck(msg.sender, from, to, id, amount, data);
    }

    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) public {
        require(
            from == msg.sender || isApprovedForAll(from, msg.sender),
            "Not approved"
        );
        require(to != address(0), "Cant Transfer to zero address");

        for (uint256 i = 0; i < ids.length; i++) {
            require(
                _balances[from][ids[i]] >= amounts[i],
                "Insufficient balance"
            );
            _balances[from][ids[i]] -= amounts[i];
            _balances[to][ids[i]] += amounts[i];
        }

        emit Events.TransferBatch(msg.sender, from, to, ids, amounts);

        _doSafeBatchTransferAcceptanceCheck(
            msg.sender,
            from,
            to,
            ids,
            amounts,
            data
        );
    }

    function uri(uint256 tokenId) public view returns (string memory) {
        return _tokenURIs[tokenId];
    }

    function _setTokenURI(uint256 tokenId, string memory tokenURI) internal {
        _tokenURIs[tokenId] = tokenURI;
        emit Events.URI(tokenURI, tokenId);
    }

    function _doSafeTransferAcceptanceCheck(
        address operator,
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) internal {
        if (to.code.length > 0) {
            try
                IERC1155Receiver(to).onERC1155Received(
                    operator,
                    from,
                    id,
                    amount,
                    data
                )
            returns (bytes4 response) {
                require(
                    response == IERC1155Receiver.onERC1155Received.selector,
                    "ERC1155: transfer to non-ERC1155Receiver implementer"
                );
            } catch {
                revert("ERC1155: transfer to non-ERC1155Receiver implementer");
            }
        }
    }

    function _doSafeBatchTransferAcceptanceCheck(
        address operator,
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) internal {
        if (to.code.length > 0) {
            try
                IERC1155Receiver(to).onERC1155BatchReceived(
                    operator,
                    from,
                    ids,
                    amounts,
                    data
                )
            returns (bytes4 response) {
                require(
                    response ==
                        IERC1155Receiver.onERC1155BatchReceived.selector,
                    "ERC1155: transfer to non-ERC1155Receiver implementer"
                );
            } catch {
                revert("ERC1155: transfer to non-ERC1155Receiver implementer");
            }
        }
    }

    function safeTransferFrom(
        address _from,
        address _to,
        uint256 _value,
        bytes calldata _data
    ) external override {}

    function safeBatchTransferFrom(
        address _from,
        address _to,
        uint256[] calldata _value,
        bytes calldata _data
    ) external override {}
}

interface IERC1155Receiver {
    function onERC1155Received(
        address operator,
        address from,
        uint256 id,
        uint256 value,
        bytes calldata data
    ) external returns (bytes4);

    function onERC1155BatchReceived(
        address operator,
        address from,
        uint256[] calldata ids,
        uint256[] calldata values,
        bytes calldata data
    ) external returns (bytes4);
}
