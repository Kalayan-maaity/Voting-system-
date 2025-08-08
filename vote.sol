// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title SimpleCounter
 * @dev A basic Ethereum smart contract demonstrating:
 * - State variables
 * - Functions with different visibility
 * - Events
 * - Modifiers
 * - Basic access control
 */
contract SimpleCounter {
    // State variables
    address public owner;
    uint256 public counter;
    bool public paused;
    
    // Mapping to track user interactions
    mapping(address => uint256) public userCounters;
    
    // Array to store all users who interacted
    address[] public users;
    
    // Events
    event CounterIncremented(address indexed user, uint256 newValue);
    event CounterDecremented(address indexed user, uint256 newValue);
    event CounterReset(address indexed resetter, uint256 timestamp);
    event PauseToggled(bool isPaused);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }
    
    modifier validAddress(address _address) {
        require(_address != address(0), "Invalid address");
        _;
    }
    
    /**
     * @dev Constructor sets the deployer as owner and initializes counter
     */
    constructor() {
        owner = msg.sender;
        counter = 0;
        paused = false;
    }
    
    /**
     * @dev Increment the global counter and user's personal counter
     */
    function increment() public whenNotPaused {
        counter++;
        
        // If this is user's first interaction, add them to users array
        if (userCounters[msg.sender] == 0) {
            users.push(msg.sender);
        }
        
        userCounters[msg.sender]++;
        
        emit CounterIncremented(msg.sender, counter);
    }
    
    /**
     * @dev Decrement the counter (only if greater than 0)
     */
    function decrement() public whenNotPaused {
        require(counter > 0, "Counter cannot go below zero");
        
        counter--;
        
        emit CounterDecremented(msg.sender, counter);
    }
    
    /**
     * @dev Reset counter to zero (only owner)
     */
    function reset() public onlyOwner {
        counter = 0;
        
        emit CounterReset(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Toggle pause state (only owner)
     */
    function togglePause() public onlyOwner {
        paused = !paused;
        
        emit PauseToggled(paused);
    }
    
    /**
     * @dev Get current counter value
     * @return Current counter value
     */
    function getCounter() public view returns (uint256) {
        return counter;
    }
    
    /**
     * @dev Get user's personal counter
     * @param _user Address of the user
     * @return User's counter value
     */
    function getUserCounter(address _user) public view returns (uint256) {
        return userCounters[_user];
    }
    
    /**
     * @dev Get total number of unique users
     * @return Number of users who have interacted with the contract
     */
    function getTotalUsers() public view returns (uint256) {
        return users.length;
    }
    
    /**
     * @dev Get contract info
     * @return owner_ Contract owner
     * @return counter_ Current counter value
     * @return paused_ Pause status
     * @return totalUsers_ Total unique users
     */
    function getContractInfo() public view returns (
        address owner_,
        uint256 counter_,
        bool paused_,
        uint256 totalUsers_
    ) {
        return (owner, counter, paused, users.length);
    }
    
    /**
     * @dev Transfer ownership to a new owner
     * @param newOwner Address of the new owner
     */
    function transferOwnership(address newOwner) public onlyOwner validAddress(newOwner) {
        address previousOwner = owner;
        owner = newOwner;
        
        emit OwnershipTransferred(previousOwner, newOwner);
    }
    
    /**
     * @dev Emergency function to withdraw any accidentally sent ETH
     * Only owner can withdraw
     */
    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        
        (bool success, ) = payable(owner).call{value: balance}("");
        require(success, "Withdrawal failed");
    }
    
    /**
     * @dev Fallback function to receive ETH
     */
    receive() external payable {
        // Contract can receive ETH
    }
    
    /**
     * @dev Fallback function for unknown function calls
     */
    fallback() external payable {
        // Handle unknown function calls
    }
}

/**
 * @title SimpleToken
 * @dev A basic ERC20-like token contract
 */
contract SimpleToken {
    string public name = "SimpleToken";
    string public symbol = "STK";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
    constructor(uint256 _totalSupply) {
        totalSupply = _totalSupply * 10**decimals;
        balanceOf[msg.sender] = totalSupply;
    }
    
    function transfer(address _to, uint256 _value) public returns (bool success) {
        require(balanceOf[msg.sender] >= _value, "Insufficient balance");
        require(_to != address(0), "Invalid recipient");
        
        balanceOf[msg.sender] -= _value;
        balanceOf[_to] += _value;
        
        emit Transfer(msg.sender, _to, _value);
        return true;
    }
    
    function approve(address _spender, uint256 _value) public returns (bool success) {
        allowance[msg.sender][_spender] = _value;
        
        emit Approval(msg.sender, _spender, _value);
        return true;
    }
    
    function transferFrom(address _from, address _to, uint256 _value) public returns (bool success) {
        require(balanceOf[_from] >= _value, "Insufficient balance");
        require(allowance[_from][msg.sender] >= _value, "Insufficient allowance");
        require(_to != address(0), "Invalid recipient");
        
        balanceOf[_from] -= _value;
        balanceOf[_to] += _value;
        allowance[_from][msg.sender] -= _value;
        
        emit Transfer(_from, _to, _value);
        return true;
    }
}
