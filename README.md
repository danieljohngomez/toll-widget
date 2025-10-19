# Toll Widget

A cross-platform solution for tracking AutoSweep RFID balance with iOS widgets and CarPlay support.

<p align="center">
  <img src="screenshots/home-widgets.png" alt="Home Screen Widgets" width="300">
  <img src="screenshots/app-main.png" alt="Main App" width="300">
</p>

## Features

- 🚗 **Go Backend**: Web scraper for AutoSweep RFID portal
- 📱 **iOS App**: Native SwiftUI app with pull-to-refresh
- 🏠 **Home Screen Widgets**: Small and medium widgets for quick balance viewing
- 🚙 **CarPlay Support**: Accessory widgets for your car dashboard
- 🌓 **Dark Mode**: Adaptive UI for light and dark appearances
- 💾 **Smart Caching**: Account alias cached for faster subsequent requests
- ✅ **TDD**: Comprehensive test coverage

## Projects

- 📡 **[Go Server](.)** - REST API server (this directory)
- 📱 **[iOS App](./TollWidget-iOS/)** - Native iOS app with widgets

## Prerequisites

### Backend (Go)
- Go 1.21+
- Valid AutoSweep RFID account credentials

### iOS
- Xcode 15.0+
- iOS 16.0+ (iOS 17+ for containerBackground API)
- macOS for development

## Quick Start

### 1. Backend Setup

```bash
# Clone the repository
git clone https://github.com/danieljohngomez/toll-widget.git
cd toll-widget

# Copy environment template
cp .env.example .env

# Edit .env with your credentials
nano .env

# Build and run
go build -o toll-widget .
./toll-widget
```

Server runs on `http://localhost:8080`

### 2. iOS App Setup

See [TollWidget-iOS/QUICKSTART.md](TollWidget-iOS/QUICKSTART.md) for detailed setup.

Quick steps:
1. Open `TollWidget-iOS/TollWidget.xcodeproj` in Xcode
2. Update bundle identifiers in project settings
3. Configure App Groups in Capabilities
4. Update server URL in app Settings
5. Build and run (⌘R)

## API Reference

### `GET /health`
Health check endpoint

**Response:**
```json
{
  "status": "ok"
}
```

### `GET /balance`
Get current RFID balance with account alias

**Response:**
```json
{
  "balance": 1281.00,
  "account_number": "2647654",
  "currency": "PHP",
  "alias": "civic"
}
```

**Error Response (500):**
```json
{
  "error": "error description"
}
```

## Testing

Run all tests:
```bash
go test ./... -v
```

Run specific package tests:
```bash
go test ./internal/scraper/... -v
go test ./internal/api/... -v
```

## Widget Features

### Home Screen Widgets
- **Small Widget**: Compact balance display with alias
- **Medium Widget**: Balance, alias, and account number
- **Tap to Refresh**: Opens app to refresh balance
- **Dark Mode Support**: Adapts to system appearance

### CarPlay & Lock Screen Widgets (iOS 16+)
- **Circular**: Compact circular display
- **Rectangular**: Horizontal balance display
- **Inline**: Text-only format
- **Always Black Background**: Optimized for car dashboards

## Smart Caching

The backend intelligently caches account aliases:
- **First Request**: Extracts alias from AutoSweep website
- **Cached**: Stored in `alias_cache.json` (gitignored)
- **Subsequent Requests**: Uses cached alias instantly
- **Persistent**: Survives server restarts

## Architecture

```
toll-widget/
├── main.go                 # Go server entry point
├── internal/
│   ├── api/               # REST API handlers
│   ├── config/            # Configuration management
│   └── scraper/           # AutoSweep web scraper
└── TollWidget-iOS/        # iOS app and widgets
    ├── App/               # Main app
    ├── Models/            # Data models
    ├── Services/          # Business logic & caching
    ├── ViewModels/        # MVVM view models
    ├── Views/             # SwiftUI views
    └── TollWidgetExtension/ # Widget extension
```

## Development

This project follows TDD (Test-Driven Development) principles:

1. Write failing tests first
2. Implement minimal code to pass tests
3. Refactor while keeping tests green
4. Separate structural changes from behavioral changes

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `AUTOSWEEP_EMAIL` | Your AutoSweep account email | Required |
| `AUTOSWEEP_PASSWORD` | Your AutoSweep account password | Required |
| `AUTOSWEEP_ACCOUNT_NUMBER` | RFID account number to check | Required |
| `HEADLESS` | Run browser in headless mode (true/false) | false |
| `PORT` | API server port | 8080 |

## How It Works

### Initialization (on server startup)
1. The scraper initializes a ChromeDP browser instance
2. Navigates to the AutoSweep customer portal
3. Logs in using your credentials
4. Waits for the dashboard to load
5. Maintains the logged-in browser session

### API Request Flow (GET /balance)
1. Searches for the specified account number in the already-loaded dashboard
2. Clicks the "Check Balance" button for that account
3. Waits for the SweetAlert popup to appear
4. Extracts the balance from the popup title
5. Closes the popup (ready for next request)
6. Parses the balance (removes commas, converts to float)
7. Returns the balance as JSON

### Performance
- **Server startup**: ~15-20 seconds (one-time browser initialization and login)
- **API response time**: ~3-4 seconds per request (using persistent browser session)
- The browser session is maintained throughout the server's lifetime
- Subsequent requests reuse the logged-in session for fast responses
- Run in headless mode for production (HEADLESS=true)

## Security Notes

- Store credentials securely in `.env` file
- Never commit `.env` to version control
- Consider using secret management for production deployments
- The scraper runs in headless mode by default for security

## License

MIT
