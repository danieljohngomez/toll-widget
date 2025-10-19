# Widget Quick Start

**Goal**: Add a Home Screen widget that shows your RFID balance with tap-to-refresh.

## What's Been Created

All widget code is ready in the `Widget/` folder. You just need to configure it in Xcode.

## 5-Minute Setup

### 1. Add Widget Extension in Xcode

```
File → New → Target → Widget Extension
Name: TollWidgetExtension
Include Configuration Intent: ❌ Uncheck
Click Finish → Activate
```

Delete the default files Xcode creates (keep Assets folder):
- ❌ `TollWidgetExtension.swift`
- ❌ `TollWidgetExtensionBundle.swift`

### 2. Add Files to Widget Target

**Widget-only files** (right-click → Target Membership):
- `Widget/TollBalanceWidget.swift` → ✅ TollWidgetExtension only
- `Widget/BalanceWidgetProvider.swift` → ✅ TollWidgetExtension only
- `Widget/BalanceWidgetView.swift` → ✅ TollWidgetExtension only

**Shared files** (both targets):
- `Services/SharedBalanceStore.swift` → ✅ Both targets
- `Models/BalanceResponse.swift` → ✅ Both targets

### 3. Enable App Groups

**Main App (TollWidget target)**:
```
Signing & Capabilities → + Capability → App Groups
Add group: group.com.tollwidget.shared
```

**Widget Extension (TollWidgetExtension target)**:
```
Signing & Capabilities → + Capability → App Groups
Select: group.com.tollwidget.shared (same as above)
```

### 4. Add URL Scheme

**Main App (TollWidget target)**:
```
Info tab → URL Types → +
  Identifier: com.tollwidget.url
  URL Schemes: tollwidget
  Role: Editor
```

### 5. Build & Run

```
Scheme: TollWidgetExtension → Cmd + B (build)
Scheme: TollWidget → Cmd + R (run app)
```

On simulator/device:
```
Home Screen → Long press → + → Search "RFID" → Add widget
```

## Widget Features

✅ Shows balance, account number, currency
✅ Last updated timestamp ("5m ago")
✅ Tap widget → opens app → refreshes balance
✅ Auto-refreshes every 15 minutes
✅ Small (2x2) and Medium (4x2) sizes
✅ Beautiful blue gradient design

## Troubleshooting

**Widget shows "No Data"**
→ Open app, pull to refresh

**Tapping widget doesn't work**
→ Check URL scheme is exactly `tollwidget`

**Build error: Cannot find SharedBalanceStore**
→ Add `SharedBalanceStore.swift` to both targets

**App Groups error**
→ Ensure same group ID in both targets: `group.com.tollwidget.shared`

## How It Works

```
Tap Widget
  ↓
Deep Link: tollwidget://refresh
  ↓
App Opens & Refreshes
  ↓
Saves to App Group UserDefaults
  ↓
Widget Reads & Updates
```

## Full Documentation

See `WIDGET_SETUP.md` for complete details, architecture diagrams, and customization guide.

---

**Ready to use!** Follow steps 1-5 above and your widget will be working in 5 minutes.
