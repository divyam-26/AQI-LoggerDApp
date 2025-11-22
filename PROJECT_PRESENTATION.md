# Decentralized AQI Logger - Project Presentation

---

## Slide 1: Title Slide
**Decentralized Air Quality Index (AQI) Logger**
A Blockchain-Based Solution for Air Quality Monitoring

- Project Type: Decentralized Application (DApp)
- Technology Stack: Solidity, React.js, Ethers.js, Web3
- Blockchain: Ethereum (via MetaMask)

---

## Slide 2: Project Overview

**What is this project?**
- A decentralized application that logs Air Quality Index (AQI) readings on the blockchain
- Allows multiple devices to submit air quality data in a transparent, immutable way
- Frontend interface for users to interact with the smart contract
- Real-time event monitoring for new AQI readings

**Key Features:**
- Smart contract stores AQI data on blockchain
- Random value generation for testing
- Real-time event listening
- Web3 wallet integration (MetaMask)

---

## Slide 3: Architecture Overview

```
┌─────────────────┐
│   React Frontend│
│   (User Interface)│
└────────┬────────┘
         │
         │ Ethers.js / Web3
         │
┌────────▼────────┐
│  MetaMask Wallet│
│  (Transaction Signing)│
└────────┬────────┘
         │
         │ Blockchain Network
         │
┌────────▼────────┐
│  Smart Contract │
│  (AQILogger.sol)│
└─────────────────┘
```

**Technology Stack:**
- **Smart Contract:** Solidity ^0.8.17
- **Frontend:** React.js
- **Blockchain Interaction:** Ethers.js v5.8.0
- **Wallet:** MetaMask Browser Extension

---

## Slide 4: Smart Contract Structure

**File:** `contracts/AQILogger.sol`

**Key Components:**

1. **Storage Structure:**
```solidity
struct Reading {
    bytes32 deviceId;      // Unique device identifier
    uint16 aqi;            // Air Quality Index (0-1000)
    uint256 timestamp;     // Unix timestamp
    bytes32 location;      // Location identifier
}
```

2. **State Variables:**
- `mapping(bytes32 => Reading) public latestReading` - Stores latest reading per device
- `uint256 public totalReadings` - Counter for total readings logged
- `address public owner` - Contract owner address

3. **Main Functions:**
- `logReading()` - Submit new AQI reading
- `getLatest()` - Retrieve latest reading for a device

---

## Slide 5: Smart Contract Code Explanation - Part 1

**Constructor:**
```solidity
constructor() {
    owner = msg.sender;
}
```
- Sets the contract deployer as the owner
- Only runs once during contract deployment

**Modifier:**
```solidity
modifier onlyOwner() {
    require(msg.sender == owner, "owner only");
    _;
}
```
- Restricts functions to contract owner only
- (Currently unused but available for future features)

---

## Slide 6: Smart Contract Code Explanation - Part 2

**logReading() Function:**
```solidity
function logReading(bytes32 deviceId, uint16 aqi, bytes32 location) external {
    require(deviceId != bytes32(0), "invalid deviceId");
    require(aqi <= 1000, "aqi unrealistic");
    
    uint256 ts = block.timestamp;
    totalReadings += 1;
    
    Reading memory r = Reading({
        deviceId: deviceId,
        aqi: aqi,
        timestamp: ts,
        location: location
    });
    
    latestReading[deviceId] = r;
    emit AQIReadingLogged(deviceId, aqi, ts, location, msg.sender, totalReadings);
}
```

**How it works:**
1. Validates inputs (non-zero deviceId, AQI <= 1000)
2. Gets current blockchain timestamp
3. Increments total readings counter
4. Creates Reading struct with provided data
5. Stores reading in mapping (overwrites previous for same device)
6. Emits event for frontend to listen to

---

## Slide 7: Smart Contract Code Explanation - Part 3

**getLatest() Function:**
```solidity
function getLatest(bytes32 deviceId) external view returns (Reading memory) {
    return latestReading[deviceId];
}
```

**How it works:**
- `view` function (read-only, no gas cost)
- Takes device ID as input
- Returns the latest Reading struct for that device
- If device has no readings, returns empty struct with zero values

**Event Declaration:**
```solidity
event AQIReadingLogged(
    bytes32 indexed deviceId,
    uint16 aqi,
    uint256 timestamp,
    bytes32 location,
    address indexed sender,
    uint256 readingId
);
```
- Frontend can listen to this event in real-time
- `indexed` parameters allow filtering by deviceId and sender

---

## Slide 8: Frontend Architecture

