# Scientific Calculator for iOS

A comprehensive scientific calculator app built with SwiftUI for iOS devices. This calculator provides all the functionality of a physical scientific calculator, designed for high school and college math students.

## Features

### Basic Operations
- Addition (+)
- Subtraction (−)
- Multiplication (×)
- Division (÷)
- Decimal point support
- Parentheses for complex expressions

### Scientific Functions
- **Trigonometric Functions**: sin, cos, tan (in degrees)
- **Logarithmic Functions**: log (base 10), ln (natural logarithm)
- **Exponential Functions**: eˣ, x², xʸ (power)
- **Root Functions**: √ (square root)
- **Constants**: π (pi), e (Euler's number)
- **Factorial**: x!

### User Interface
- Modern, clean design with dark theme
- Large, readable display
- Expression preview showing current calculation
- Responsive button layout
- Smooth animations and haptic feedback

## Requirements

- iOS 15.0 or later
- Xcode 14.0 or later
- Swift 5.7 or later

## Installation

1. Open the project in Xcode
2. Select your target device or simulator
3. Build and run (⌘R)

## Usage

1. **Basic Calculations**: Tap numbers and operations to build expressions
2. **Scientific Functions**: Tap a number, then tap a function button (e.g., sin, cos, log)
3. **Complex Expressions**: Use parentheses to group operations
4. **Clear**: Tap "C" to clear everything
5. **Backspace**: Tap "⌫" to delete the last entered digit

## Project Structure

- `ScientificCalculatorApp.swift` - Main app entry point
- `CalculatorView.swift` - UI components and layout
- `CalculatorModel.swift` - Calculator logic and state management

## Notes

- Trigonometric functions (sin, cos, tan) work in degrees
- The calculator handles errors gracefully (division by zero, invalid operations, etc.)
- Large numbers are automatically formatted for readability

## Future Enhancements

Potential features for future versions:
- Degree/radian mode toggle
- History of calculations
- Memory functions (M+, M-, MR, MC)
- Additional scientific functions
- Landscape mode optimization
- iPad-specific layout

