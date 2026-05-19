import 'package:flutter/material.dart';

class CalculatorView extends StatefulWidget {
  const CalculatorView({super.key});

  @override
  State<CalculatorView> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorView> {
  static const List<String> _buttons = [
    'C',
    '*',
    '/',
    '<-',
    '1',
    '2',
    '3',
    '+',
    '4',
    '5',
    '6',
    '-',
    '7',
    '8',
    '9',
    '*',
    '%',
    '0',
    '.',
    '=',
  ];

  String _display = '';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _shouldReset = false;

  void _onPressed(String label) {
    setState(() {
      if (label == 'C') {
        _display = '';
        _expression = '';
        _firstOperand = null;
        _operator = null;
        _shouldReset = false;
      } else if (label == '<-') {
        if (_display.isNotEmpty) {
          _display = _display.substring(0, _display.length - 1);
        }
      } else if (label == '=') {
        if (_firstOperand != null && _operator != null && _display.isNotEmpty) {
          final second = double.tryParse(_display) ?? 0;
          double result;
          switch (_operator) {
            case '+':
              result = _firstOperand! + second;
              break;
            case '-':
              result = _firstOperand! - second;
              break;
            case '*':
              result = _firstOperand! * second;
              break;
            case '/':
              result = second != 0 ? _firstOperand! / second : 0;
              break;
            case '%':
              result = _firstOperand! % second;
              break;
            default:
              return;
          }
          _expression = '$_firstOperand $_operator $second =';
          _display = result % 1 == 0
              ? result.toInt().toString()
              : result.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '');
          _firstOperand = null;
          _operator = null;
          _shouldReset = true;
        }
      } else if ('+-*/%'.contains(label) && label != '.') {
        if (_display.isNotEmpty) {
          _firstOperand = double.tryParse(_display);
          _operator = label;
          _expression = '$_display $label';
          _shouldReset = true;
        }
      } else if (label == '.') {
        if (_shouldReset) {
          _display = '0.';
          _shouldReset = false;
        } else if (!_display.contains('.')) {
          _display = _display.isEmpty ? '0.' : '$_display.';
        }
      } else {
        // digits
        if (_shouldReset) {
          _display = label;
          _shouldReset = false;
        } else {
          _display = _display == '0' ? label : '$_display$label';
        }
      }
    });
  }

  Color _buttonColor(String label) {
    if (label == '=') return Colors.blue;
    if ('C<-+-*/%/'.contains(label) && label != '.') {
      return const Color(0xFFD6E4F0);
    }
    return const Color(0xFFEDEDED);
  }

  Color _textColor(String label) {
    if (label == '=') return Colors.white;
    if ('C<-+-*/%/'.contains(label) && label != '.') return Colors.blue;
    return Colors.black;
  }

  String _displayLabel(String label) {
    if (label == '<-') return '←';
    return label;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator App'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _expression,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _display.isEmpty ? '0' : _display,
                    style: const TextStyle(fontSize: 28, color: Colors.black),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Button grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
                children: [
                  for (final label in _buttons)
                    ElevatedButton(
                      onPressed: () => _onPressed(label),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _buttonColor(label),
                        foregroundColor: _textColor(label),
                        elevation: 1,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: Text(
                        _displayLabel(label),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