**File Structure:**
```
frontend/
├── src/
│   ├── App.js          (Main React component)
│   ├── App.css         (Styling)
│   ├── contractABI.json (Contract interface)
│   └── index.js        (React entry point)
├── package.json        (Dependencies)
└── public/            (Static assets)
```

**Key Dependencies:**
- `react`: ^19.2.0 - UI framework
- `ethers`: ^5.8.0 - Blockchain interaction library
- `react-scripts`: ^5.0.1 - Build tooling

---

## Slide 9: Frontend Code Explanation - State Management

**React Hooks Used:**
```javascript
const [account, setAccount] = useState(null);      // Wallet address
const [contract, setContract] = useState(null);    // Contract instance
const [deviceId, setDeviceId] = useState("dev1");  // Device ID input
const [aqi, setAqi] = useState(120);               // AQI value input
const [location, setLocation] = useState("cityA"); // Location input
const [latest, setLatest] = useState(null);        // Latest reading data
const [events, setEvents] = useState([]);          // Event log array
```

**Why useState?**
- Manages component state (UI updates when state changes)
- Enables reactive user interface
- Stores wallet connection and contract instance

---

## Slide 10: Frontend Code Explanation - Utility Functions

**Data Conversion Functions:**
```javascript
function toBytes32(str) {
    return ethers.utils.formatBytes32String(str);
}

function fromBytes32(bytes) {
    try { return ethers.utils.parseBytes32String(bytes); }
    catch { return bytes; }
}
```

**How they work:**
- Solidity uses `bytes32` for fixed-size strings
- `toBytes32()` converts JavaScript strings to bytes32 format
- `fromBytes32()` converts bytes32 back to readable strings
- Try-catch handles edge cases gracefully

**Example:**
- Input: "dev1" → Output: 0x6465763100000000... (32 bytes)

---

## Slide 11: Frontend Code Explanation - Wallet Connection

**connectWallet() Function:**
```javascript
async function connectWallet() {
    if (!window.ethereum) return alert("Install MetaMask");
    
    const provider = new ethers.providers.Web3Provider(window.ethereum);
    await provider.send("eth_requestAccounts", []);
    const signer = provider.getSigner();
    const acc = await signer.getAddress();
    setAccount(acc);
    
    const c = new ethers.Contract(CONTRACT_ADDRESS, contractABI, signer);
    setContract(c);
    
    c.on("AQIReadingLogged", (dID, aqiVal, ts, loc, sender, id) => {
        setEvents(prev => [{ device: fromBytes32(dID), aqi: aqiVal.toNumber(), 
            time: new Date(ts.toNumber()*1000).toLocaleString(), 
            location: fromBytes32(loc), sender, id: id.toString() }, ...prev]);
    });
}
```

**Step-by-step:**
1. Checks if MetaMask is installed
2. Creates Web3 provider from MetaMask
3. Requests user account access
4. Gets signer (account that can sign transactions)
5. Stores wallet address in state
6. Creates contract instance with ABI
7. Sets up event listener for real-time updates

---

## Slide 12: Frontend Code Explanation - Random Value Generation

**randomizeInputs() Function:**
```javascript
const KNOWN_DEVICES = ["dev1", "dev2", "dev3", "monitorA", "sensorX"];
const KNOWN_LOCATIONS = ["cityA", "cityB", "park", "school", "industrial"];

function randomizeInputs() {
    const randomDevice = 
        KNOWN_DEVICES[Math.floor(Math.random() * KNOWN_DEVICES.length)] + 
        "-" + Math.floor(Math.random() * 100);
    const randomLocation = 
        KNOWN_LOCATIONS[Math.floor(Math.random() * KNOWN_LOCATIONS.length)];
    const randomAqi = Math.floor(Math.random() * 500);
    
    setDeviceId(randomDevice);
    setLocation(randomLocation);
    setAqi(randomAqi);
}
```

**How it works:**
- Selects random device from predefined list + random number
- Selects random location from predefined list
- Generates random AQI value (0-499)
- Updates form inputs with random values
- User can edit or send immediately

---

## Slide 13: Frontend Code Explanation - Sending Reading

**sendReading() Function:**
```javascript
async function sendReading() {
    if (!contract) return alert("Connect wallet first");
    try {
        const tx = await contract.logReading(
            toBytes32(deviceId), 
            Number(aqi), 
            toBytes32(location)
        );
        await tx.wait();
        alert("Transaction mined: " + tx.hash);
        fetchLatest();
    } catch (e) { 
        console.error(e); 
        alert("Tx failed"); 
    }
}
```

