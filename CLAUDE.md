# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

BitChat is a decentralized peer-to-peer messaging iOS/macOS app that works over Bluetooth mesh networks without internet connectivity. It implements the Noise Protocol Framework for end-to-end encryption and supports both public local chat and private messaging.

## Build Commands

### iOS Development
```bash
# Generate Xcode project (requires XcodeGen)
xcodegen generate

# Build iOS app
xcodebuild -project bitchat.xcodeproj -scheme "bitchat (iOS)" -configuration Debug build

# Run tests
xcodebuild -project bitchat.xcodeproj -scheme "bitchat (iOS)" test
```

### macOS Development
```bash
# Quick build and run on macOS (using Justfile)
just run

# Build macOS app only
just build

# Clean and restore for iOS development
just clean
```

### Swift Package Manager
```bash
# Build with SPM
swift build

# Run tests with SPM
swift test
```

## Architecture

### Protocol Stack
The app implements a four-layer protocol stack:
1. **Application Layer**: User messages, commands, and UI (`ChatViewModel`, `ContentView`)
2. **Session Layer**: Message framing, routing, fragmentation (`BitchatProtocol`, `Packets`)
3. **Encryption Layer**: Noise Protocol XX pattern (`NoiseProtocol`, `NoiseSession`)
4. **Transport Layer**: BLE and Nostr relay support (`BLEService`, `NostrTransport`)

### Key Components

**Identity & Security**
- `SecureIdentityStateManager`: Manages cryptographic keys and peer trust relationships
- `NoiseHandshakeCoordinator`: Orchestrates Noise Protocol handshakes
- `VerificationService`: Handles peer identity verification
- Uses Curve25519 for Noise static keys and Ed25519 for signing

**Networking**
- `UnifiedPeerService`: Central coordination of all peer connections
- `BLEService`: Bluetooth Low Energy mesh networking implementation
- `NostrRelayManager`: WebSocket-based Nostr relay connections
- `MessageRouter`: Routes messages between local and remote peers

**Protocols**
- `BitchatProtocol`: Core binary protocol with compact packet format
- `LocationChannel`: Geohash-based location channels for local discovery
- `BinaryProtocol`: Binary encoding/decoding utilities with padding

**Chat Features**
- `ChatViewModel`: Main chat interface state management
- `CommandProcessor`: IRC-style command handling (/msg, /join, etc.)
- `PrivateChatManager`: End-to-end encrypted private messaging

## Testing

The test suite includes unit tests, integration tests, and end-to-end tests. Tests are located in `bitchatTests/` with the following structure:
- `Protocol/`: Binary protocol encoding/decoding tests
- `Noise/`: Noise Protocol implementation tests
- `EndToEnd/`: Full message flow tests
- `Mocks/`: Mock implementations for testing

Run a specific test:
```bash
xcodebuild -project bitchat.xcodeproj -scheme "bitchat (iOS)" \
  -only-testing:bitchatTests_iOS/NoiseProtocolTests test
```

## Important Considerations

- **Physical Device Required**: Bluetooth functionality requires testing on physical iOS/macOS devices
- **Background Modes**: The app uses bluetooth-central and bluetooth-peripheral background modes
- **Keychain Storage**: Cryptographic keys are stored in the iOS/macOS Keychain
- **Message Size Limits**: BLE packets are fragmented if larger than MTU (typically 185 bytes)
- **TTL Routing**: Messages have a maximum TTL of 7 hops through the mesh network
- **Emergency Wipe**: Triple-tap logo triggers complete data deletion

## Dependencies

- **P256K** (swift-secp256k1): Schnorr signatures and secp256k1 operations for Nostr integration
- Built-in frameworks: CryptoKit, CoreBluetooth, SwiftUI, Combine

## Code Patterns

- Uses SwiftUI and Combine for reactive UI
- Async/await for asynchronous operations
- Protocol-oriented design with clear separation of concerns
- Comprehensive error handling with typed errors
- Secure logging that redacts sensitive information