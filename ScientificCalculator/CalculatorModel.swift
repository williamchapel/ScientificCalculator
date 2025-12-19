//
//  CalculatorModel.swift
//  ScientificCalculator
//
//  Calculator logic and state management
//

import Foundation
import SwiftUI

class CalculatorModel: ObservableObject {
    @Published var display: String = "0"
    @Published var currentExpression: String = ""
    
    private var isNewNumber = true
    private var lastOperation: String?
    private var storedValue: Double?
    
    func handleInput(_ button: ButtonType) {
        switch button {
        case .number(let digit):
            if isNewNumber {
                display = digit
                isNewNumber = false
            } else {
                if display == "0" {
                    display = digit
                } else {
                    display += digit
                }
            }
            updateExpression()
            
        case .decimal:
            if isNewNumber {
                display = "0."
                isNewNumber = false
            } else if !display.contains(".") {
                display += "."
            }
            updateExpression()
            
        case .operation(let op):
            if op == "=" {
                evaluateExpression()
            } else {
                // Don't evaluate intermediate operations, just append
                appendOperation(op)
            }
            
        case .function(let funcName):
            handleFunction(funcName)
            
        case .clear:
            clear()
            
        case .backspace:
            if !isNewNumber && display.count > 1 {
                display.removeLast()
            } else {
                display = "0"
                isNewNumber = true
            }
            updateExpression()
            
        case .leftParen:
            if isNewNumber {
                currentExpression = "("
                display = "0"
            } else {
                // Append current display and add opening paren
                if currentExpression.isEmpty {
                    currentExpression = display + "*("
                } else {
                    currentExpression += display + "*("
                }
                display = "0"
            }
            isNewNumber = true
            
        case .rightParen:
            if !isNewNumber {
                if currentExpression.isEmpty {
                    currentExpression = display + ")"
                } else {
                    currentExpression += display + ")"
                }
                isNewNumber = true
            }
        }
    }
    
    private func updateExpression() {
        if isNewNumber {
            currentExpression = display
        } else {
            if let lastChar = currentExpression.last,
               lastChar.isNumber || lastChar == "." {
                // Replace last number
                let components = currentExpression.components(separatedBy: CharacterSet(charactersIn: "+-×÷()"))
                if let lastComponent = components.last, !lastComponent.isEmpty {
                    let range = currentExpression.range(of: lastComponent, options: .backwards)
                    if let range = range {
                        currentExpression.replaceSubrange(range, with: display)
                    }
                }
            } else {
                currentExpression += display
            }
        }
    }
    
    private func appendOperation(_ op: String) {
        let opSymbol: String
        switch op {
        case "+": opSymbol = "+"
        case "−": opSymbol = "-"
        case "×": opSymbol = "*"
        case "÷": opSymbol = "/"
        default: opSymbol = op
        }
        
        if currentExpression.isEmpty {
            currentExpression = display
        } else if !currentExpression.last!.isNumber && currentExpression.last! != ")" {
            // Replace last operator
            currentExpression.removeLast()
        }
        
        currentExpression += opSymbol
        isNewNumber = true
    }
    
    private func handleFunction(_ funcName: String) {
        guard let value = Double(display) else { return }
        var result: Double?
        
        switch funcName {
        case "sin":
            result = sin(value * .pi / 180) // Convert degrees to radians
        case "cos":
            result = cos(value * .pi / 180)
        case "tan":
            result = tan(value * .pi / 180)
        case "log":
            result = value > 0 ? log10(value) : nil
        case "ln":
            result = value > 0 ? log(value) : nil
        case "√":
            result = value >= 0 ? sqrt(value) : nil
        case "x²":
            result = value * value
        case "xʸ":
            // For power operation, we'll use ^ operator
            // User needs to enter base, then xʸ, then exponent
            if currentExpression.isEmpty {
                currentExpression = display + "^"
            } else {
                currentExpression += "^"
            }
            isNewNumber = true
            return
        case "eˣ":
            result = exp(value)
        case "π":
            result = .pi
        case "e":
            result = exp(1.0) // Euler's number
        case "x!":
            result = factorial(value)
        default:
            break
        }
        
        if let result = result {
            if result.isInfinite || result.isNaN {
                display = "Error"
            } else {
                display = formatNumber(result)
            }
            isNewNumber = true
            updateExpression()
        } else {
            display = "Error"
            isNewNumber = true
        }
    }
    
    private func factorial(_ n: Double) -> Double? {
        guard n >= 0 && n == floor(n) && n <= 170 else { return nil }
        var result: Double = 1
        for i in 1...Int(n) {
            result *= Double(i)
        }
        return result
    }
    
    private func evaluateExpression() {
        // Build complete expression including current display
        var expression = currentExpression
        
        // If expression doesn't end with a number and we have a display value, append it
        if !isNewNumber, let lastChar = expression.last {
            if !lastChar.isNumber && lastChar != ")" && lastChar != "." {
                // Last character is an operator, append current display
                expression += display
            } else if expression.isEmpty {
                expression = display
            }
        } else if expression.isEmpty {
            // No expression, just use display
            expression = display
        }
        
        guard !expression.isEmpty else { return }
        
        // Replace display symbols with math symbols
        expression = expression
            .replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/")
            .replacingOccurrences(of: "−", with: "-")
        
        // Handle power operator - replace ^ with pow() function calls
        // Use regex for more reliable pattern matching
        let powerPattern = #"(-?\d+\.?\d*)\s*\^\s*(-?\d+\.?\d*)"#
        if let regex = try? NSRegularExpression(pattern: powerPattern) {
            let nsString = expression as NSString
            var matches = regex.matches(in: expression, range: NSRange(location: 0, length: nsString.length))
            
            // Process matches in reverse order to maintain indices
            for match in matches.reversed() {
                if match.numberOfRanges == 3 {
                    let baseRange = match.range(at: 1)
                    let expRange = match.range(at: 2)
                    if let base = Double(nsString.substring(with: baseRange)),
                       let exponent = Double(nsString.substring(with: expRange)) {
                        let result = pow(base, exponent)
                        let replacement = String(result)
                        expression = (expression as NSString).replacingCharacters(in: match.range, with: replacement) as String
                    }
                }
            }
        }
        
        // Evaluate using NSExpression
        do {
            let mathExpression = NSExpression(format: expression)
            if let result = mathExpression.expressionValue(with: nil, context: nil) as? Double {
                if result.isInfinite || result.isNaN {
                    display = "Error"
                } else {
                    display = formatNumber(result)
                }
                currentExpression = ""
                isNewNumber = true
            } else {
                display = "Error"
            }
        } catch {
            display = "Error"
        }
    }
    
    private func formatNumber(_ number: Double) -> String {
        // Remove trailing zeros
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 10
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        
        if let formatted = formatter.string(from: NSNumber(value: number)) {
            return formatted
        }
        return String(number)
    }
    
    private func clear() {
        display = "0"
        currentExpression = ""
        isNewNumber = true
        storedValue = nil
        lastOperation = nil
    }
}

