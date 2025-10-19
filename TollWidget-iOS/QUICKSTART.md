# Quick Start Guide - TollWidget iOS App

## Step-by-Step Setup

### 1. Create Xcode Project

1. Open Xcode
2. File → New → Project
3. Choose **iOS** → **App**
4. Configure your project:
   - Product Name: `TollWidget`
   - Team: Your team
   - Organization Identifier: `com.yourname` (or your preference)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: None
   - Uncheck "Include Tests"
5. Choose location and create

### 2. Delete Default Files

Delete these auto-generated files from Xcode:
- `ContentView.swift` (in root)
- `TollWidgetApp.swift` (in root)

### 3. Add Project Files

1. In Finder, navigate to `toll-widget/TollWidget-iOS/TollWidget/` directory
2. Drag the following folders into your Xcode project:
   - `App/`
   - `Models/`
   - `Services/`
   - `Views/`
   - `ViewModels/`

3. When prompted, select:
   - ✅ Copy items if needed
   - ✅ Create groups
   - ✅ Add to targets: TollWidget

### 4. Configure Info.plist

1. In Xcode, select your project in the navigator
2. Select the TollWidget target
3. Go to the "Info" tab
4. Right-click in the list → "Add Row"
5. Add key: `App Transport Security Settings`
6. Expand it, click the "+" and add:
   - Key: `Allow Arbitrary Loads`
   - Type: Boolean
   - Value: YES

### 5. Test the Setup

1. Make sure the Go server is running:
   ```bash
   cd ../toll-widget
   ./toll-widget
   ```

2. In Xcode, select a simulator (iPhone 15 Pro recommended)

3. Press **Cmd+R** to build and run

### 6. First Run

- App should show "Loading balance..."
- After 3-4 seconds, your balance appears
- Pull down to refresh
- Tap gear icon to configure server URL

## Testing on Physical iPhone

### Find Your Mac's IP Address

```bash
ipconfig getifaddr en0
# Example output: 192.168.1.100
```

### Update Server URL in App

1. Tap the gear icon ⚙️
2. Change server URL to: `http://192.168.1.100:8080` (use your actual IP)
3. Tap "Save"
4. Pull down to refresh

### Troubleshooting

**Can't connect to server on iPhone:**
- Make sure iPhone and Mac are on the same WiFi network
- Check firewall isn't blocking port 8080
- Try accessing `http://YOUR_IP:8080/health` in Safari on your iPhone

## Project Structure in Xcode

Your Xcode navigator should look like this:

```
TollWidget
├── App
│   ├── TollWidgetApp.swift
│   └── ContentView.swift
├── Models
│   ├── BalanceResponse.swift
│   └── AppSettings.swift
├── Services
│   └── BalanceService.swift
├── Views
│   ├── BalanceView.swift
│   ├── SettingsView.swift
│   └── LoadingView.swift
├── ViewModels
│   └── BalanceViewModel.swift
└── Assets.xcassets
```

## Customization

### Change App Name
1. Select project → General tab
2. Change "Display Name"

### Change App Icon
1. Assets.xcassets → AppIcon
2. Drag images (1024x1024 recommended)

### Change Color Scheme
Edit colors in `BalanceView.swift` and other view files

## Next Steps

- Read the full README.md for detailed documentation
- Explore the code to understand the architecture
- Customize the UI to your preference
- Add additional features as needed

Enjoy your TollWidget app! 🚗
