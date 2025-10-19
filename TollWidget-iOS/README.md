# TollWidget iOS App

A native iOS app to view your AutoSweep RFID balance with pull-to-refresh functionality.

## Features

- **Real-time Balance**: View your current RFID balance
- **Pull-to-Refresh**: Swipe down to update your balance
- **Offline Cache**: View last known balance even when offline
- **Auto-Refresh**: Updates balance when app returns to foreground
- **Configurable Server**: Easy server URL configuration in settings
- **Clean UI**: Modern SwiftUI design with loading states and error handling

## Architecture

This is a **client app** that connects to the **toll-widget Go server**. The two projects are modular and independent:

```
toll-widget/              # Project root
├── (Go server files)     # Backend REST API at :8080
└── TollWidget-iOS/       # iOS app (this directory)
    └── SwiftUI client
```

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Running toll-widget server (see ../README.md)

## Project Structure

```
TollWidget-iOS/
├── TollWidget-Xcode/             # Ready-to-use Xcode project ✨
│   ├── TollWidget.xcodeproj      # Open this in Xcode!
│   ├── App/                      # Linked Swift files
│   ├── Models/
│   ├── Services/
│   ├── ViewModels/
│   └── Views/
│
├── TollWidget/                   # Source Swift files
│   ├── App/
│   │   ├── TollWidgetApp.swift       # App entry point
│   │   └── ContentView.swift         # Root view
│   ├── Models/
│   │   ├── BalanceResponse.swift     # API response model
│   │   └── AppSettings.swift         # User settings (server URL)
│   ├── Services/
│   │   └── BalanceService.swift      # Network layer
│   ├── Views/
│   │   ├── BalanceView.swift         # Main balance display
│   │   ├── SettingsView.swift        # Settings screen
│   │   └── LoadingView.swift         # Loading indicator
│   └── ViewModels/
│       └── BalanceViewModel.swift    # Business logic
│
├── README.md
├── QUICKSTART.md
├── ARCHITECTURE.md
└── Info.plist.template
```

## Setup Instructions

### Option 1: Use Existing Xcode Project (Recommended)

A ready-to-use Xcode project is included in `TollWidget-Xcode/`:

1. **Start the Go server**:
   ```bash
   cd ..
   ./toll-widget
   ```

2. **Open the Xcode project**:
   ```bash
   open TollWidget-Xcode/TollWidget.xcodeproj
   ```

3. **Build and run** (Cmd+R)

The project is already configured with all files and settings!

### Option 2: Create New Project from Source

If you want to create a new Xcode project from scratch:

1. Open Xcode
2. Create New Project → iOS → App
3. Product Name: `TollWidget`
4. Interface: SwiftUI
5. Language: Swift
6. Add the Swift files from `TollWidget/` directory

### 3. Configure (if needed)

If using a new project:
- App/TollWidgetApp.swift
- App/ContentView.swift
- Models/*.swift
- Services/*.swift
- Views/*.swift
- ViewModels/*.swift

### 4. Configure Info.plist

Add the following to your `Info.plist` to allow HTTP connections (for local development):

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

**Note**: For production, configure specific exception domains instead of allowing arbitrary loads.

### 5. Build and Run

1. Select your target device/simulator
2. Press Cmd+R to build and run

## Configuration

### Server URL

**Simulator**: Use `http://localhost:8080` (default)

**Physical Device**:
1. Find your Mac's local IP address:
   ```bash
   ipconfig getifaddr en0
   ```
2. Use `http://YOUR_IP_ADDRESS:8080` (e.g., `http://192.168.1.100:8080`)
3. Update in app: Tap gear icon → Enter server URL → Save

## Usage

### View Balance
- Open the app
- Balance loads automatically
- Shows account number and currency

### Refresh Balance
- Pull down on the screen
- Or return app to foreground (auto-refreshes)

### Change Server URL
1. Tap the gear icon (⚙️) in top right
2. Enter new server URL
3. Tap "Save"

## Features Explained

### Offline Support
The app caches the last successfully fetched balance. If the server is unreachable, you'll still see the cached balance with a timestamp.

### Error Handling
- Network errors show user-friendly messages
- Orange warning banner displays error details
- Can retry by pulling to refresh

### Auto-Refresh
The app automatically refreshes the balance when:
- App launches
- Pull-to-refresh gesture
- App returns to foreground

## Troubleshooting

### "Invalid server URL" error
- Check that server URL starts with `http://` or `https://`
- Verify the toll-widget server is running
- For physical device, use your Mac's IP address, not localhost

### "Network error"
- Ensure your device and Mac are on the same network
- Check that firewall isn't blocking port 8080
- Verify server is running: `curl http://localhost:8080/health`

### Balance not loading
- Check Settings → Server URL is correct
- Restart the toll-widget server
- Check server logs for errors

## Development

### Adding New Features

The app follows MVVM architecture:
- **Models**: Data structures
- **Services**: Network and business logic
- **ViewModels**: State management
- **Views**: UI components

### Testing with Mock Data

You can modify `BalanceService.swift` to return mock data for testing without a server.

## API Endpoints Used

```
GET {serverURL}/balance
Response: {
  "balance": 1281.00,
  "account_number": "2647654",
  "currency": "PHP"
}
```

## License

MIT
