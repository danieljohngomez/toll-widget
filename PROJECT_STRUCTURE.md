# Toll Widget - Project Structure

Complete directory structure of the toll-widget project, including both Go server and iOS app.

## Directory Tree

```
toll-widget/
├── .env                          # Environment variables (credentials)
├── .env.example                  # Example environment configuration
├── .gitignore                    # Git ignore rules
├── go.mod                        # Go module dependencies
├── go.sum                        # Go dependency checksums
├── main.go                       # Go server entry point
├── toll-widget                   # Compiled Go binary
├── README.md                     # Main project documentation
├── SELECTORS.md                  # AutoSweep portal selectors
│
├── internal/                     # Go server internal packages
│   ├── api/                      # REST API layer
│   │   ├── api.go                # Gin handlers and routes
│   │   └── api_test.go           # API tests
│   ├── config/                   # Configuration management
│   │   └── config.go             # Environment variable loading
│   └── scraper/                  # Web scraping logic
│       ├── scraper.go            # ChromeDP browser automation
│       └── scraper_test.go       # Scraper tests
│
└── TollWidget-iOS/               # iOS app (modular, separate client)
    ├── README.md                 # iOS app documentation
    ├── QUICKSTART.md             # iOS setup guide
    ├── ARCHITECTURE.md           # iOS architecture details
    ├── Info.plist.template       # iOS Info.plist template
    ├── .gitignore                # iOS-specific git ignores
    │
    ├── TollWidget-Xcode/         # ✨ Working Xcode project (ready to open!)
    │   ├── TollWidget.xcodeproj  # Xcode project file - open this!
    │   ├── App/                  # Linked Swift files
    │   ├── Models/
    │   ├── Services/
    │   ├── ViewModels/
    │   ├── Views/
    │   └── TollWidget/           # App assets & Info.plist
    │
    └── TollWidget/               # iOS Swift source files
        ├── App/                  # App entry point
        │   ├── TollWidgetApp.swift
        │   └── ContentView.swift
        ├── Models/               # Data models
        │   ├── BalanceResponse.swift
        │   └── AppSettings.swift
        ├── Services/             # Network layer
        │   └── BalanceService.swift
        ├── ViewModels/           # Business logic
        │   └── BalanceViewModel.swift
        └── Views/                # UI components
            ├── BalanceView.swift
            ├── SettingsView.swift
            └── LoadingView.swift
```

## Components

### Go Server (`./`)
- **Purpose**: Backend REST API that scrapes AutoSweep RFID balance
- **Technology**: Go, ChromeDP, Gin
- **Port**: 8080
- **Entry Point**: `main.go`
- **Build**: `go build -o toll-widget .`
- **Run**: `./toll-widget`

### iOS App (`./TollWidget-iOS/`)
- **Purpose**: Native iOS client for viewing balance
- **Technology**: SwiftUI, iOS 15+
- **Entry Point**: `TollWidgetApp.swift`
- **Xcode Project**: `TollWidget-Xcode/TollWidget.xcodeproj` ✨
- **Build**: `open TollWidget-iOS/TollWidget-Xcode/TollWidget.xcodeproj`
- **Connection**: HTTP to Go server

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    toll-widget/                              │
│                                                               │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Go Server                                              │ │
│  │  - Port 8080                                            │ │
│  │  - Scrapes AutoSweep portal                            │ │
│  │  - Exposes REST API                                    │ │
│  └──────────────────────┬─────────────────────────────────┘ │
│                         │                                    │
│                         │ HTTP API                           │
│                         │                                    │
│  ┌──────────────────────▼─────────────────────────────────┐ │
│  │  iOS App (TollWidget-iOS/)                             │ │
│  │  - SwiftUI client                                      │ │
│  │  - Calls /balance endpoint                             │ │
│  │  - Displays balance on iPhone                          │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

## Key Files

### Go Server
- `main.go` - Server startup, initializes browser and API
- `internal/scraper/scraper.go` - Browser automation logic
- `internal/api/api.go` - REST API endpoints
- `internal/config/config.go` - Configuration loading
- `.env` - Credentials and settings

### iOS App
- `App/TollWidgetApp.swift` - App entry point
- `Views/BalanceView.swift` - Main UI screen
- `ViewModels/BalanceViewModel.swift` - State management
- `Services/BalanceService.swift` - HTTP client
- `Models/BalanceResponse.swift` - API data model

## API Contract

### Endpoint
```
GET /balance
```

### Response
```json
{
  "balance": 1281.00,
  "account_number": "2647654",
  "currency": "PHP"
}
```

## Development Workflow

1. **Start Go Server**
   ```bash
   cd toll-widget
   ./toll-widget
   ```

2. **Open iOS App**
   - Open Xcode project
   - Configure server URL in settings
   - Build and run

3. **Test**
   ```bash
   # Test Go server
   go test ./...
   
   # Test API manually
   curl http://localhost:8080/balance
   ```

## Deployment

### Go Server
- Can run on any machine with Go and Chrome/Chromium
- Recommended: Run on local network or cloud server
- Keep credentials secure in `.env`

### iOS App
- Deploy to App Store or TestFlight
- Or install directly via Xcode
- Configure server URL to point to deployed backend

## Security Notes

- Go server maintains browser session (logged in state)
- iOS app uses HTTP (local dev) or HTTPS (production)
- Credentials stored in `.env` (never commit)
- iOS caches balance locally for offline viewing

## Getting Started

1. **Setup Go Server**: See main `README.md`
2. **Setup iOS App**: See `TollWidget-iOS/QUICKSTART.md`
3. **Connect**: Configure iOS app to point to server
4. **Use**: View balance on iPhone with pull-to-refresh

---

For detailed documentation:
- Go Server: `README.md`
- iOS App: `TollWidget-iOS/README.md`
- iOS Setup: `TollWidget-iOS/QUICKSTART.md`
- iOS Architecture: `TollWidget-iOS/ARCHITECTURE.md`
