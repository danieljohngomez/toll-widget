# Widget Setup Guide

This guide will help you add the Home Screen widget to your TollWidget iOS app.

## What You'll Get

- **Home Screen Widget**: Shows your RFID balance at a glance
- **Tap to Refresh**: Tapping the widget opens the app and refreshes your balance
- **Last Updated Indicator**: Shows when the balance was last updated (e.g., "5m ago")
- **Auto-Refresh**: Widget updates automatically every 15 minutes

## Files Created

The widget implementation consists of these files:

```
TollWidget-iOS/
├── Services/
│   └── SharedBalanceStore.swift       # Shared data storage
├── Widget/
│   ├── TollBalanceWidget.swift        # Main widget configuration
│   ├── BalanceWidgetProvider.swift    # Timeline provider
│   ├── BalanceWidgetView.swift        # Widget UI
│   └── Info.plist                     # Widget extension plist
├── App/
│   └── TollWidgetApp.swift            # Updated with deep link handling
└── ViewModels/
    └── BalanceViewModel.swift         # Updated to save to shared storage
```

## Setup Steps in Xcode

### Step 1: Add Widget Extension Target

1. **Open your project in Xcode**
   ```bash
   cd /Users/xen.daniel/toll-widget/TollWidget-iOS
   open TollWidget.xcodeproj
   ```

