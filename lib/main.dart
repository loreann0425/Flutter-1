import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const Color _orange = Color(0xFFFF9500);
  static const Color _darkButton = Color(0xFF1C1C1E);

  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _resetDisplay = false;

  final List<List<String>> _rows = const [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  String _format(double v) {
    if (v.isNaN || v.isInfinite) return 'Error';
    final rounded = double.parse(v.toStringAsFixed(10));
    if (rounded == rounded.truncateToDouble() && rounded.abs() < 1e15) {
      return rounded.toInt().toString();
    }
    return rounded.toString();
  }

  double _calculate() {
    final a = _firstOperand ?? 0;
    final b = double.tryParse(_display) ?? 0;
    switch (_operator) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return a / b;
      default:
        return b;
    }
  }

  void _onPressed(String label) {
    setState(() {
      if ('0123456789'.contains(label)) {
        if (_resetDisplay || _display == '0' || _display == 'Error') {
          _display = label;
          _resetDisplay = false;
        } else if (_display.length < 15) {
          _display += label;
        }
      } else if (label == '.') {
        if (_resetDisplay || _display == 'Error') {
          _display = '0.';
          _resetDisplay = false;
        } else if (!_display.contains('.')) {
          _display += '.';
        }
      } else if (label == 'C') {
        _display = '0';
        _expression = '';
        _firstOperand = null;
        _operator = null;
        _resetDisplay = false;
      } else if (label == '⌫') {
        if (_resetDisplay || _display == 'Error' || _display.length <= 1) {
          _display = '0';
          _resetDisplay = false;
        } else {
          _display = _display.substring(0, _display.length - 1);
          if (_display == '-') _display = '0';
        }
      } else if (label == '±') {
        if (_display != '0' && _display != 'Error') {
          _display =
              _display.startsWith('-') ? _display.substring(1) : '-$_display';
        }
      } else if (label == '%') {
        final v = double.tryParse(_display);
        if (v != null) {
          _display = _format(v / 100);
          _resetDisplay = true;
        }
      } else if (label == '=') {
        if (_operator != null) {
          final second = _display;
          final result = _calculate();
          _expression = '${_format(_firstOperand ?? 0)} $_operator $second =';
          _display = _format(result);
          _operator = null;
          _firstOperand = null;
          _resetDisplay = true;
        }
      } else {
        // + - × ÷
        if (_display == 'Error') return;
        if (_operator != null && !_resetDisplay) {
          _display = _format(_calculate());
        }
        _firstOperand = double.tryParse(_display);
        _operator = label;
        _expression = '${_format(_firstOperand ?? 0)} $label';
        _resetDisplay = true;
      }
    });
  }

  Widget _buildButton(String label, double size) {
    final isOperator = '÷×-+='.contains(label);
    final isFunction = 'C⌫%±'.contains(label);
    // Highlight the active operator (white circle, orange symbol)
    final isActive = isOperator && label != '=' && _operator == label && _resetDisplay;

    Color bg = _darkButton;
    Color fg = Colors.white;
    if (isOperator) {
      bg = isActive ? Colors.white : _orange;
      fg = isActive ? _orange : Colors.white;
    } else if (isFunction) {
      fg = _orange;
    }

    return SizedBox(
      width: size,
      height: size,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: bg,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _onPressed(label),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w500,
                  color: fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: const TextStyle(
                        fontSize: 24,
                        color: _orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          fontSize: 84,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final maxByWidth = constraints.maxWidth / 4;
                final maxByHeight = MediaQuery.of(context).size.height * 0.6 / 5;
                final size = maxByWidth < maxByHeight ? maxByWidth : maxByHeight;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _rows
                        .map(
                          (row) => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children:
                                row.map((l) => _buildButton(l, size)).toList(),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
