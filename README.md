# Fetching JSON - iOS App

A simple iOS app that fetches and displays posts from JSONPlaceholder API using async/await.
Developed as a one-hour take-home project to demonstrate clean architecture, SwiftUI and modern concurrency.

## Features

- Fetches posts from the [JSONPlaceholder](https://jsonplaceholder.typicode.com/posts) API  
- Expandable rows showing the post title and body  
- Simple filter option (shows only posts with ID < 50)  
- Loading and error states  
- Smooth animations for expand/collapse

---

## Architecture

**MVVM Pattern** with async/await:
- **View**: SwiftUI UI layer
- **ViewModel**: Business logic and state management
- **NetworkService**: Async HTTP client using `URLSession`
- **GenericRow**: Reusable UI component

---

## Setup

1. Open `Fetching_JSON.xcodeproj` in Xcode
2. Build and run (iOS 15.0+)

---

## Key Implementation Details

- **Async/Await**: Modern Swift concurrency for network calls
- **Protocol-Oriented**: NetworkService protocol for testability
- **Generic Components**: `GenericRow<Item: RowDisplayable>` for reusability
- **Error Handling**: Comprehensive error management with custom types
- **State Management**: Clean state handling with enum cases

---

## Testing

Run tests with **⌘ + U** in Xcode.  
Includes a basic unit test using a mock network service.

---
