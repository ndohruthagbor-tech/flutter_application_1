// Simple scientific calculator logic for expression evaluation.
// Supports: + - * / ^, parentheses, functions: sin, cos, tan, asin, acos, atan,
// ln (natural log), log (base 10), sqrt, abs, exp, factorial (!), and constants pi,e.
// Also supports degree/radian mode for trig functions.

import 'dart:math' as math;

class Calculator {
	bool degrees = false;

	void setDegrees(bool value) {
		degrees = value;
	}

	double evaluate(String expr) {
		final tokens = _tokenize(expr);
		final rpn = _toRPN(tokens);
		return _evalRPN(rpn);
	}

	// Tokenization
	List<String> _tokenize(String s) {
		final tokens = <String>[];
		final buffer = StringBuffer();
		int i = 0;
		while (i < s.length) {
			final ch = s[i];
			if (ch == ' ' || ch == '\t' || ch == '\n') {
				i++;
				continue;
			}
			if (_isOperatorChar(ch) || ch == '(' || ch == ')') {
				if (buffer.isNotEmpty) {
					tokens.add(buffer.toString());
					buffer.clear();
				}
				// treat factorial as postfix operator '!'
				tokens.add(ch);
				i++;
				continue;
			}
			// functions and numbers and constants
			buffer.write(ch);
			i++;
		}
		if (buffer.isNotEmpty) tokens.add(buffer.toString());
		// Merge multi-char operators like '!=' etc are not needed here.
		// But we should split tokens like "2sin(30)" into [2, *, sin, (, 30, )]
		return _postProcessTokens(tokens);
	}

	bool _isOperatorChar(String ch) {
		return ch == '+' || ch == '-' || ch == '*' || ch == '/' || ch == '^' || ch == '!';
	}

	List<String> _postProcessTokens(List<String> raw) {
		final out = <String>[];
		for (var i = 0; i < raw.length; i++) {
			final t = raw[i];
			if (t.contains(RegExp(r'[A-Za-z]'))) {
				// functions or constants possibly attached to numbers, e.g. 2sin -> 2 * sin
				if (out.isNotEmpty) {
					final prev = out.last;
					if (_looksLikeNumber(prev) || prev == ')' || prev == '!') {
						out.add('*');
					}
				}
				out.add(t);
			} else if (t.contains(',')) {
				// ignore commas (if any)
				final parts = t.split(',');
				for (var p in parts) {
					if (p.isNotEmpty) out.add(p);
				}
			} else {
				// t may be like "2("
				final match = RegExp(r"^([0-9.]+)\($").firstMatch(t);
				if (match != null) {
					out.add(match.group(1)!);
					out.add('*');
					out.add('(');
				} else {
					out.add(t);
				}
			}
		}
		// Further split tokens that contain numbers+letters (e.g., "30deg") - not expected
		final finalTokens = <String>[];
		for (var tkn in out) {
			if (tkn.length > 1 && RegExp(r'^[0-9.]').hasMatch(tkn) && RegExp(r'[A-Za-z]').hasMatch(tkn)) {
				// split into number and word
				final m = RegExp(r'^([0-9.]+)([A-Za-z]+)\$').firstMatch(tkn);
				if (m != null) {
					finalTokens.add(m.group(1)!);
					finalTokens.add(m.group(2)!);
					continue;
				}
			}
			finalTokens.add(tkn);
		}
		return finalTokens;
	}

	bool _looksLikeNumber(String s) => RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(s);

