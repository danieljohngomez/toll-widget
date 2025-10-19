# Debugging Guide - How to See Console Logs in Xcode

## Problem: Can't See Print Statements

If you only see system logs like:
```
load_eligibility_plist: Failed to open...
```

But NOT your app's logs like:
```
🔄 [BalanceView] Pull-to-refresh triggered
```

## Solution 1: Filter Console Output

### Step 1: Open Debug Console
- Press `Cmd + Shift + Y` to show debug area
- Look at the bottom section of Xcode

### Step 2: Filter Logs
In the debug console search bar (bottom right), you can filter by:

**Option A: Filter by emoji**
```
🔄
```
Type the emoji to see only pull-to-refresh logs

**Option B: Filter by tag**
```
BalanceView
```
or
```
BalanceService
```
or
```
BalanceViewModel
```

**Option C: Filter out system logs**
Click the filter dropdown (looks like a funnel icon) and select:
- ☑ "Show only this process"

### Step 3: Clear Console
- Click the trash icon (🗑️) in the debug console to clear old logs
- Then trigger pull-to-refresh again

## Solution 2: Use OSLog Instead of Print

For better logging, we can use OSLog which shows up more reliably.

### Update Logging to Use OSLog

Instead of `print()`, use:
```swift
import os

let logger = Logger(subsystem: "com.tollwidget.app", category: "network")
logger.info("🔄 Pull-to-refresh triggered")
```

## Solution 3: Check Console App

If Xcode console doesn't work:

### Step 1: Open Console.app
- Press `Cmd + Space` and type "Console"
- Open the Console app

### Step 2: Filter
- In the search bar, type: `TollWidget`
- Or filter by: `subsystem:com.tollwidget.app`

### Step 3: Run Your App
- Run from Xcode
- Watch Console.app for logs

## Quick Test: Add a Simple Log

Add this to see if ANY logs work:

In `BalanceView.swift`, add to the `body` var:
```swift
var body: some View {
    let _ = print("======== BALANCEVIEW RENDERING ========")
    NavigationView {
        // ... rest of code
```

If you see `======== BALANCEVIEW RENDERING ========` in console, your logs ARE working, just might need filtering.

## Xcode Console Controls

```
┌─────────────────────────────────────────────────────────┐
│  [All Output ▼]  [🗑️]  [⊙]  [Search: _____________]  │
│                                                         │
│  Your logs appear here                                 │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

**Icons:**
- `[All Output ▼]` - Filter dropdown (select "TollWidget" or "All Output")
- `[🗑️]` - Clear console
- `[⊙]` - Continue/Stop capturing logs
- `[Search]` - Filter text

## Common Filters

| Filter | Shows |
|--------|-------|
| `🔄` | Pull-to-refresh logs |
| `🔵` | ViewModel logs |
| `🌐` | Network service logs |
| `✅` | Success logs |
| `❌` | Error logs |
| `BalanceView` | All BalanceView logs |
| `BalanceService` | All network logs |

## Still No Logs?

### Check Build Configuration
1. In Xcode, go to Product → Scheme → Edit Scheme
2. Select "Run" on the left
3. Check the "Info" tab
4. Make sure "Build Configuration" is set to "Debug" (not "Release")

### Check if Running on Device vs Simulator
- Simulator logs show up immediately
- Physical device logs might need USB debugging enabled

### Restart Xcode
Sometimes Xcode's console gets stuck:
1. Stop the app
2. Quit Xcode (`Cmd + Q`)
3. Reopen Xcode
4. Clean build folder (`Cmd + Shift + K`)
5. Build and run again

## Alternative: Use Breakpoints

If logs still don't work, use breakpoints:

1. Click line number to add breakpoint (blue arrow appears)
2. Run app
3. When code hits breakpoint, execution pauses
4. Check variables in debug area
5. Press Continue (▶️) to resume

## Test This Right Now

1. Open Xcode
2. Clear console (trash icon)
3. Look at the filter dropdown - set to "All Output"
4. Run the app
5. Pull down to refresh
6. Type `🔄` in the search box
7. You should see: `🔄 [BalanceView] Pull-to-refresh triggered`

If you still don't see logs, try Console.app instead!