**Transaction Flow:**
1. Validates contract is connected
2. Converts inputs to correct format (bytes32)
3. Calls smart contract `logReading()` function
4. Waits for transaction to be mined
5. Shows transaction hash to user
6. Automatically fetches latest reading
7. Error handling for failed transactions

---

## Slide 14: Frontend Code Explanation - Fetching Data

**fetchLatest() Function:**
```javascript
async function fetchLatest() {
    if (!contract) return;
    try {
        const r = await contract.getLatest(toBytes32(deviceId));
        setLatest({ 
            device: fromBytes32(r.deviceId), 
            aqi: r.aqi.toNumber(), 
            time: new Date(r.timestamp.toNumber()*1000).toLocaleString(), 
            location: fromBytes32(r.location) 
        });
    } catch (e) { 
        console.error(e); 
        alert("Read failed"); 
    }
}
```

**How it works:**
- Calls contract's `getLatest()` function (read-only, no gas)
- Converts bytes32 values back to strings
- Converts BigNumber timestamps to JavaScript Date
- Formats data for display
- Updates UI state with latest reading

---

## Slide 15: User Interface Components

**Main UI Sections:**

1. **Wallet Connection Section:**
   - Button to connect MetaMask
   - Shows connected wallet address when connected

2. **Send Reading Form:**
   - Device ID input field
   - AQI number input field
   - Location input field
   - "Send" button (submits transaction)
   - "Get Latest" button (reads data)
   - "Randomize" button (fills random values)

3. **Display Section:**
   - Latest reading display (device, AQI, location, time)
   - Live events feed (scrollable list)
   - Auto-updates when new readings are logged

---

## Slide 16: How Everything Works Together - Flow Diagram

```
User Action → Frontend (React) → MetaMask → Blockchain → Smart Contract
                                                              ↓
User sees result ← Frontend (React) ← Event emitted ← Reading stored
```

**Complete Flow Example:**
1. User clicks "Connect MetaMask" → Wallet connects → Contract instance created
2. User clicks "Randomize" → Form fills with random values
3. User clicks "Send" → MetaMask popup appears → User approves transaction
4. Transaction sent to blockchain → Miners process it
5. Smart contract stores reading → Event emitted
6. Frontend event listener catches event → UI updates automatically
7. User sees new reading in events list and latest reading display

---

## Slide 17: Key Features & Benefits

**Features:**
✅ Decentralized storage (data on blockchain, immutable)
✅ Real-time event monitoring
✅ Random value generation for testing
✅ User-friendly React interface
✅ MetaMask wallet integration
✅ Gas-efficient read operations

**Benefits:**
- Transparency: All readings are publicly verifiable
- Immutability: Data cannot be tampered with
- Decentralization: No single point of failure
- Trust: No need for centralized authority
- Real-time: Instant updates via events

---

## Slide 18: Technical Specifications

**Smart Contract:**
- Solidity Version: ^0.8.17
- Network: Ethereum (or any EVM-compatible chain)
- Gas Optimization: Uses view functions for reads
- Data Types: bytes32, uint16, uint256, address

**Frontend:**
- Framework: React 19.2.0
- Library: Ethers.js 5.8.0
- Build Tool: Create React App
- Browser Support: Chrome, Firefox, Edge (with MetaMask)

**Contract Functions:**
- `logReading()` - Write function (costs gas)
- `getLatest()` - View function (free, no gas)

---

## Slide 19: Use Cases

**Potential Applications:**

1. **Environmental Monitoring:**
   - Track air quality across multiple locations
   - Public transparency for air quality data

2. **IoT Device Integration:**
   - Connect physical air quality sensors
   - Automated logging from sensor networks

3. **Research & Analytics:**
   - Historical air quality data analysis
   - Trend tracking over time

4. **Regulatory Compliance:**
   - Immutable records for environmental reporting
   - Audit trail for compliance verification

5. **Citizen Science:**
   - Community-driven air quality monitoring
   - Crowdsourced environmental data

---

## Slide 20: Screenshot Guide

**Screenshots to Take:**

1. **Project Structure:**
   - File explorer showing contracts/, frontend/, artifacts/ folders

2. **Smart Contract Code:**
   - Remix IDE showing AQILogger.sol
   - Compilation successful

3. **Contract Deployment:**
   - Remix deploy panel with deployed contract address
   - Contract functions visible

4. **Frontend Application:**
   - Browser showing React app (localhost:3000)
   - Before wallet connection

5. **MetaMask Connection:**
   - MetaMask popup requesting connection
   - Connected wallet address displayed

6. **Randomize Feature:**
   - Form with random values filled
   - Randomize button visible

