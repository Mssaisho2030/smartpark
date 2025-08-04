# Subscription Expiration Feature

## Overview

The SmartPark app now includes automatic subscription expiration checking and management. When a user's subscription expires, the system automatically updates their status and disables their RFID card access.

## How It Works

### 1. Automatic Expiration Check

- **Login Check**: When a user logs in, the system checks if their subscription has expired (today or in the past)
- **App Startup Check**: When the app starts and a user is already logged in, it checks for expired subscriptions
- **Date Comparison**: Compares today's date with the subscription end date stored in Firebase

### 2. Expiration Process

When a subscription expires:

1. **Firestore Update**: Sets `subscriptionStatus` to `'expired'` in the user document
2. **Realtime Database Update**: Sets the RFID card status to `0` (disabled) in Firebase Realtime Database
3. **User Notification**: Shows an expiration banner in the user dashboard

### 3. User Experience

- **Active Subscription**: Users see "Your parking subscription is active"
- **Expired Subscription**: Users see a red warning banner with "Your subscription has expired"
- **No Subscription**: Users see "Choose a package to get started"

## Implementation Details

### Files Modified/Created:

1. **`lib/services/subscription_service.dart`** - New service for subscription management
2. **`lib/auth/login_screen.dart`** - Added expiration check on login
3. **`lib/main.dart`** - Added expiration check on app startup and UI updates
4. **`lib/admin/admin_dashboard.dart`** - Added admin tool to manually check expired subscriptions

### Key Methods:

- `SubscriptionService.checkAndUpdateSubscriptionExpiration()` - Checks current user's subscription
- `SubscriptionService.checkAllExpiredSubscriptions()` - Checks all users (admin tool)
- `SubscriptionService.isSubscriptionExpired()` - Utility method to check expiration status

## Admin Features

### Subscription Management

- **Manual Check**: Admins can manually trigger a check for all expired subscriptions
- **Statistics Update**: The admin dashboard shows active vs expired user counts
- **Real-time Updates**: Subscription status changes are reflected immediately

## Testing

### Test Methods Available:

- `SubscriptionService.testExpireSubscription(userId)` - Manually expire a subscription for testing

### Test Scenarios:

1. **Login with Expired Subscription**: User logs in on or after expiration date
2. **App Startup with Expired Subscription**: User opens app with expired subscription
3. **Admin Manual Check**: Admin triggers manual expiration check
4. **RFID Card Disabled**: Verify RFID card is set to 0 in Realtime Database

## Database Schema

### Firestore (users collection):

```json
{
  "subscriptionStatus": "active|expired|pending|none",
  "subscriptionStart": "2024-01-01T00:00:00.000Z",
  "subscriptionEnd": "2024-01-02T00:00:00.000Z",
  "rfidCardId": "CARD123"
}
```

### Realtime Database:

```
/CARD123: 1 (active) or 0 (expired/disabled)
```

## Package Durations

- **Basic**: 24 hours
- **Medium**: 72 hours (3 days)
- **Advanced**: 720 hours (30 days)

## Error Handling

- Graceful error handling for network issues
- Fallback behavior if subscription data is corrupted
- User-friendly error messages
- Logging for debugging purposes
