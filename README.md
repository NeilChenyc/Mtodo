# MTodo - Minimalist Menu Bar Todo App

A minimalist, keyboard-centric Todo application for macOS, living exclusively in your menu bar.

## Features
- **Minimalist Design**: No dock icon, no main window. Just a clean list in your menu bar.
- **Global Hotkey**: Press `Option + Shift + T` to toggle the list from anywhere.
- **Keyboard First**: Type to add, Enter to save.
- **Auto-Cleanup**: Completed tasks fade out and disappear.
- **Launch at Login**: Optional setting to start automatically.

## Requirements
- macOS 14.0+
- Xcode 15+

## How to Build & Install

### Option 1: One-Click Script (Recommended)
We have provided a simple script to build the app for you.
1. Open Terminal in the project folder.
2. Run:
   ```bash
   ./build.sh
   ```
3. A folder will open with `MTodo.app`. Drag it to your **Applications** folder.

### Option 2: Xcode Manual Build
1. Open `MTodo.xcodeproj` in Xcode.
2. Select **Product** > **Archive** from the menu.
3. Once archiving is complete, click **Distribute App**.
4. Select **Copy App** (or Custom -> Copy App).
5. Choose a location (e.g., Desktop) and click Export.

## Troubleshooting
- **App doesn't open?**: Make sure you have moved it to the `/Applications` folder. macOS Launch Services sometimes restricts apps running from random folders (like Downloads).
- **Hotkey not working?**: Ensure no other app uses `Option + Shift + T`.
- **"App is damaged"?**: This can happen with unsigned local builds. Open System Settings > Privacy & Security and choose "Open Anyway".

## Architecture
- **Tech Stack**: Swift 5, SwiftUI, AppKit (for Popover), Carbon (for Hotkeys).
- **Data**: Stored locally in `~/Library/Application Support/MTodo/todos.json`.