	// Shunting-yard to RPN
	List<String> _toRPN(List<String> tokens) {
		final output = <String>[];
		final ops = <String>[];

		for (var i = 0; i < tokens.length; i++) {
			final token = tokens[i];
			if (_looksLikeNumber(token) || _isConstant(token)) {
				output.add(token);
			} else if (_isFunction(token)) {
				ops.add(token);
			} else if (_isOperator(token)) {
				while (ops.isNotEmpty && _isOperator(ops.last) &&
						((_isLeftAssoc(token) && _prec(token) <= _prec(ops.last)) ||
								(!_isLeftAssoc(token) && _prec(token) < _prec(ops.last)))) {
					output.add(ops.removeLast());
				}
				ops.add(token);
			} else if (token == '(') {
				ops.add(token);
			} else if (token == ')') {
				while (ops.isNotEmpty && ops.last != '(') output.add(ops.removeLast());
				if (ops.isNotEmpty && ops.last == '(') ops.removeLast();
				if (ops.isNotEmpty && _isFunction(ops.last)) output.add(ops.removeLast());
			} else {
				// unknown token: treat as function name
				ops.add(token);
			}
		}
		while (ops.isNotEmpty) output.add(ops.removeLast());
		return output;
	}

	bool _isConstant(String t) => t.toLowerCase() == 'pi' || t.toLowerCase() == 'e';

	bool _isFunction(String t) {
		final name = t.toLowerCase();
		const funcs = ['sin','cos','tan','asin','acos','atan','ln','log','sqrt','abs','exp'];
		return funcs.contains(name);
	}

	bool _isOperator(String t) => ['+','-','*','/','^','!'].contains(t);

	int _prec(String op) {
		switch (op) {
			case '+':
			case '-':
				return 2;
			case '*':
			case '/':
				return 3;
			case '^':
				return 4;
			case '!':
				return 5;
		}
		return 0;
	}

	bool _isLeftAssoc(String op) {
		// ^ is right-assoc
		return op != '^' && op != '!';
	}

	double _evalRPN(List<String> rpn) {
		final stack = <double>[];
		for (var token in rpn) {
			if (_looksLikeNumber(token)) {
				stack.add(double.parse(token));
			} else if (_isConstant(token)) {
				if (token.toLowerCase() == 'pi') stack.add(math.pi);
				if (token.toLowerCase() == 'e') stack.add(math.e);
			} else if (_isFunction(token)) {
				if (stack.isEmpty) throw FormatException('Missing argument for function $token');
				final a = stack.removeLast();
				stack.add(_applyFunction(token.toLowerCase(), a));
			} else if (_isOperator(token)) {
				if (token == '!') {
					if (stack.isEmpty) throw FormatException('Missing argument for factorial');
					final a = stack.removeLast();
					stack.add(_factorial(a));
					continue;
				}
				if (stack.length < 2) throw FormatException('Missing operands for $token');
				final b = stack.removeLast();
				final a = stack.removeLast();
				stack.add(_applyOp(a, b, token));
			} else {
				// unknown token -> try parse
				throw FormatException('Unknown token: $token');
			}
		}
		if (stack.length != 1) throw FormatException('Invalid expression');
		return stack.first;
	}

	double _applyOp(double a, double b, String op) {
		switch (op) {
			case '+': return a + b;
			case '-': return a - b;
			case '*': return a * b;
			case '/': return a / b;
			case '^': return math.pow(a, b).toDouble();
		}
		throw FormatException('Unknown operator $op');
	}

	double _applyFunction(String name, double x) {
		double toRad(double v) => degrees ? v * math.pi / 180.0 : v;
		double fromRad(double v) => degrees ? v * 180.0 / math.pi : v;

		switch (name) {
			case 'sin': return math.sin(toRad(x));
			case 'cos': return math.cos(toRad(x));
			case 'tan': return math.tan(toRad(x));
			case 'asin': return fromRad(math.asin(x));
			case 'acos': return fromRad(math.acos(x));
			case 'atan': return fromRad(math.atan(x));
			case 'ln': return math.log(x);
			case 'log': return math.log(x) / math.ln10;
			case 'sqrt': return math.sqrt(x);
			case 'abs': return x.abs();
			case 'exp': return math.exp(x);
		}
		throw FormatException('Unknown function $name');
	}

	double _factorial(double x) {
		// support non-negative integers only
		if (x < 0) throw RangeError('Factorial of negative number');
		final n = x.round();
		if ((n - x).abs() > 1e-12) throw RangeError('Factorial only for integers');
		// simple iterative factorial, guard overflow by using double
		double res = 1.0;
		for (var i = 2; i <= n; i++) res *= i;
		return res;
	}
}

