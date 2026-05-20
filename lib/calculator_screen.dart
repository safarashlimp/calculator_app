import 'package:calculator_app/calculator.dart';
import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0'; // what's shown on screen
  String _expression = ''; // the top line e.g. "5 + 3"
  double? _firstNumber; // first operand stored
  String? _operator; // current operator
  bool _justCalculated = false;
  bool _shouldClearDisplay = false;

  void _onButtonPressed(String label) {
    // Handle button press logic here
    setState(() {
      if (label == 'AC') {
        _display = '0';
        _expression = '';
        _firstNumber = null;
        _operator = null;
        _justCalculated = false;
      } else if (label == '+/-') {
        final value = double.tryParse(_display) ?? 0;
        _display = _formatNumber(-value);
      } else if (label == '%') {
        final value = double.tryParse(_display) ?? 0;
        _display = _formatNumber(value / 100);
      } else if (['+', '-', 'x', '÷'].contains(label)) {
        _firstNumber = double.tryParse(_display);
        _operator = label;
        _expression = '$_display $label';
        _justCalculated = false;
          _shouldClearDisplay = true;
      } else if (label == "=") {
        if (_firstNumber != null && _operator != null) {
          final second = double.tryParse(_display) ?? 0;
          final result = calculate(_firstNumber!, second, _operator!);
          if (result == null) {
            _display = 'Error : Division by 0';
            _expression = '';
          } else {
            _expression = '$_expression $_display =';
            _display = _formatNumber(result);
            _firstNumber = null;
            _operator = null;
            _justCalculated = true;
          }
        }
      } else if (label == '.') {
        if (!_display.contains('.')) {
          _display = '$_display.';
        }
      } else {
        if (_display == '0' || _justCalculated || _shouldClearDisplay) {
          _display = label;
          _justCalculated = false;
          _shouldClearDisplay = false;
        } else {
          _display = '$_display$label';
        }
      }
    });
  }

  String _formatNumber(double n) {
    // Format number to remove trailing .0 for integers
    if (n == n.truncateToDouble()) {
      // it's an integer
      return n.toInt().toString(); // convert to int and then to string
    }
    return n.toString(); // keep decimal for non-integers
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      backgroundColor: const Color(0xFF1a1a2e),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Display for the current input
                    Text(
                      _expression,
                      style: const TextStyle(
                        color: Color(0xFF888888),
                        fontSize: 20,
                        letterSpacing: 0.5,
                      ),
                    ),
                    // result
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        style: TextStyle(
                          color: Color(0xFFe8e8f0),
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -2,
                        ),
                      ),
                    ),

                    //button grid
                    Padding(
                      padding: EdgeInsetsGeometry.all(16),
                      child: Column(
                        children: [
                          _buildButtonRow(['AC', '+/-', '%', '÷']),
                          const SizedBox(height: 12),
                          _buildButtonRow(['7', '8', '9', 'x']),
                          const SizedBox(height: 12),
                          _buildButtonRow(['4', '5', '6', '-']),
                          const SizedBox(height: 12),
                          _buildButtonRow(['1', '2', '3', '+']),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildButton('0', isOperator: true),
                              const SizedBox(width: 12),
                              _buildButton('.'),
                              const SizedBox(width: 12),
                              _buildButton('='),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // build button row
  Widget _buildButtonRow(List<String> label) {
    return Row(
      children: label.asMap().entries.map((e) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: e.key == 0 ? 0 : 12),
            child: _buildButton(e.value),
          ),
        );
      }).toList(),
    );
  }

  //build one button
  Widget _buildButton(String label, {bool isOperator = false}) {
    Color bg;
    Color fg;
    if (label == '=') {
      bg = const Color(0xFFa855f7); // purple
      fg = Colors.white;
    } else if (['+', '-', 'x', '÷'].contains(label)) {
      bg = const Color(0xFF7b5ea7); // medium purple
      fg = const Color(0xFFe8d5ff);
    } else if (['AC', '+/-', '%'].contains(label)) {
      bg = const Color(0xFF2a2a4a); // dark blue-ish
      fg = const Color(0xFFa89fff);
    } else {
      bg = const Color(0xFF232338); // dark number bg
      fg = const Color(0xFFe0e0f0);
    }
    final button = GestureDetector(
      onTap: () => _onButtonPressed(label),
      child: AnimatedContainer(
        height: 60,
        duration: const Duration(milliseconds: 80),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(isOperator ? 36 : 18),
        ),
        alignment: isOperator ? Alignment.centerLeft : Alignment.center,
        padding: isOperator ? const EdgeInsets.only(left: 26) : EdgeInsets.only(left:16, right: 16),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: label == '=' ? 28 : 22,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
    // Operators get a wider button
    if (isOperator) {
      return Expanded(flex: 2, child: button);
    }
    return button;
  }
}
