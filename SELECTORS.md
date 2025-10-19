# AutoSweep RFID Portal - Discovered Selectors

## Login Page
- **URL**: `https://autosweeprfidapps.com/customerportal/`
- **Email Field**: `input[name="email"]`
- **Password Field**: `input[name="password"]`
- **Login Button**: `#btnlogin` or `button[type="submit"]`

## Dashboard / Accounts List
After successful login, redirects to dashboard showing all RFID accounts.

### Account Table
- **Account Number Column**: First column in table
- **Alias Column**: Second column
- **Plate Number Column**: Third column
- **Action Buttons**: Multiple buttons per row
  - **Check Balance Button**: `button.btn-outline-success` (first button, title="Check Balance")
  - **View Info Button**: `button.btn-outline-info` (second button, title="View Info")
  - **Update Alias Button**: `button.btn-outline-warning` (third button, title="Update Alias")
  - **Transaction History**: `button.btn-outline-primary` (fourth button, title="Transaction History")

### Finding Specific Account Row
To find a specific account (e.g., 2647654):
1. Get all table rows: `document.querySelectorAll('tbody tr')`
2. Find row containing the account number
3. Click the first button (Check Balance) within that row

## Balance Popup
After clicking "Check Balance", a SweetAlert2 popup appears with:
- **Balance Amount**: Displayed in `.swal2-title` (e.g., "1,281.00")
- **Balance Label**: Displayed in `.swal2-html-container` (shows "Current Account Balance")
- **OK Button**: Closes the popup

### Scraping Strategy
1. Login with credentials
2. Wait for dashboard to load
3. Find the row with the target account number
4. Click the "Check Balance" button in that row
5. Wait for SweetAlert popup to appear
6. Extract balance from `.swal2-title`
7. Parse the balance value (remove commas, convert to float)

## Example Account Data (from testing)
- Account: 2647654
- Alias: civic
- Plate Number: I139075
- Balance: 1,281.00
