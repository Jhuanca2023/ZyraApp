# Fintoc Integration - ZyraApp

## Overview
ZyraApp integrates with **Fintoc** to provide secure bank account connections for Peruvian users. Fintoc is a leading Open Banking platform in Latin America, specifically optimized for Peru and Chile.

## Credentials

### Test Environment
- **Public Key**: `pk_test_aPULyNwu1NMGuE8Uk5nWzcnxHGUWT1z4eeZzhitD4gU`
- **Secret Key**: `sk_test_mSf4vKYWxxC3q3Gv9eeuyyKypjpLb253T_yQiUNsATw`

### API Endpoints
- **API Base URL**: `https://api.fintoc.com/v1`
- **Widget URL**: `https://widget.fintoc.com`

## Architecture

### Files Structure

```
ZyraApp/Features/Banking/Data/
├── Config/
│   └── FintocConfig.swift          # API credentials and configuration
├── Models/
│   └── FintocModels.swift          # Fintoc API response models
├── Services/
│   ├── FintocAPIService.swift      # API service for backend calls
│   └── FintocWidgetManager.swift   # Widget integration manager
├── Mappers/
│   └── FintocMapper.swift          # Maps Fintoc models to domain models
└── Repositories/
    └── BankingRepositoryImpl.swift # Repository implementation
```

## Integration Flow

### 1. User Connects Bank Account

```swift
// User clicks "Conectar Banco"
// App creates a link token
let linkToken = try await fintocService.createLinkToken()

// Widget URL is generated
let widgetURL = "https://widget.fintoc.com?public_key=pk_test_...&link_token=..."

// Widget opens in WKWebView
// User selects bank and authenticates
// Widget returns link_id on success
```

### 2. Fetch Accounts

```swift
// Get all links for user
let links = try await fintocService.getLinks()

// For each link, get accounts
for link in links {
    let accounts = try await fintocService.getAccounts(linkId: link.id)
}
```

### 3. Fetch Transactions

```swift
// Get transactions for specific account
let transactions = try await fintocService.getTransactions(
    linkId: linkId,
    accountId: accountId,
    since: "2024-01-01",
    until: "2024-12-31"
)
```

## Supported Banks (Peru)

Fintoc supports all major Peruvian banks:
- **BCP** (Banco de Crédito del Perú)
- **Interbank**
- **BBVA Continental**
- **Scotiabank**
- **Banco Pichincha**
- **Banco Falabella**
- **Banco Ripley**
- And many more...

## Widget Integration

### FintocWidgetView

The `FintocWidgetView` is a SwiftUI wrapper around WKWebView that handles the Fintoc Widget:

```swift
FintocWidgetView(
    url: widgetURL,
    onSuccess: { linkId in
        // Handle successful connection
        print("Link created: \(linkId)")
    },
    onError: { error in
        // Handle error
        print("Error: \(error)")
    },
    onExit: {
        // Handle user exit
        print("User exited widget")
    }
)
```

### Widget Callbacks

The widget communicates via:
1. **JavaScript messages** (via WKScriptMessageHandler)
2. **URL schemes** (fintoc://success, fintoc://exit)

## API Service Methods

### FintocAPIService

```swift
// Create link token for widget
func createLinkToken() async throws -> String

// Get all links
func getLinks() async throws -> [FintocLink]

// Get specific link
func getLink(linkId: String) async throws -> FintocLink

// Delete link
func deleteLink(linkId: String) async throws

// Get accounts for link
func getAccounts(linkId: String) async throws -> [FintocAccount]

// Get transactions
func getTransactions(
    linkId: String,
    accountId: String,
    since: String?,
    until: String?
) async throws -> [FintocTransaction]
```

## Data Mapping

### FintocMapper

Maps Fintoc API models to ZyraApp domain models:

- `FintocLink` → `BankLink`
- `FintocAccount` → `BankAccount`
- `FintocTransaction` → `BankTransaction`

## Error Handling

### FintocError

```swift
enum FintocError: Error {
    case invalidCredentials
    case invalidToken
    case linkNotFound
    case accountNotFound
    case networkError(String)
    case decodingError(String)
    case unknownError(String)
}
```

## Testing

### Test Credentials

Use the test credentials provided above to connect test bank accounts in the Fintoc sandbox.

### Test Flow

1. Open app and navigate to "Conectar Banco"
2. Click "Conectar Banco" button
3. Fintoc Widget opens
4. Select a test bank
5. Enter test credentials (provided by Fintoc)
6. Complete authentication
7. Accounts sync automatically

## Security

- **Secret Key**: Never exposed to client, only used in backend API calls
- **Public Key**: Safe to use in client-side code
- **Link Tokens**: Short-lived, single-use tokens for widget initialization
- **HTTPS**: All API calls use HTTPS encryption
- **OAuth**: Banks use OAuth 2.0 for secure authentication

## Production Deployment

### Before Going Live

1. **Get Production Credentials**
   - Contact Fintoc to upgrade from test to production
   - Receive production public and secret keys

2. **Update Configuration**
   ```swift
   // In FintocConfig.swift
   let publicKey = "pk_live_..." // Production public key
   let secretKey = "sk_live_..." // Production secret key
   ```

3. **Test Thoroughly**
   - Test with real bank accounts
   - Verify all flows work correctly
   - Check error handling

4. **Monitor Usage**
   - Track API usage in Fintoc dashboard
   - Monitor for errors and failures
   - Set up alerts for issues

## Support

- **Fintoc Documentation**: https://docs.fintoc.com
- **Fintoc Dashboard**: https://app.fintoc.com
- **Support Email**: support@fintoc.com

## Pricing

Fintoc pricing (as of 2024):
- **Free Tier**: Up to 100 active links
- **Startup**: $0.50 per active link/month
- **Growth**: $0.30 per active link/month
- **Enterprise**: Custom pricing

*Active link = A bank connection that has been successfully linked and is being used*

## Notes

- Fintoc is **much better** for Peru than Yodlee
- Native support for Peruvian banks
- Better documentation and support for LATAM
- More reliable sandbox environment
- Lower pricing than competitors
- Faster integration time
