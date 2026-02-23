// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract PropertyManagement is AccessControl {
    bytes32 public constant MANAGER_ROLE = keccak256("MANAGER_ROLE");
    IERC20 public paymentToken;

    struct Property {
        uint256 id;
        string name;
        string location;
        uint256 price;
        address owner;
        bool isForSale;
    }

    mapping(uint256 => Property) public properties;
    uint256[] public propertyIds;
    uint256 public nextPropertyId = 1;

    constructor(address _paymentTokenAddress) {
        paymentToken = IERC20(_paymentTokenAddress);
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MANAGER_ROLE, msg.sender);
    }

    modifier onlyManager() {
        require(hasRole(MANAGER_ROLE, msg.sender), "Caller is not a manager");
        _;
    }

    function createProperty(string memory _name, string memory _location, uint256 _price) public onlyManager {
        properties[nextPropertyId] = Property({
            id: nextPropertyId,
            name: _name,
            location: _location,
            price: _price,
            owner: msg.sender,
            isForSale: true
        });
        
        propertyIds.push(nextPropertyId);
        nextPropertyId++;
    }

    function removeProperty(uint256 _id) public onlyManager {
        require(properties[_id].id != 0, "Property does not exist");

        delete properties[_id];

        for (uint256 i = 0; i < propertyIds.length; i++) {
            if (propertyIds[i] == _id) {
                propertyIds[i] = propertyIds[propertyIds.length - 1];
                propertyIds.pop();
                break;
            }
        }
    }

    function getAllProperties() public view returns (Property[] memory) {
        Property[] memory allProperties = new Property[](propertyIds.length);
        
        for (uint256 i = 0; i < propertyIds.length; i++) {
            allProperties[i] = properties[propertyIds[i]];
        }
        
        return allProperties;
    }

    function buyProperty(uint256 _id) public {
        Property storage propertyItem = properties[_id];
        
        require(propertyItem.id != 0, "Property does not exist");
        require(propertyItem.isForSale, "Property is not for sale");

        uint256 price = propertyItem.price;
        address previousOwner = propertyItem.owner;

        require(paymentToken.transferFrom(msg.sender, previousOwner, price), "Token transfer failed");

        propertyItem.owner = msg.sender;
        propertyItem.isForSale = false;
    }
}