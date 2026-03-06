import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _firstOperand = '';
  String _operator = '';
  bool _shouldResetDisplay = false;

  void _onButtonPressed(String label) {
    setState(() {
      if (label == 'AC') {
        _display = '0';
        _firstOperand = '';
        _operator = '';
        _shouldResetDisplay = false;
      } else if (label == '⌫') {
        if (_display.length > 1) {
          _display = _display.substring(0, _display.length - 1);
          if (_display == '-' || _display == '-0') {
            _display = '0';
          }
        } else {
          _display = '0';
        }
      } else if (label == '+/-') {
        if (_display != '0') {
          if (_display.startsWith('-')) {
            _display = _display.substring(1);
          } else {
            _display = '-$_display';
          }
        }
      } else if (label == '%') {
        double val = double.tryParse(_display) ?? 0;
        _display = (val / 100).toString();
      } else if (label == '÷' || label == '×' || label == '-' || label == '+') {
        _firstOperand = _display;
        _operator = label;
        _shouldResetDisplay = true;
      } else if (label == '=') {
        if (_operator.isNotEmpty) {
          double num1 = double.tryParse(_firstOperand) ?? 0;
          double num2 = double.tryParse(_display) ?? 0;
          double result = 0;
          switch (_operator) {
            case '÷':
              result = num2 == 0 ? 0 : num1 / num2;
              break;
            case '×':
              result = num1 * num2;
              break;
            case '-':
              result = num1 - num2;
              break;
            case '+':
              result = num1 + num2;
              break;
          }
          // eliminate trailing zeros
          _display = result.toStringAsFixed(8).replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
          if (_display.endsWith('.')) {
              _display = _display.substring(0, _display.length - 1);
          }
          _operator = '';
          _firstOperand = '';
          _shouldResetDisplay = true;
        }
      } else { // numbers and decimal
        if (_shouldResetDisplay) {
          _display = label == '.' ? '0.' : label;
          _shouldResetDisplay = false;
        } else {
          if (_display == '0' && label != '.') {
            _display = label;
          } else {
            if (label == '.' && _display.contains('.')) return;
            _display += label;
          }
        }
      }
    });
  }

  Widget _buildTopRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF1C1C1E),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.history, color: Colors.white, size: 24),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF1C1C1E),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.calculate, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String label, {Color textColor = Colors.white, Color backgroundColor = const Color(0xFF333333)}) {
    Widget content;
    if (label == '⌫') {
      content = const Icon(Icons.backspace_outlined, color: Colors.white, size: 28);
    } else {
      content = Text(
        label,
        style: TextStyle(fontSize: 32, color: textColor, fontWeight: FontWeight.normal),
      );
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: InkWell(
          onTap: () => _onButtonPressed(label),
          customBorder: const CircleBorder(),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              children: [
                _buildTopRow(),
                Expanded(
                  flex: 3,
                  child: Container(
                    alignment: Alignment.bottomRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          fontSize: 84,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                // Number pad
                Expanded(
                  flex: 7,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    child: Column(
                      children: [
                        for (final row in [
                          ['⌫', 'AC', '%', '÷'],
                          ['7', '8', '9', '×'],
                          ['4', '5', '6', '-'],
                          ['1', '2', '3', '+'],
                          ['+/-', '0', '.', '='],
                        ])
                          Expanded(
                            child: Row(
                              children: row.map((label) {
                                Color bg = const Color(0xFF333333);
                                if (['÷', '×', '-', '+', '='].contains(label)) {
                                  bg = const Color(0xFFFF9F0A);
                                } else if (['⌫', 'AC', '%'].contains(label)) {
                                  bg = const Color(0xFF5A5A5A);
                                }
                                return _buildButton(label, backgroundColor: bg);
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