2. **Add Widget Extension**
   - In Xcode, go to **File → New → Target**
   - Select **Widget Extension**
   - Click **Next**
   - Configure:
     - **Product Name**: `TollWidgetExtension`
     - **Team**: Select your development team
     - **Include Configuration Intent**: ❌ Uncheck (we don't need it)
   - Click **Finish**
   - When prompted "Activate 'TollWidgetExtension' scheme?", click **Activate**

3. **Delete default files**
   - Xcode will create some default widget files
   - Delete these files (move to trash):
     - `TollWidgetExtension.swift`
     - `TollWidgetExtensionBundle.swift`
     - Keep the `Assets.xcassets` folder

### Step 2: Add Widget Files to Target

1. **Add widget files to the extension target**
   - Select each file in the `Widget/` folder:
     - `TollBalanceWidget.swift`
     - `BalanceWidgetProvider.swift`
     - `BalanceWidgetView.swift`
   - In the **File Inspector** (right panel), under **Target Membership**:
     - ✅ Check `TollWidgetExtension`
     - ❌ Uncheck `TollWidget` (main app)

2. **Add shared files to both targets**
   - Select `Services/SharedBalanceStore.swift`
   - In **Target Membership**:
     - ✅ Check both `TollWidget` (main app) AND `TollWidgetExtension`

3. **Ensure model files are shared**
   - Select `Models/BalanceResponse.swift`
   - In **Target Membership**:
     - ✅ Check both `TollWidget` AND `TollWidgetExtension`

### Step 3: Configure App Groups

App Groups allow the main app and widget to share data.

#### 3a. Enable App Groups Capability

**For Main App:**
1. Select your project in Project Navigator
2. Select the **TollWidget** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **App Groups**
6. Click **+** to add a new group
7. Name it: `group.com.tollwidget.shared` (must match the identifier in `SharedBalanceStore.swift`)

**For Widget Extension:**
1. Select the **TollWidgetExtension** target
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability**
4. Add **App Groups**
5. Select the same group: `group.com.tollwidget.shared`

#### 3b. Update Bundle Identifier (if needed)

If you get errors about App Group identifiers:
1. Your main app bundle ID might be different
2. Update `SharedBalanceStore.swift:6` to match your bundle ID pattern:
   ```swift
   static let appGroupIdentifier = "group.YOUR_BUNDLE_ID.shared"
   ```

### Step 4: Add URL Scheme for Deep Links

The widget uses deep links to trigger refresh when tapped.

1. **Select TollWidget target** (main app)
2. Go to **Info** tab
3. Expand **URL Types**
4. Click **+** to add a new URL Type
5. Configure:
   - **Identifier**: `com.tollwidget.url`
   - **URL Schemes**: `tollwidget`
   - **Role**: Editor

### Step 5: Build and Run

1. **Build the widget extension**
   - Select the **TollWidgetExtension** scheme from the scheme dropdown
   - Press **Cmd + B** to build

2. **Run the main app**
   - Select the **TollWidget** scheme
   - Press **Cmd + R** to run

3. **Add widget to Home Screen**
   - While simulator/device is running, go to Home Screen
   - Long press on empty space
   - Tap **+** in top left corner
   - Search for "RFID Balance" or "TollWidget"
   - Drag the widget to your Home Screen
   - Choose size (Small or Medium)

## Widget Features

### Visual Design

- **Blue gradient background**
- **Large balance display** with currency symbol
- **Account number** shown below balance
- **Last updated indicator** with clock icon
- **Tap anywhere** to refresh

### Update Behavior

The widget updates in these scenarios:

1. **Manual refresh**: Tap the widget → opens app → refreshes balance
2. **Pull-to-refresh**: Refreshing in app updates widget
3. **Auto-refresh**: Widget timeline refreshes every 15 minutes
4. **App foreground**: Opening app triggers refresh

### Widget Sizes

- **Small (2x2)**: Perfect square showing balance
- **Medium (4x2)**: Horizontal rectangle with more space

## Troubleshooting

### Widget shows "No Data"

**Cause**: App hasn't fetched balance yet, or shared storage not configured

**Fix**:
1. Open the main app
2. Pull to refresh
3. Check that App Groups are configured identically in both targets
4. Verify `SharedBalanceStore.swift` is in both target memberships

### Widget doesn't update when tapped

**Cause**: URL scheme not configured or deep link not working

**Fix**:
1. Check URL scheme is added (Step 4)
2. Scheme must be exactly: `tollwidget`
3. Check Xcode console for deep link logs: `🔗 [App] Deep link received`

### Widget shows old balance

**Cause**: Widget timeline hasn't refreshed

**Fix**:
1. Pull to refresh in app (triggers `WidgetCenter.shared.reloadAllTimelines()`)
2. Wait for automatic 15-minute refresh
3. Remove and re-add widget from Home Screen

### Build errors: "Cannot find 'SharedBalanceStore' in scope"

**Cause**: File not added to widget target

**Fix**:
1. Select `SharedBalanceStore.swift`
2. Check **TollWidgetExtension** in Target Membership
3. Clean build folder: **Cmd + Shift + K**
4. Rebuild

### App Groups error: "No profiles for 'com.tollwidget.widget'"

**Cause**: App Group capability not properly configured

**Fix**:
1. Ensure App Groups capability is added to BOTH targets
2. Use the same group identifier in both
3. You may need to update provisioning profiles in Apple Developer portal

## Testing Checklist

- [ ] Widget appears in widget gallery
- [ ] Widget shows balance after app refresh
- [ ] Last updated time is accurate
- [ ] Tapping widget opens app
- [ ] App refreshes when widget is tapped
- [ ] Widget updates after pull-to-refresh
- [ ] Widget works in both small and medium sizes
- [ ] Widget shows "No Data" state properly when no balance available

## How It Works

```
┌─────────────────────────────────────────────────────────┐
│  User Action Flow                                       │
└─────────────────────────────────────────────────────────┘

1. User taps widget
   └─> Widget sends deep link: tollwidget://refresh

2. iOS opens main app with URL
   └─> TollWidgetApp.onOpenURL() catches it

3. App posts notification
   └─> NotificationCenter.post(.widgetRefreshRequested)

4. BalanceView receives notification
   └─> Calls viewModel.refresh()

5. ViewModel fetches balance from server
   └─> Saves to SharedBalanceStore (App Group UserDefaults)

6. Widget timeline reloads
   └─> BalanceWidgetProvider reads from SharedBalanceStore
   └─> Widget UI updates with new balance

┌─────────────────────────────────────────────────────────┐
│  Data Flow                                              │
└─────────────────────────────────────────────────────────┘

Main App                          Widget Extension
   │                                      │
   │  Fetch balance from server           │
   │──────────────────────────>           │
   │                                      │
   │  Save to App Group UserDefaults      │
   │──────────────────────────>           │
   │                          │           │
   │                          └──────────>│
   │                        Shared Storage│
   │                                      │
   │  Reload widget timeline              │
   │──────────────────────────────────────>
   │                                      │
   │                Read from Shared Storage
   │                                      │<──
   │                                      │
   │                           Update Widget UI
   │                                      │
```

## Next Steps

1. **Customize widget appearance**: Edit `BalanceWidgetView.swift`
2. **Add more widget sizes**: Update `.supportedFamilies()` in `TollBalanceWidget.swift`
3. **Change refresh interval**: Update timeline policy in `BalanceWidgetProvider.swift`
4. **Add widget configuration**: Implement widget intents for configurable settings

## Files to Modify

If you want to customize the widget:

- **Appearance**: `Widget/BalanceWidgetView.swift`
- **Refresh behavior**: `Widget/BalanceWidgetProvider.swift`
- **Data storage**: `Services/SharedBalanceStore.swift`
- **Deep link handling**: `App/TollWidgetApp.swift`

---

For more information about widgets, see:
- [Apple WidgetKit Documentation](https://developer.apple.com/documentation/widgetkit)
- [App Groups Documentation](https://developer.apple.com/documentation/bundleresources/entitlements/com_apple_security_application-groups)
