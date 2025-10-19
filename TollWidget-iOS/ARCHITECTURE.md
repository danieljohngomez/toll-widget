# TollWidget iOS - Architecture Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         User's iPhone                        │
│                                                               │
│  ┌────────────────────────────────────────────────────────┐ │
│  │              TollWidget iOS App (SwiftUI)              │ │
│  │                                                         │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐ │ │
│  │  │ BalanceView  │  │SettingsView │  │ LoadingView │ │ │
│  │  └──────┬───────┘  └──────────────┘  └─────────────┘ │ │
│  │         │                                              │ │
│  │         ▼                                              │ │
│  │  ┌──────────────────┐                                 │ │
│  │  │ BalanceViewModel │◄──────────┐                    │ │
│  │  └────────┬─────────┘            │                    │ │
│  │           │                      │                    │ │
│  │           ▼                      │                    │ │
│  │  ┌──────────────────┐   ┌───────┴──────┐            │ │
│  │  │ BalanceService   │   │ AppSettings  │            │ │
│  │  └────────┬─────────┘   └──────────────┘            │ │
│  └───────────┼──────────────────────────────────────────┘ │
│              │ HTTP GET /balance                           │
└──────────────┼─────────────────────────────────────────────┘
               │
               │ WiFi / Cellular
               │
               ▼
┌──────────────────────────────────────────────────────────────┐
│                      User's Mac / Server                      │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │         toll-widget Go Server (:8080)                   │ │
│  │                                                          │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │ │
│  │  │  API Handler │  │   Scraper    │  │   ChromeDP   │ │ │
│  │  │     (Gin)    │─►│   Service    │─►│   Browser    │ │ │
│  │  └──────────────┘  └──────────────┘  └──────┬───────┘ │ │
│  └────────────────────────────────────────────────┼────────┘ │
└────────────────────────────────────────────────────┼──────────┘
                                                     │
                                                     │ Internet
                                                     │
                                                     ▼
                                    ┌──────────────────────────┐
                                    │  AutoSweep RFID Portal   │
                                    │  autosweeprfidapps.com   │
                                    └──────────────────────────┘
```

## iOS App Architecture (MVVM)

### Layers

```
┌─────────────────────────────────────────────────────────────┐
│                        VIEWS LAYER                           │
│  SwiftUI components - User interface and interactions        │
│                                                               │
│  • BalanceView     - Main balance display + pull-to-refresh │
│  • SettingsView    - Configure server URL                   │
│  • LoadingView     - Loading spinner                        │
│  • ContentView     - Root view wrapper                      │
└────────────────────────┬────────────────────────────────────┘
                         │ @Published properties
                         │ User actions
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                     VIEW MODELS LAYER                        │
│  Business logic and state management                         │
│                                                               │
│  • BalanceViewModel                                          │
│    - @Published balance, isLoading, errorMessage            │
│    - fetchBalance(), refresh()                              │
│    - Local caching logic                                    │
└────────────────────────┬────────────────────────────────────┘
                         │ async/await calls
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                      SERVICES LAYER                          │
│  Network communication and API calls                         │
│                                                               │
│  • BalanceService                                            │
│    - fetchBalance(serverURL) → BalanceResponse              │
│    - Error handling                                         │
│    - URLSession + async/await                               │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP requests
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                       MODELS LAYER                           │
│  Data structures and settings                                │
│                                                               │
│  • BalanceResponse    - Codable API response                │
│  • AppSettings        - ObservableObject for server URL     │
│  • CachedBalance      - Codable cache structure             │
└─────────────────────────────────────────────────────────────┘
```

## Data Flow

### 1. App Launch Flow
```
User opens app
    ↓
TollWidgetApp initializes
    ↓
AppSettings loads from UserDefaults (server URL)
    ↓
ContentView renders
    ↓
BalanceView appears
    ↓
BalanceViewModel.init() loads cached balance
    ↓
.task { } triggers fetchBalance()
    ↓
BalanceService makes HTTP request
    ↓
Response decoded to BalanceResponse
    ↓
ViewModel updates @Published properties
    ↓
View automatically re-renders with new data
```

### 2. Pull-to-Refresh Flow
```
User pulls down on screen
    ↓
SwiftUI .refreshable triggered
    ↓
ViewModel.refresh() called
    ↓
isLoading = true
    ↓
BalanceService.fetchBalance()
    ↓
Success: Update balance, cache it, set lastUpdated
    OR
Error: Set errorMessage
    ↓
isLoading = false
    ↓
View updates automatically
```

### 3. Settings Change Flow
```
User taps gear icon
    ↓
SettingsView presented as sheet
    ↓
User edits server URL
    ↓
Tap "Save"
    ↓
AppSettings.serverURL = newURL
    ↓
UserDefaults.set() persists value
    ↓
Sheet dismissed
    ↓
User pulls to refresh
    ↓
New URL used for API call
```

## Key Technologies

### SwiftUI
- Declarative UI framework
- Automatic view updates via @Published
- Pull-to-refresh with .refreshable
- Navigation and sheets

### Combine
- @Published property wrappers
- ObservableObject protocol
- Automatic view updates

### Async/Await
- Modern Swift concurrency
- Clean async API calls
- Error propagation with try/await

### UserDefaults
- Server URL persistence
- Balance caching
- Simple key-value storage

## State Management

```swift
// BalanceViewModel manages all app state
@Published var balance: Double?           // Current balance
@Published var accountNumber: String?     // Account ID
@Published var currency: String           // Currency code
@Published var isLoading: Bool            // Loading state
@Published var errorMessage: String?      // Error to display
@Published var lastUpdated: Date?         // Timestamp
```

## Error Handling

```
Network request fails
    ↓
NetworkError thrown
    ↓
Caught in ViewModel
    ↓
errorMessage set to user-friendly text
    ↓
View displays orange error banner
    ↓
User can retry by pulling down
```

## Caching Strategy

1. **On successful fetch**: Save to UserDefaults
2. **On app launch**: Load cached data immediately
3. **Display**: Show cached data while fetching new
4. **Offline**: Display last known balance with timestamp

## Security Considerations

### Development
- HTTP allowed via NSAppTransportSecurity
- Local network only (localhost or LAN IP)

### Production (Future)
- Use HTTPS with valid certificate
- Configure ATS with specific domains
- Never hardcode credentials in app

## Future Enhancements

Possible additions:
- Multiple account support
- Transaction history
- Widget for home screen
- Push notifications for low balance
- Biometric authentication
- Dark mode support
- iPad layout optimization
