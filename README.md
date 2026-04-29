This is a simple SwiftUI-based iOS application that implements a subscription paywall screen.

The app simulates a purchase flow without integrating StoreKit. All actions such as subscribing, restoring purchases, and opening legal links are mocked using state changes and console logs.

	- Architecture

The project uses a lightweight **MVVM + AppState (root state)** approach:

View (SwiftUI) — UI rendering (`PaywallScreen`, `MainScreen`)
ViewModel (`PaywallViewModel`) — handles user interactions and business logic
AppState (ObservableObject) — manages global navigation (paywall vs main screen)

	- Why this approach?

MVVM is a standard and widely used pattern in SwiftUI
Keeps UI and logic separated
 `AppState` controls navigation at the root level, which:

  prevents going back after subscription
  avoids NavigationStack-related issues

	- Navigation Logic

App starts on PaywallScreen
If user:

  Subscribes → navigates to `MainScreen` and cannot return back
  Closes (X button) → navigates to `MainScreen` but can return to paywall
  Navigation is controlled via `AppState`, not NavigationStack push/pop



	- AI(Chat, Cursor) was used as a helper tool in the following ways:

Generating initial UI structure and MVVM setup
Suggesting navigation architecture (AppState pattern)

	- What was verified manually:

Navigation logic
State handling (subscribed vs non-subscribed)
UI behavior across different screen sizes

	- Where AI was not fully reliable:

Initial NavigationStack approach allowed back navigation
  → replaced with root state-based navigation
