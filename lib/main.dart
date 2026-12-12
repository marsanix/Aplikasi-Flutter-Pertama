import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kalkulator',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        fontFamily: 'Roboto',
        useMaterial3: true,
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
  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _waitingForSecondOperand = false;
  bool _justEvaluated = false;
  bool _hasError = false;

  static const _buttonRows = [
    ['AC', '±', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  void _onButtonPressed(String label) {
    if (label == 'AC') {
      _clear();
      return;
    }

    if (_hasError) {
      if (!_isDigit(label) && label != '.') return;
      _clear();
    }

    if (_isDigit(label)) {
      _inputDigit(label);
    } else {
      switch (label) {
        case '.':
          _inputDecimalPoint();
          break;
        case '±':
          _toggleSign();
          break;
        case '%':
          _convertToPercent();
          break;
        case '+':
        case '−':
        case '×':
        case '÷':
          _chooseOperator(label);
          break;
        case '=':
          _calculateResult();
          break;
      }
    }
  }

  bool _isDigit(String label) => int.tryParse(label) != null;

  void _inputDigit(String digit) {
    setState(() {
      if (_justEvaluated) {
        _firstOperand = null;
        _operator = null;
        _expression = '';
        _display = digit;
        _justEvaluated = false;
        return;
      }

      if (_waitingForSecondOperand) {
        _display = digit;
        _waitingForSecondOperand = false;
      } else if (_display == '0') {
        _display = digit;
      } else if (_display == '-0') {
        _display = digit == '0' ? '0' : '-$digit';
      } else {
        _display += digit;
      }
    });
  }

  void _inputDecimalPoint() {
    setState(() {
      if (_justEvaluated) {
        _display = '0.';
        _justEvaluated = false;
        return;
      }

      if (_waitingForSecondOperand) {
        _display = '0.';
        _waitingForSecondOperand = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _chooseOperator(String operator) {
    final currentValue = double.parse(_display);

    setState(() {
      if (_operator != null && !_waitingForSecondOperand) {
        final result = _calculate(_firstOperand!, currentValue, _operator!);
        if (result == null) {
          _showError();
          return;
        }
        _firstOperand = result;
        _display = _formatNumber(result);
      } else {
        _firstOperand = currentValue;
      }

      _operator = operator;
      _waitingForSecondOperand = true;
      _justEvaluated = false;
      _expression = '${_formatNumber(_firstOperand!)} $operator';
    });
  }

  void _calculateResult() {
    if (_operator == null ||
        _firstOperand == null ||
        _waitingForSecondOperand) {
      return;
    }

    final secondOperand = double.parse(_display);
    final result = _calculate(_firstOperand!, secondOperand, _operator!);

    setState(() {
      if (result == null) {
        _showError();
        return;
      }

      _expression =
          '${_formatNumber(_firstOperand!)} $_operator ${_formatNumber(secondOperand)} =';
      _display = _formatNumber(result);
      _firstOperand = null;
      _operator = null;
      _justEvaluated = true;
    });
  }

  double? _calculate(double first, double second, String operator) {
    switch (operator) {
      case '+':
        return first + second;
      case '−':
        return first - second;
      case '×':
        return first * second;
      case '÷':
        return second == 0 ? null : first / second;
      default:
        return null;
    }
  }

  void _toggleSign() {
    if (_display == '0') return;

    setState(() {
      if (_waitingForSecondOperand) {
        _display = '-0';
        _waitingForSecondOperand = false;
      } else {
        _display = _display.startsWith('-')
            ? _display.substring(1)
            : '-$_display';
      }
      _justEvaluated = false;
    });
  }

  void _convertToPercent() {
    setState(() {
      _display = _formatNumber(double.parse(_display) / 100);
      _justEvaluated = false;
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _expression = '';
      _firstOperand = null;
      _operator = null;
      _waitingForSecondOperand = false;
      _justEvaluated = false;
      _hasError = false;
    });
  }

  void _showError() {
    _display = 'Error';
    _expression = 'Tidak dapat membagi dengan nol';
    _firstOperand = null;
    _operator = null;
    _waitingForSecondOperand = false;
    _justEvaluated = false;
    _hasError = true;
  }

  String _formatNumber(double number) {
    if (number == 0) return '0';

    final formatted = number.toStringAsPrecision(10);
    if (!formatted.contains('.') || formatted.contains('e')) return formatted;
    return formatted
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            constraints: const BoxConstraints(maxWidth: 440, maxHeight: 850),
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF151B23),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                _buildHeader(),
                Expanded(flex: 2, child: _buildDisplay()),
                Expanded(flex: 5, child: _buildKeypad()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(
          Icons.calculate_outlined,
          color: Color(0xFF91D7B5),
          size: 22,
        ),
        const SizedBox(width: 10),
        Text(
          'KALKULATOR',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildDisplay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SizedBox(
          height: 28,
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              _expression,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF8A96A3), fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            alignment: Alignment.centerRight,
            fit: BoxFit.scaleDown,
            child: Text(
              _display,
              key: const Key('calculator_display'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 56,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        for (final row in _buttonRows)
          Expanded(
            child: Row(
              children: [
                for (final label in row)
                  Expanded(
                    flex: label == '0' ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: _buildButton(label),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildButton(String label) {
    final isOperator = ['÷', '×', '−', '+'].contains(label);
    final isUtility = ['AC', '±', '%'].contains(label);
    final isEquals = label == '=';

    final backgroundColor = isEquals
        ? const Color(0xFF91D7B5)
        : isOperator
        ? const Color(0xFF263B35)
        : isUtility
        ? const Color(0xFF26313C)
        : const Color(0xFF1D252F);
    final foregroundColor = isEquals ? const Color(0xFF10241B) : Colors.white;

    return SizedBox.expand(
      child: ElevatedButton(
        key: Key('button_$label'),
        onPressed: () => _onButtonPressed(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: isUtility ? 18 : 24,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
