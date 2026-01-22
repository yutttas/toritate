# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Toritate (トリタテ) is a Japanese iOS app for managing money lending/borrowing with automatic reminder emails. Built with SwiftUI and Firebase backend.

## Build & Run Commands

### iOS App (Xcode)
```bash
# Open project
open toritate.xcodeproj

# Build via command line
xcodebuild -scheme toritate -destination 'platform=iOS Simulator,name=iPhone 17' build

# Run tests
xcodebuild -scheme toritate test
```

### Firebase Functions
```bash
cd functions

# Install dependencies
npm install

# Build TypeScript
npm run build

# Deploy to Firebase
npm run deploy

# Local development with emulator
npm run serve

# View logs
npm run logs
```

### Firebase Deployment
```bash
# Deploy functions only
firebase deploy --only functions

# Deploy Firestore rules
firebase deploy --only firestore:rules
```

## Architecture

### iOS App (SwiftUI)
- **Models**: `Loan.swift` - SwiftData model for loan records
- **Views**: `LoanListView`, `AddLoanView`, `EditLoanView`, `PaywallView`, `SettingsView`
- **Managers**:
  - `StoreManager` - StoreKit 2 subscription handling
  - `SettingsManager` - UserDefaults persistence
- **Design**: `DesignSystem.swift` - Centralized theme (ToritateTheme)

### Backend (Firebase)
- **Firestore paths**: `/loans/{userId}/userLoans/{loanId}`
- **Cloud Functions**: `functions/src/index.ts` - Daily email reminders (9 AM JST)
- **Email service**: Resend API

### Data Flow
1. Local storage: SwiftData (SQLite-based)
2. Cloud sync: Firebase Firestore
3. Automated reminders: Cloud Functions → Resend API

## StoreKit Testing

Configure StoreKit testing in Xcode:
1. Product → Scheme → Edit Scheme → Run → Options
2. Set StoreKit Configuration to `Configuration.storekit`

Product ID: `com.toritate.premium.monthly` (¥300/month)

## Key Limits

**Free tier**: Max ¥3,000 per loan, 2 loans total
**Premium**: Unlimited

## Important Files

- `Configuration.storekit` - StoreKit test configuration
- `firebase.json` - Firebase deployment config
- `firestore.rules` - Security rules (currently permissive for development)
- `GoogleService-Info.plist` - Firebase iOS config
