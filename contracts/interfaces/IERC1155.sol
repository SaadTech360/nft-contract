// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.28;

interface IERC1155 {
    function safeTransferFrom(address _from,address _to,uint256 _value, bytes calldata _data) external;
    function safeBatchTransferFrom(address _from,address _to,uint256[] calldata _value, bytes calldata _data) external;
    function balanceOf(address _owner, uint256 _id) external view returns(uint256);
    function balanceOfBatch(address[] calldata _owners, uint256[] calldata _ids) external view returns(uint256);
    function setApprovalForAll(address _operator,bool _approved) external;
    function isApprovedForAll(address _owner,address _operator) external view returns(bool);

}