7. **Transaction Submission:**
   - MetaMask transaction confirmation popup
   - Transaction hash displayed

8. **Live Events:**
   - Events list showing multiple readings
   - Latest reading displayed

9. **Contract Interaction:**
   - Remix showing contract function calls
   - Return values visible

10. **Complete Flow:**
    - Full UI with connected wallet, form filled, events showing

---

## Slide 21: Code Highlights - Security Features

**Input Validation:**
```solidity
require(deviceId != bytes32(0), "invalid deviceId");
require(aqi <= 1000, "aqi unrealistic");
```
- Prevents invalid data from being stored
- AQI cap at 1000 (realistic maximum)

**Access Control:**
- Owner-only modifier ready for admin functions
- Public functions for reading data
- Only write functions cost gas

**Error Handling (Frontend):**
- Try-catch blocks for all contract calls
- User-friendly error messages
- Graceful fallbacks for edge cases

---

## Slide 22: Testing & Development

**Development Workflow:**

1. **Smart Contract Development:**
   - Write Solidity code in Remix IDE
   - Compile with Solidity compiler
   - Test on Remix VM or test network

2. **Frontend Development:**
   ```bash
   cd frontend
   npm install
   npm start
   ```
   - Runs on http://localhost:3000
   - Hot reload for code changes

3. **Integration:**
   - Deploy contract to testnet (Sepolia, Goerli)
   - Update CONTRACT_ADDRESS in App.js
   - Connect with MetaMask test account

4. **Testing:**
   - Use randomize button for quick testing
   - Monitor events in real-time
   - Verify data on blockchain explorer

---

## Slide 23: Deployment Process

**Smart Contract Deployment:**
1. Compile contract in Remix
2. Select network (testnet/mainnet)
3. Deploy via MetaMask
4. Copy deployed contract address
5. Verify contract on Etherscan (optional)

**Frontend Deployment:**
```bash
cd frontend
npm run build
```
- Builds optimized production bundle
- Deploy to Vercel, Netlify, or any static host
- Update CONTRACT_ADDRESS in production build

**Configuration:**
- Update `CONTRACT_ADDRESS` constant in App.js
- Ensure contract ABI matches deployed contract
- Test all functions after deployment

---

## Slide 24: Future Enhancements

**Potential Improvements:**

1. **Smart Contract:**
   - Historical data storage (arrays instead of just latest)
   - Multiple reading retrieval functions
   - Device registration system
   - Data aggregation functions

2. **Frontend:**
   - Data visualization (charts, graphs)
   - Historical data viewing
   - Multiple device monitoring
   - Export data functionality
   - Mobile responsive design

3. **Features:**
   - User authentication
   - Device management dashboard
   - API integration with real sensors
   - Alerts for high AQI values
   - Geographic mapping

---

## Slide 25: Lessons Learned

**Key Takeaways:**

1. **Blockchain Integration:**
   - Understanding gas costs and optimization
   - Event-driven architecture for real-time updates
   - Bytes32 encoding/decoding challenges

2. **Web3 Development:**
   - MetaMask wallet integration patterns
   - Async/await for blockchain transactions
   - Error handling in Web3 applications

3. **User Experience:**
   - Random value generation improves testing workflow
   - Real-time events enhance user engagement
   - Clear feedback for transaction status

4. **Solidity Best Practices:**
   - Input validation
   - Event emission for logging
   - Gas-efficient data structures

---

## Slide 26: Conclusion

**Project Summary:**
- Successfully implemented decentralized AQI logging system
- Smart contract stores air quality data immutably
- React frontend provides intuitive user interface
- Real-time event monitoring enhances user experience
- Random value generation simplifies testing

**Technologies Demonstrated:**
- Solidity smart contract development
- React.js frontend development
- Ethers.js blockchain interaction
- Web3 wallet integration
- Event-driven architecture

**Impact:**
- Demonstrates blockchain's utility for environmental data
- Provides foundation for IoT sensor integration
- Showcases full-stack Web3 development skills

---

## Slide 27: Questions & Discussion

**Contact & Resources:**
- Project Repository: [Your GitHub Link]
- Smart Contract Address: [Your Deployed Address]
- Documentation: See project README

**Thank You!**
Questions?

---

## Appendix: Important Code Snippets

**Contract ABI (contractABI.json):**
- Contains function signatures and event definitions
- Required for frontend to interact with contract
- Generated automatically from Solidity compilation

**Contract Address:**
```javascript
const CONTRACT_ADDRESS = "0xd9145CCE52D386f254917e481eB44e9943F39138";
```
- Must be updated after each deployment
- Different for each network (testnet vs mainnet)

