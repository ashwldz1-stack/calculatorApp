import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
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
  String _expression = '';
  String _result = '0';
  double? _operand1;
  String? _operator;
  bool _isNewOperation = true;
  final TextEditingController _controller = TextEditingController();

  void _onButtonTap(String value) {
    HapticFeedback.lightImpact();
    setState(() {
      switch (value) {
        case 'C':
          _clear();
          break;
        case '⌫':
          _backspace();
          break;
        case '=':
          _calculate();
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
          _setOperator(value);
          break;
        case '+/-':
          _negate();
          break;
        case '%':
          _percent();
          break;
        case '.':
          _addDecimal();
          break;
        default:
          _addDigit(value);
      }
    });
  }

  void _clear() {
    _expression = '';
    _result = '0';
    _operand1 = null;
    _operator = null;
    _isNewOperation = true;
  }

  void _backspace() {
    if (_isNewOperation) return;
    if (_result.length > 1) {
      _result = _result.substring(0, _result.length - 1);
    } else {
      _result = '0';
      _isNewOperation = true;
    }
  }

  void _addDigit(String digit) {
    if (_isNewOperation) {
      _result = digit;
      _isNewOperation = false;
    } else {
      if (_result == '0') {
        _result = digit;
      } else {
        _result += digit;
      }
    }
  }

  void _addDecimal() {
    if (_isNewOperation) {
      _result = '0.';
      _isNewOperation = false;
    } else if (!_result.contains('.')) {
      _result += '.';
    }
  }

  void _negate() {
    if (_result == '0') return;
    if (_result.startsWith('-')) {
      _result = _result.substring(1);
    } else {
      _result = '-$_result';
    }
  }

  void _percent() {
    double value = double.parse(_result);
    value /= 100;
    _result = _formatResult(value);
  }

  void _setOperator(String op) {
    if (_operand1 != null && _operator != null && !_isNewOperation) {
      _calculate();
    }
    _operand1 = double.parse(_result);
    _operator = op;
    _expression = '${_formatDisplay(_operand1!)} $op';
    _isNewOperation = true;
  }

  void _calculate() {
    if (_operand1 == null || _operator == null) return;

    double operand2 = double.parse(_result);
    double result;
    String opSymbol = _operator!;

    switch (_operator) {
      case '+':
        result = _operand1! + operand2;
        break;
      case '-':
        result = _operand1! - operand2;
        break;
      case '×':
        result = _operand1! * operand2;
        break;
      case '÷':
        if (operand2 == 0) {
          _result = 'Error';
          _expression = '';
          _operand1 = null;
          _operator = null;
          _isNewOperation = true;
          return;
        }
        result = _operand1! / operand2;
        break;
      default:
        return;
    }

    _expression = '${_formatDisplay(_operand1!)} $opSymbol ${_formatDisplay(operand2)} =';
    _result = _formatResult(result);
    _operand1 = null;
    _operator = null;
    _isNewOperation = true;
  }

  String _formatDisplay(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  String _formatResult(double value) {
    if (value.isNaN || value.isInfinite) {
      return 'Error';
    }
    String str = value.toStringAsFixed(10);
    str = str.replaceAll(RegExp(r'0+$'), '');
    str = str.replaceAll(RegExp(r'\.$'), '');
    return str;
  }

  Color _getButtonColor(String value) {
    switch (value) {
      case 'C':
      case '⌫':
      case '+/-':
      case '%':
        return const Color(0xFF3A3D4A);
      case '=':
        return const Color(0xFF6C63FF);
      case '+':
      case '-':
      case '×':
      case '÷':
        return const Color(0xFFFF8C42);
      default:
        return const Color(0xFF2C2F3A);
    }
  }

  Color _getTextColor(String value) {
    switch (value) {
      case 'C':
      case '⌫':
      case '+/-':
      case '%':
        return Colors.white;
      case '=':
        return Colors.white;
      case '+':
      case '-':
      case '×':
      case '÷':
        return Colors.white;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1C23),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    onPressed: () {},
                  ),
                  const Text(
                    'Calculator',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history, color: Colors.grey),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AnimatedOpacity(
                    opacity: _expression.isEmpty ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _expression,
                      style: const TextStyle(
                        fontSize: 22,
                        color: Colors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: Text(
                      _result,
                      key: ValueKey(_result),
                      style: TextStyle(
                        fontSize: _result.length > 12 ? 40 : 56,
                        color: _result == 'Error' ? Colors.redAccent : Colors.white,
                        fontWeight: FontWeight.w300,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF22242D),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildButtonRow(['C', '⌫', '%', '÷']),
                  const SizedBox(height: 12),
                  _buildButtonRow(['7', '8', '9', '×']),
                  const SizedBox(height: 12),
                  _buildButtonRow(['4', '5', '6', '-']),
                  const SizedBox(height: 12),
                  _buildButtonRow(['1', '2', '3', '+']),
                  const SizedBox(height: 12),
                  _buildBottomRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonRow(List<String> buttons) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: buttons.map((btn) => _buildButton(btn)).toList(),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildButton('+/-'),
        _buildButton('0'),
        _buildButton('.'),
        _buildButton('='),
      ],
    );
  }

  Widget _buildButton(String text) {
    final isEqual = text == '=';
    final size = isEqual ? 80.0 : 72.0;

    return GestureDetector(
      onTap: () => _onButtonTap(text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: isEqual ? size + 8 : size,
        height: size,
        decoration: BoxDecoration(
          color: _getButtonColor(text),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _getButtonColor(text).withAlpha(80),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: isEqual ? 28 : 26,
              fontWeight: isEqual ? FontWeight.w600 : FontWeight.w400,
              color: _getTextColor(text),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
