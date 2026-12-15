// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// LEO Vault: จ่าย 1 KUB เข้าเล่น เก็บเหรียญได้เหรียญละ 0.1 KUB (สูงสุด 15 เหรียญ/รอบ)
/// ไม่ใช้ OpenZeppelin เพื่อเลี่ยงปัญหา opcode (KUB Mainnet ไม่รองรับ PUSH0/MCOPY)
/// คอมไพล์ด้วย evmVersion "istanbul" เสมอ
contract LeoVault {
    uint256 public constant ENTRY_FEE = 1 ether;
    uint256 public constant COIN_VALUE = 0.1 ether;
    uint8 public constant MAX_COINS = 15;
    uint256 public constant MAX_PAYOUT = uint256(MAX_COINS) * COIN_VALUE; // 1.5 KUB
    uint64 public constant MIN_DURATION = 40; // วินาที (รอบเกมยาว 45 วินาที)

    address public immutable owner;
    uint256 public immutable dailyCap;      // เพดานรางวัลรวมต่อวัน
    bool public paused;
    uint256 public nextId;
    uint256 public reserved;                // รางวัลที่ผู้เล่นยังไม่ได้ถอน (กันไม่ให้ owner ดึงออก)

    struct Round { address player; uint64 startedAt; bool done; }
    mapping(uint256 => Round) public rounds;
    mapping(address => uint256) public pending;
    mapping(uint256 => uint256) public paidOnDay; // วัน (timestamp/1 days) => รางวัลที่จ่ายไปแล้ว
    mapping(address => uint256) public bestCoins; // สถิติสูงสุดของผู้เล่น (ใช้ทำ leaderboard)
    mapping(address => uint256) public roundsPlayed;

    event RoundStarted(uint256 indexed id, address indexed player);
    event RoundFinished(uint256 indexed id, address indexed player, uint8 coins, uint256 payout);
    event Claimed(address indexed player, uint256 amount);
    event Funded(address indexed from, uint256 amount);

    bool private _lock;
    modifier nonReentrant() { require(!_lock, "reentrant"); _lock = true; _; _lock = false; }
    modifier onlyOwner() { require(msg.sender == owner, "owner"); _; }

    constructor(uint256 dailyCap_) payable {
        owner = msg.sender;
        dailyCap = dailyCap_;
        if (msg.value > 0) emit Funded(msg.sender, msg.value);
    }

    receive() external payable { emit Funded(msg.sender, msg.value); }

    /// จ่าย 1 KUB เพื่อเริ่มรอบ ตู้เซฟต้องมีเงินว่างพอจ่ายรางวัลสูงสุดเสมอ
    function startRound() external payable returns (uint256 id) {
        require(!paused, "paused");
        require(msg.value == ENTRY_FEE, "fee");
        require(address(this).balance - reserved >= MAX_PAYOUT, "vault low");
        id = ++nextId;
        rounds[id] = Round(msg.sender, uint64(block.timestamp), false);
        roundsPlayed[msg.sender] += 1;
        emit RoundStarted(id, msg.sender);
    }

    /// บันทึกผลรอบ (เฉพาะผู้เล่นเจ้าของรอบ หลังเล่นครบเวลาขั้นต่ำ)
    function finishRound(uint256 id, uint8 coins) external {
        Round storage r = rounds[id];
        require(r.player == msg.sender, "not yours");
        require(!r.done, "done");
        require(block.timestamp >= r.startedAt + MIN_DURATION, "too early");
        require(coins <= MAX_COINS, "coins");
        r.done = true;

        uint256 payout = uint256(coins) * COIN_VALUE;
        uint256 day = block.timestamp / 1 days;
        require(paidOnDay[day] + payout <= dailyCap, "daily cap");
        paidOnDay[day] += payout;

        reserved += payout;
        pending[msg.sender] += payout;
        if (coins > bestCoins[msg.sender]) bestCoins[msg.sender] = coins;
        emit RoundFinished(id, msg.sender, coins, payout);
    }

    /// ถอนรางวัล (pull pattern) ส่งด้วย call จึงใช้ได้กับ KUB Wallet ที่เป็น smart account
    function claim() external nonReentrant {
        uint256 amt = pending[msg.sender];
        require(amt > 0, "nothing");
        pending[msg.sender] = 0;
        reserved -= amt;
        (bool ok, ) = msg.sender.call{value: amt}("");
        require(ok, "send");
        emit Claimed(msg.sender, amt);
    }

    // ---- เจ้าของ ----
    function setPaused(bool p) external onlyOwner { paused = p; }

    /// ถอนได้เฉพาะเงินส่วนเกิน ไม่แตะรางวัลที่ผู้เล่นค้างรับ
    function withdrawSurplus(uint256 amount) external onlyOwner nonReentrant {
        require(amount <= address(this).balance - reserved, "reserved");
        (bool ok, ) = owner.call{value: amount}("");
        require(ok, "send");
    }

    function vaultFree() external view returns (uint256) { return address(this).balance - reserved; }
}
