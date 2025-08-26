//SPDX-Licenser-Identifier: UNLICENSED

pragma solidity ^0.8.30;

contract CrowdFunding {
    struct Campaign {
        address payable creator;
        string name;
        string purpose;
        uint targetAmount;
        uint amountCollected;
        uint startDate;
        uint endDate;
        bool isAmountWithdrawn;
        mapping(address => uint) contributors;
    }

    mapping(uint => Campaign) public campaigns;
    uint public nextCampaignID;

    event CampaignStarted(uint campaignId, address creator, uint targetAmount);
    event ContributionMade(uint campaignId, address contributor, uint amount);
    event FundsWithdrawn(uint campaignId, uint amount);
    event RefundIssued(uint campaignId, address contributor, uint amount);

    modifier onlyOwner(uint _campaignID) {
        require(
            msg.sender == campaigns[_campaignID].creator,
            "Only campaign creator allowed"
        );
        _;
    }

    function startCampaign(
        string memory _name,
        string memory _purpose,
        uint _targetAmount,
        uint _startDate,
        uint _endDate
    ) public {
        require(
            _targetAmount >= 0.1 ether,
            "You have to contribute minimum 0.1 ETH"
        );
        require(_endDate > _startDate, "End date must be after start date");
        Campaign storage campaign = campaigns[nextCampaignID];
        campaign.creator = payable(msg.sender);
        campaign.name = _name;
        campaign.purpose = _purpose;
        campaign.targetAmount = _targetAmount;
        campaign.amountCollected = 0;
        campaign.startDate = _startDate;
        campaign.endDate = _endDate;
        campaign.isAmountWithdrawn = false;

        emit CampaignStarted(nextCampaignID, msg.sender, _targetAmount);

        nextCampaignID++;
    }

    function contribute(uint _campaignID) public payable {
        Campaign storage campaign = campaigns[_campaignID];
        require(
            block.timestamp >= campaign.startDate,
            "Campaign not started yet"
        );
        require(block.timestamp <= campaign.endDate, "Campaign has ended");
        require(msg.value > 0.1 ether, "Contributions must greater than 5");
        campaign.amountCollected += msg.value;
        campaign.contributors[msg.sender] += msg.value;
        emit ContributionMade(_campaignID, msg.sender, msg.value);
    }

    function withDrawn(uint _campaignID) public onlyOwner(_campaignID) {
        Campaign storage campaign = campaigns[_campaignID];
        //Instead of using require, we have an option to use modifiers for all functions to use
        //require(msg.sender == campaign.creator, "Only Owner can withdrawn");
        require(
            campaign.amountCollected >= campaign.targetAmount,
            "Target Amount is not reached"
        );
        require(!campaign.isAmountWithdrawn, "Funds already withdrawn");
        campaign.isAmountWithdrawn = true;
        campaign.creator.transfer(campaign.amountCollected);
        emit FundsWithdrawn(_campaignID, campaign.amountCollected);
    }

    function refund(uint _campaignID) public {
        Campaign storage campaign = campaigns[_campaignID];
        uint contributed = campaign.contributors[msg.sender];
        require(contributed > 0, "You have not contributed to this campaign");
        campaign.contributors[msg.sender] = 0;
        payable(msg.sender).transfer(contributed);
        emit RefundIssued(_campaignID, msg.sender, contributed);
    }

    function getCampaign(
        uint _campaignID
    )
        public
        view
        returns (
            address creator,
            string memory name,
            string memory purpose,
            uint targetAmount,
            uint amountCollected,
            uint startDate,
            uint endDate,
            bool isAmountWithdrawn
        )
    {
        Campaign storage campaign = campaigns[_campaignID];
        return (
            campaign.creator,
            campaign.name,
            campaign.purpose,
            campaign.targetAmount,
            campaign.amountCollected,
            campaign.startDate,
            campaign.endDate,
            campaign.isAmountWithdrawn
        );
    }
}
