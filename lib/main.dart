import 'package:flutter/material.dart';
import 'calculator.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scientific Calculator',
      theme: ThemeData(primarySwatch: Colors.indigo),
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
  final Calculator calc = Calculator();
  String _expr = '';
  String _result = '';

  void _append(String s) {
    setState(() {
      _expr += s;
      _result = '';
    });
  }

  void _clear() {
    setState(() {
      _expr = '';
      _result = '';
    });
  }

  void _backspace() {
    setState(() {
      if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
      _result = '';
    });
  }

  void _eval() {
    setState(() {
      try {
        final res = calc.evaluate(_expr.replaceAll('×', '*').replaceAll('÷', '/'));
        _result = res.toString();
      } catch (e) {
        _result = 'Error';
      }
    });
  }

  Widget _button(String label, {Color? color, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.grey[200],
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 18.0),
        ),
        onPressed: onTap ?? () => _append(label),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      '7','8','9','/','sqrt','C',
      '4','5','6','*','^','DEL',
      '1','2','3','-','(',')',
      '0','.','=','+','pi','e',
      'sin','cos','tan','ln','log','!'
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        actions: [
          Row(children: [
            const Text('DEG', style: TextStyle(fontSize: 14)),
            Switch(
              value: calc.degrees,
              onChanged: (v) => setState(() => calc.setDegrees(v)),
            ),
            const Text('RAD', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 8),
          ])
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 0,
            child: Container(
              width: double.infinity,
              color: Colors.black,
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(_expr, style: const TextStyle(color: Colors.white, fontSize: 24)),
                  ),
                  const SizedBox(height: 8),
                  Text(_result, style: const TextStyle(color: Colors.greenAccent, fontSize: 20)),
                ],
              ),
            ),
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 6,
              padding: const EdgeInsets.all(8.0),
              childAspectRatio: 1.1,
              children: buttons.map((label) {
                if (label == 'C') return _button(label, color: Colors.orange, onTap: _clear);
                if (label == 'DEL') return _button(label, color: Colors.orange, onTap: _backspace);
                if (label == '=') return _button(label, color: Colors.lightBlue, onTap: _eval);
                if (label == 'pi') return _button('pi', onTap: () => _append('pi'));
                if (label == 'e') return _button('e', onTap: () => _append('e'));
                if (label == 'sqrt') return _button('sqrt', onTap: () => _append('sqrt('));
                if (label == 'sin' || label == 'cos' || label == 'tan' || label == 'ln' || label == 'log') {
                  return _button(label, onTap: () => _append('${label}('));
                }
                if (label == '!') return _button('!', onTap: () => _append('!'));
                return _button(label, onTap: () => _append(label));
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
