# Blueprint: Flutter Firebase Auth & Testing

## Overview

This document outlines the plan to implement and test a phone number authentication flow in the Flutter application using Firebase Authentication. The focus is on the Indian market, so UI and logic will accommodate Indian phone numbers.

## Features Implemented

*   **Firebase Core Setup:** The project is initialized with Firebase.
*   **Basic App Structure:** A `main.dart` file sets up the initial app structure with a `StreamBuilder` to handle the authentication state.

## Current Plan: Phone Auth & Integration Testing

This plan details the steps to add a complete phone authentication UI and then write an integration test to verify its functionality.

### 1. Implement Phone Authentication UI & Logic

*   **Dependencies:** Add `firebase_auth`, `provider`, and `integration_test` to `pubspec.yaml`.
*   **Authentication Service (`lib/auth_service.dart`):**
    *   Create a dedicated service to handle all Firebase Authentication logic.
    *   Use `ChangeNotifier` to manage state (e.g., loading, verification ID, error messages).
    *   Implement `verifyPhoneNumber` to send an OTP.
    *   Implement `signInWithCredential` to sign the user in with the OTP.
    *   Implement `signOut`.
*   **Login Screen (`lib/login_screen.dart`):**
    *   Design a user-friendly UI for phone number and OTP entry.
    *   Use `TextFormField` for input and `ElevatedButton` for actions.
    *   Add `ValueKey` to all interactive widgets for reliable testing.
    *   Connect the UI to the `AuthService` to handle user actions.
*   **Home Screen (`lib/home_screen.dart`):**
    *   Create a simple home screen that appears after a successful login.
    *   Display a welcome message.
    *   Include a "Sign Out" button.
    *   Add a `ValueKey` to a widget to allow the test to verify a successful login.

### 2. Write Integration Test

*   **Test File (`integration_test/auth_test.dart`):**
    *   Create a new integration test file.
    *   The test will simulate the entire login flow:
        1.  Start the app.
        2.  Find the phone number field and enter a test phone number (e.g., `+91 99999 99999`).
        3.  Tap the "Send OTP" button.
        4.  Find the OTP field and enter a test OTP (e.g., `123456`).
        5.  Tap the "Verify & Sign In" button.
        6.  Verify that the app navigates to the `HomeScreen`.
        7.  Verify that the welcome message on the `HomeScreen` is visible.

This structured approach will result in a functional, maintainable, and testable authentication feature.
