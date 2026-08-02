// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface AggregatorV3Interface {
    function latestRoundData()
        external
        view
        returns (uint80, int256, uint256, uint256, uint80);
}

contract FundMe {
    mapping(address => uint256) public addressToAmountFunded;
    address[] public funders;
    address public immutable owner;
    uint256 public constant MINIMUM_USD = 5e18;
    // أقصى عمر مقبول للسعر: ساعة واحدة
    uint256 public constant TIMEOUT = 1 hours;
    address public priceFeedAddress;

    constructor(address _priceFeedAddress) {
        owner = msg.sender;
        priceFeedAddress = _priceFeedAddress;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    function getPrice() public view returns (uint256) {
        AggregatorV3Interface priceFeed = AggregatorV3Interface(priceFeedAddress);
        (
            uint80 roundId,
            int256 price,
            ,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        require(price > 0, "Invalid price");
        require(updatedAt > 0, "Round not complete");
        require(answeredInRound >= roundId, "Stale round");
        require(block.timestamp - updatedAt < TIMEOUT, "Stale price");

        return uint256(price) * 1e10; // 8 decimals → 18 decimals
    }

    function getConversionRate(uint256 ethAmount) public view returns (uint256) {
        return (getPrice() * ethAmount) / 1e18;
    }

    function fund() public payable {
        require(getConversionRate(msg.value) >= MINIMUM_USD, "Send more ETH");
        addressToAmountFunded[msg.sender] += msg.value;
        funders.push(msg.sender);
    }

    function withdraw() public onlyOwner {
        for (uint256 i = 0; i < funders.length; i++) {
            addressToAmountFunded[funders[i]] = 0;
        }
        funders = new address[](0);
        (bool ok,) = payable(owner).call{value: address(this).balance}("");
        require(ok, "Withdraw failed");
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }
}
