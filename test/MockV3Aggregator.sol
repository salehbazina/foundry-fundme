// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @notice Mock يُقلّد Chainlink ويسمح بتغيير السعر/الوقت للاختبارات
contract MockV3Aggregator {
    uint8 public decimals;
    int256 public latestAnswer;
    uint80 public roundId;
    uint256 public updatedAt;
    uint80 public answeredInRound;

    constructor(uint8 _decimals, int256 _initialAnswer) {
        decimals = _decimals;
        updateAnswer(_initialAnswer);
    }

    function updateAnswer(int256 _answer) public {
        latestAnswer = _answer;
        roundId += 1;
        updatedAt = block.timestamp;
        answeredInRound = roundId;
    }

    /// @notice للتحكم الكامل في بيانات الجولة (مفيد لاختبار Stale Price)
    function updateRoundData(
        uint80 _roundId,
        int256 _answer,
        uint256 _updatedAt,
        uint80 _answeredInRound
    ) public {
        roundId = _roundId;
        latestAnswer = _answer;
        updatedAt = _updatedAt;
        answeredInRound = _answeredInRound;
    }

    function latestRoundData()
        external
        view
        returns (uint80, int256, uint256, uint256, uint80)
    {
        return (roundId, latestAnswer, 0, updatedAt, answeredInRound);
    }
}
