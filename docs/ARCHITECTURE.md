# Architecture

## Overview
A simple Flutter desktop app ("Inventory IPV") that lets users add product records.

## Components
- **`MyApp`**: Root widget, `MaterialApp` with purple theme (`deepPurple`), Material 3 enabled.
- **`MyHomePage`**: Stateful page displaying a list of products and a floating "Add Product" button.
- **`_MyHomePageState`**: Holds `_counter` and `_products` list; provides `_incrementCounter()` and `_addProduct()`.

## Data Flow
User taps **Add Product** → enters fields → calls `_addProduct(...)` → `setState` adds entry to `_products` and increments counter → rebuilds list.

## Tech Stack
- Flutter SDK ^3.13.7
- Material Design 3
- cupertino_icons ^1.0.8

## Hardware
None specific; runs on mobile/desktop via Flutter.
