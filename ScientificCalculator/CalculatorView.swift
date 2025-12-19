//
//  CalculatorView.swift
//  ScientificCalculator
//
//  Main calculator interface
//

import SwiftUI

struct CalculatorView: View {
    @StateObject private var calculator = CalculatorModel()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Display area
                    DisplayView(display: calculator.display, expression: calculator.currentExpression)
                        .frame(height: geometry.size.height * 0.3)
                    
                    // Button grid
                    ButtonGrid(calculator: calculator)
                        .frame(height: geometry.size.height * 0.7)
                }
            }
        }
    }
}

struct DisplayView: View {
    let display: String
    let expression: String
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            if !expression.isEmpty && expression != display {
                Text(expression)
                    .font(.system(size: 20, weight: .regular, design: .monospaced))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 20)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            
            Text(display.isEmpty ? "0" : display)
                .font(.system(size: 48, weight: .light, design: .monospaced))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .background(Color.black)
    }
}

struct ButtonGrid: View {
    @ObservedObject var calculator: CalculatorModel
    
    let basicButtons: [[ButtonType]] = [
        [.function("sin"), .function("cos"), .function("tan"), .operation("÷")],
        [.function("log"), .function("ln"), .function("√"), .operation("×")],
        [.function("x²"), .function("xʸ"), .function("eˣ"), .operation("−")],
        [.function("π"), .function("e"), .leftParen, .operation("+")],
        [.number("7"), .number("8"), .number("9"), .operation("=")],
        [.number("4"), .number("5"), .number("6"), .rightParen],
        [.number("1"), .number("2"), .number("3"), .function("x!")],
        [.number("0"), .decimal, .clear, .backspace]
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(basicButtons.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.id) { buttonType in
                        CalculatorButton(buttonType: buttonType, calculator: calculator)
                    }
                }
            }
        }
        .padding(12)
    }
}

struct CalculatorButton: View {
    let buttonType: ButtonType
    @ObservedObject var calculator: CalculatorModel
    
    var body: some View {
        Button(action: {
            calculator.handleInput(buttonType)
        }) {
            Text(buttonType.label)
                .font(.system(size: buttonType.fontSize, weight: .medium, design: .default))
                .foregroundColor(buttonType.textColor)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(buttonType.backgroundColor)
                .cornerRadius(12)
        }
        .buttonStyle(CalculatorButtonStyle())
    }
}

struct CalculatorButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

enum ButtonType: Identifiable {
    case number(String)
    case operation(String)
    case function(String)
    case decimal
    case clear
    case backspace
    case leftParen
    case rightParen
    
    var id: String {
        switch self {
        case .number(let value): return "num_\(value)"
        case .operation(let value): return "op_\(value)"
        case .function(let value): return "func_\(value)"
        case .decimal: return "decimal"
        case .clear: return "clear"
        case .backspace: return "backspace"
        case .leftParen: return "leftParen"
        case .rightParen: return "rightParen"
        }
    }
    
    var label: String {
        switch self {
        case .number(let value): return value
        case .operation(let value): return value
        case .function(let value):
            switch value {
            case "sin": return "sin"
            case "cos": return "cos"
            case "tan": return "tan"
            case "log": return "log"
            case "ln": return "ln"
            case "√": return "√"
            case "x²": return "x²"
            case "xʸ": return "xʸ"
            case "eˣ": return "eˣ"
            case "π": return "π"
            case "e": return "e"
            case "x!": return "x!"
            default: return value
            }
        case .decimal: return "."
        case .clear: return "C"
        case .backspace: return "⌫"
        case .leftParen: return "("
        case .rightParen: return ")"
        }
    }
    
    var fontSize: CGFloat {
        switch self {
        case .function(let value):
            if value == "x²" || value == "xʸ" || value == "eˣ" {
                return 20
            }
            return 18
        default: return 28
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .number, .decimal: return Color(red: 0.2, green: 0.2, blue: 0.2)
        case .operation, .function: return Color(red: 0.95, green: 0.6, blue: 0.1)
        case .clear, .backspace: return Color(red: 0.6, green: 0.6, blue: 0.6)
        case .leftParen, .rightParen: return Color(red: 0.3, green: 0.3, blue: 0.3)
        }
    }
    
    var textColor: Color {
        switch self {
        case .number, .decimal, .leftParen, .rightParen: return .white
        case .operation, .function, .clear, .backspace: return .white
        }
    }
}

#Preview {
    CalculatorView()
}

