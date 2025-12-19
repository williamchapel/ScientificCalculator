class Calculator {
    constructor() {
        this.display = "0";
        this.currentExpression = "";
        this.isNewNumber = true;
        this.lastOperation = null;
        this.storedValue = null;
        
        this.mainDisplay = document.getElementById('mainDisplay');
        this.expressionDisplay = document.getElementById('expressionDisplay');
        
        this.initializeButtons();
    }
    
    initializeButtons() {
        const buttons = document.querySelectorAll('.btn');
        buttons.forEach(button => {
            button.addEventListener('click', () => {
                const action = button.getAttribute('data-action');
                this.handleInput(action);
            });
        });
        
        // Add keyboard support for desktop
        document.addEventListener('keydown', (e) => {
            this.handleKeyboard(e);
        });
    }
    
    handleKeyboard(event) {
        const key = event.key;
        
        // Prevent default for calculator keys
        if (/[\d+\-*/().=]/.test(key) || key === 'Enter' || key === 'Backspace' || key === 'Escape') {
            event.preventDefault();
        }
        
        // Map keyboard keys to calculator actions
        if (/[\d]/.test(key)) {
            this.handleInput(key);
        } else if (key === '.') {
            this.handleInput('.');
        } else if (key === '+') {
            this.handleInput('+');
        } else if (key === '-') {
            this.handleInput('−');
        } else if (key === '*') {
            this.handleInput('×');
        } else if (key === '/') {
            this.handleInput('÷');
        } else if (key === '(') {
            this.handleInput('(');
        } else if (key === ')') {
            this.handleInput(')');
        } else if (key === '=' || key === 'Enter') {
            this.handleInput('=');
        } else if (key === 'Backspace' || key === 'Delete') {
            this.handleInput('⌫');
        } else if (key === 'Escape' || key === 'c' || key === 'C') {
            this.handleInput('C');
        }
    }
    
    handleInput(action) {
        // Haptic feedback (if available on iOS)
        if (navigator.vibrate) {
            navigator.vibrate(10);
        }
        
        if (this.isNumber(action)) {
            this.handleNumber(action);
        } else if (action === '.') {
            this.handleDecimal();
        } else if (['+', '−', '×', '÷', '='].includes(action)) {
            this.handleOperation(action);
        } else if (['sin', 'cos', 'tan', 'log', 'ln', '√', 'x²', 'xʸ', 'eˣ', 'π', 'e', 'x!'].includes(action)) {
            this.handleFunction(action);
        } else if (action === 'C') {
            this.clear();
        } else if (action === '⌫') {
            this.handleBackspace();
        } else if (action === '(') {
            this.handleLeftParen();
        } else if (action === ')') {
            this.handleRightParen();
        }
        
        this.updateDisplay();
    }
    
    isNumber(str) {
        return /^\d$/.test(str);
    }
    
    handleNumber(digit) {
        if (this.isNewNumber) {
            this.display = digit;
            this.isNewNumber = false;
        } else {
            if (this.display === "0") {
                this.display = digit;
            } else {
                this.display += digit;
            }
        }
        this.updateExpression();
    }
    
    handleDecimal() {
        if (this.isNewNumber) {
            this.display = "0.";
            this.isNewNumber = false;
        } else if (!this.display.includes(".")) {
            this.display += ".";
        }
        this.updateExpression();
    }
    
    handleOperation(op) {
        if (op === "=") {
            this.evaluateExpression();
        } else {
            this.appendOperation(op);
        }
    }
    
    handleFunction(funcName) {
        const value = parseFloat(this.display);
        if (isNaN(value)) return;
        
        let result = null;
        
        switch (funcName) {
            case "sin":
                result = Math.sin(value * Math.PI / 180); // Convert degrees to radians
                break;
            case "cos":
                result = Math.cos(value * Math.PI / 180);
                break;
            case "tan":
                result = Math.tan(value * Math.PI / 180);
                break;
            case "log":
                result = value > 0 ? Math.log10(value) : null;
                break;
            case "ln":
                result = value > 0 ? Math.log(value) : null;
                break;
            case "√":
                result = value >= 0 ? Math.sqrt(value) : null;
                break;
            case "x²":
                result = value * value;
                break;
            case "xʸ":
                // For power operation, append ^ to expression
                if (this.currentExpression === "") {
                    this.currentExpression = this.display + "^";
                } else {
                    this.currentExpression += "^";
                }
                this.isNewNumber = true;
                this.updateDisplay();
                return;
            case "eˣ":
                result = Math.exp(value);
                break;
            case "π":
                result = Math.PI;
                break;
            case "e":
                result = Math.E;
                break;
            case "x!":
                result = this.factorial(value);
                break;
        }
        
        if (result !== null) {
            if (!isFinite(result) || isNaN(result)) {
                this.display = "Error";
            } else {
                this.display = this.formatNumber(result);
            }
            this.isNewNumber = true;
            this.updateExpression();
        } else {
            this.display = "Error";
            this.isNewNumber = true;
        }
    }
    
    factorial(n) {
        if (n < 0 || n !== Math.floor(n) || n > 170) {
            return null;
        }
        let result = 1;
        for (let i = 1; i <= n; i++) {
            result *= i;
        }
        return result;
    }
    
    handleBackspace() {
        if (!this.isNewNumber && this.display.length > 1) {
            this.display = this.display.slice(0, -1);
        } else {
            this.display = "0";
            this.isNewNumber = true;
        }
        this.updateExpression();
    }
    
    handleLeftParen() {
        if (this.isNewNumber) {
            this.currentExpression = "(";
            this.display = "0";
        } else {
            // Append current display and add opening paren
            if (this.currentExpression === "") {
                this.currentExpression = this.display + "*(";
            } else {
                this.currentExpression += this.display + "*(";
            }
            this.display = "0";
        }
        this.isNewNumber = true;
    }
    
    handleRightParen() {
        if (!this.isNewNumber) {
            if (this.currentExpression === "") {
                this.currentExpression = this.display + ")";
            } else {
                this.currentExpression += this.display + ")";
            }
            this.isNewNumber = true;
        }
    }
    
    updateExpression() {
        if (this.isNewNumber) {
            this.currentExpression = this.display;
        } else {
            const lastChar = this.currentExpression[this.currentExpression.length - 1];
            if (lastChar && /[\d.]/.test(lastChar)) {
                // Replace last number
                const components = this.currentExpression.split(/[+\-×÷()]/);
                const lastComponent = components[components.length - 1];
                if (lastComponent && lastComponent !== "") {
                    const lastIndex = this.currentExpression.lastIndexOf(lastComponent);
                    if (lastIndex !== -1) {
                        this.currentExpression = 
                            this.currentExpression.substring(0, lastIndex) + 
                            this.display + 
                            this.currentExpression.substring(lastIndex + lastComponent.length);
                    }
                }
            } else {
                this.currentExpression += this.display;
            }
        }
    }
    
    appendOperation(op) {
        let opSymbol = op;
        switch (op) {
            case "+": opSymbol = "+"; break;
            case "−": opSymbol = "-"; break;
            case "×": opSymbol = "*"; break;
            case "÷": opSymbol = "/"; break;
        }
        
        if (this.currentExpression === "") {
            this.currentExpression = this.display;
        } else {
            const lastChar = this.currentExpression[this.currentExpression.length - 1];
            if (lastChar && !/[\d)]/.test(lastChar)) {
                // Replace last operator
                this.currentExpression = this.currentExpression.slice(0, -1);
            }
        }
        
        this.currentExpression += opSymbol;
        this.isNewNumber = true;
    }
    
    evaluateExpression() {
        // Build complete expression including current display
        let expression = this.currentExpression;
        
        // If expression doesn't end with a number and we have a display value, append it
        if (!this.isNewNumber && expression.length > 0) {
            const lastChar = expression[expression.length - 1];
            if (!/[\d.)]/.test(lastChar)) {
                // Last character is an operator, append current display
                expression += this.display;
            } else if (expression === "") {
                expression = this.display;
            }
        } else if (expression === "") {
            // No expression, just use display
            expression = this.display;
        }
        
        if (expression === "") return;
        
        // Replace display symbols with math symbols
        expression = expression
            .replace(/×/g, "*")
            .replace(/÷/g, "/")
            .replace(/−/g, "-");
        
        // Handle power operator - replace ^ with Math.pow() function calls
        const powerPattern = /(-?\d+\.?\d*)\s*\^\s*(-?\d+\.?\d*)/g;
        let match;
        const replacements = [];
        
        while ((match = powerPattern.exec(expression)) !== null) {
            const base = parseFloat(match[1]);
            const exponent = parseFloat(match[2]);
            const result = Math.pow(base, exponent);
            replacements.push({
                start: match.index,
                end: match.index + match[0].length,
                replacement: String(result)
            });
        }
        
        // Apply replacements in reverse order to maintain indices
        for (let i = replacements.length - 1; i >= 0; i--) {
            const rep = replacements[i];
            expression = expression.substring(0, rep.start) + 
                        rep.replacement + 
                        expression.substring(rep.end);
        }
        
        // Evaluate using Function constructor (safe for math expressions)
        try {
            // Sanitize expression to only allow safe characters
            if (!/^[0-9+\-*/().\s]+$/.test(expression.replace(/\s/g, ''))) {
                throw new Error("Invalid expression");
            }
            
            const result = Function('"use strict"; return (' + expression + ')')();
            
            if (!isFinite(result) || isNaN(result)) {
                this.display = "Error";
            } else {
                this.display = this.formatNumber(result);
            }
            this.currentExpression = "";
            this.isNewNumber = true;
        } catch (error) {
            this.display = "Error";
        }
    }
    
    formatNumber(number) {
        // Remove trailing zeros
        const str = number.toString();
        if (str.includes('e') || str.includes('E')) {
            return str;
        }
        
        // Format to remove unnecessary trailing zeros
        const num = parseFloat(number);
        if (isNaN(num)) return "Error";
        
        // Use toFixed to control precision, then remove trailing zeros
        let formatted = num.toFixed(10);
        formatted = formatted.replace(/\.?0+$/, '');
        
        return formatted;
    }
    
    clear() {
        this.display = "0";
        this.currentExpression = "";
        this.isNewNumber = true;
        this.storedValue = null;
        this.lastOperation = null;
    }
    
    updateDisplay() {
        this.mainDisplay.textContent = this.display || "0";
        
        if (this.currentExpression && this.currentExpression !== this.display) {
            this.expressionDisplay.textContent = this.currentExpression;
        } else {
            this.expressionDisplay.textContent = "";
        }
    }
}

// Initialize calculator when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new Calculator();
});

// Prevent zoom on double tap (iOS)
let lastTouchEnd = 0;
document.addEventListener('touchend', (event) => {
    const now = Date.now();
    if (now - lastTouchEnd <= 300) {
        event.preventDefault();
    }
    lastTouchEnd = now;
}, false);

