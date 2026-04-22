import 'dart:math';
import 'package:calculator_app/button_value.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String expression = "";
  String result = "0";
  List<Map<String, String>> history = [];
  bool isScientificMode = true;

  // Speech to text
  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _voiceText = "";

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    // Initialize with proper error handling
    bool available = await _speech.initialize(
      onStatus: (status) {
        print('Speech status: $status');
        if (status == 'notAvailable') {
          _showErrorSnackBar('Speech recognition not available on this device');
        }
      },
      onError: (error) {
        print('Speech error: $error');
        setState(() {
          _isListening = false;
        });
        _showErrorSnackBar('Error: ${error.errorMsg}');
      },
    );

    if (!available && mounted) {
      _showErrorSnackBar('Speech recognition is not available');
    }
  }

  void _startListening() async {
    // Request permission and start listening
    bool available = await _speech.initialize();

    if (!available) {
      _showErrorSnackBar('Speech recognition not available');
      return;
    }

    bool isListening = await _speech.listen(
      onResult: (result) {
        setState(() {
          _voiceText = result.recognizedWords;
          _processVoiceInput(_voiceText);
        });
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 2),
      partialResults: true,
      localeId: 'en_US',
      onSoundLevelChange: (level) {
        // Optional: Use this for visual feedback
        print('Sound level: $level');
      },
    );

    setState(() {
      _isListening = isListening;
    });

    if (!isListening && mounted) {
      _showErrorSnackBar('Could not start listening. Please check microphone permission.');
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _processVoiceInput(String voiceText) {
    String command = voiceText.toLowerCase().trim();
    print('Processing voice: $command'); // Debug log

    // Clear any existing partial expression when voice starts
    if (_voiceText.isNotEmpty) {
      setState(() {
        expression = "";
      });
    }

    // Parse natural language commands
    if (command.contains('clear') || command.contains('reset')) {
      _clearAll();
      _showSnackBar('Cleared all');
    }
    else if (command.contains('equals') || command.contains('calculate') || command == '=') {
      _calculateResult();
    }
    else if (command.contains('delete') || command.contains('backspace')) {
      _delete();
    }
    else {
      // Convert natural language to calculator symbols
      String processedCommand = command
          .replaceAll('plus', '+')
          .replaceAll('add', '+')
          .replaceAll('minus', '-')
          .replaceAll('subtract', '-')
          .replaceAll('times', '×')
          .replaceAll('multiply', '×')
          .replaceAll('divided by', '÷')
          .replaceAll('divide', '÷')
          .replaceAll('percent', '%')
          .replaceAll('point', '.')
          .replaceAll('dot', '.');

      // Extract numbers and operators
      RegExp exp = RegExp(r'(\d+(?:\.\d+)?|[+\-×÷%])');
      Iterable<Match> matches = exp.allMatches(processedCommand);

      for (var match in matches) {
        String value = match.group(0)!;
        _appendValue(value);
      }

      _showSnackBar('Recognized: "$voiceText"');
    }

    setState(() {
      _voiceText = "";
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isWeb = screenSize.width > 600;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Mode Toggle and Voice Status
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isScientificMode ? "Scientific Mode" : "Basic Mode",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      // Voice Input Button with visual feedback
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                              color: _isListening ? Colors.red : Colors.white,
                              size: 28,
                            ),
                            onPressed: _isListening ? _stopListening : _startListening,
                          ),
                          if (_isListening)
                            Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.history),
                        onPressed: _showHistory,
                      ),
                      Switch(
                        value: isScientificMode,
                        onChanged: (value) {
                          setState(() {
                            isScientificMode = value;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Voice status indicator
            if (_isListening)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Listening... Speak now',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                ),
              ),

            // Expression Display
            Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    expression.isEmpty ? "0" : expression,
                    style: const TextStyle(
                      fontSize: 30,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    result,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Buttons
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (isScientificMode)
                      _buildScientificButtons(screenSize, isWeb),
                    _buildBasicButtons(screenSize, isWeb),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScientificButtons(Size screenSize, bool isWeb) {
    List<String> sciButtons = [
      Btn.sin, Btn.cos, Btn.tan, Btn.pi,
      Btn.arcsin, Btn.arccos, Btn.arctan, Btn.e_const,
      Btn.log, Btn.ln, Btn.fact, Btn.reciprocal,
      Btn.square, Btn.cube, Btn.tenPower, Btn.sqrt,
    ];

    return Wrap(
      children: sciButtons.map((value) => SizedBox(
        width: screenSize.width / (isWeb ? 6 : 4),
        height: screenSize.width / (isWeb ? 8 : 6),
        child: _buildButton(value, isScientific: true),
      )).toList(),
    );
  }

  Widget _buildBasicButtons(Size screenSize, bool isWeb) {
    List<String> basicButtons = [
      Btn.del, Btn.clr, Btn.per, Btn.divide,
      Btn.n7, Btn.n8, Btn.n9, Btn.multiply,
      Btn.n4, Btn.n5, Btn.n6, Btn.subtract,
      Btn.n1, Btn.n2, Btn.n3, Btn.add,
      Btn.n0, Btn.dot, Btn.calculate,
    ];

    return Wrap(
      children: basicButtons.map((value) => SizedBox(
        width: value == Btn.n0 ? screenSize.width / (isWeb ? 3 : 2) : screenSize.width / (isWeb ? 6 : 4),
        height: screenSize.width / (isWeb ? 8 : 6),
        child: _buildButton(value),
      )).toList(),
    );
  }

  Widget _buildButton(String value, {bool isScientific = false}) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Material(
        color: _getButtonColor(value, isScientific),
        clipBehavior: Clip.hardEdge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: () => _onButtonTap(value, isScientific),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isScientific ? 14 : 24,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getButtonColor(String value, bool isScientific) {
    if (isScientific) return Colors.purple.shade900;
    if ([Btn.calculate].contains(value)) return Colors.green;
    if ([Btn.del, Btn.clr].contains(value)) return Colors.red;
    if ([Btn.per, Btn.multiply, Btn.add, Btn.subtract, Btn.divide].contains(value)) {
      return Colors.orange;
    }
    return Colors.grey.shade800;
  }

  void _onButtonTap(String value, bool isScientific) {
    if (isScientific) {
      _handleScientificOperation(value);
    } else {
      if (value == Btn.calculate) {
        _calculateResult();
      } else if (value == Btn.del) {
        _delete();
      } else if (value == Btn.clr) {
        _clearAll();
      } else {
        _appendValue(value);
      }
    }
    setState(() {});
  }

  void _handleScientificOperation(String operation) {
    // Agar koi expression likha hai toh pehle calculate karo
    if (expression.isNotEmpty) {
      _calculateResult();
    }

    double currentValue = double.tryParse(result) ?? 0;
    double newValue = 0;
    String newExpression = "";

    try {
      switch (operation) {
        case Btn.sin:
          newValue = sin(currentValue * pi / 180);
          newExpression = "sin($currentValue)";
          break;
        case Btn.cos:
          newValue = cos(currentValue * pi / 180);
          newExpression = "cos($currentValue)";
          break;
        case Btn.tan:
          newValue = tan(currentValue * pi / 180);
          newExpression = "tan($currentValue)";
          break;
        case Btn.arcsin:
          if (currentValue >= -1 && currentValue <= 1) {
            newValue = asin(currentValue) * 180 / pi;
            newExpression = "sin⁻¹($currentValue)";
          } else {
            setState(() {
              result = "Error (out of range)";
            });
            return;
          }
          break;
        case Btn.arccos:
          if (currentValue >= -1 && currentValue <= 1) {
            newValue = acos(currentValue) * 180 / pi;
            newExpression = "cos⁻¹($currentValue)";
          } else {
            setState(() {
              result = "Error (out of range)";
            });
            return;
          }
          break;
        case Btn.arctan:
          newValue = atan(currentValue) * 180 / pi;
          newExpression = "tan⁻¹($currentValue)";
          break;
        case Btn.log:
          if (currentValue > 0) {
            newValue = log(currentValue) / ln10;
            newExpression = "log($currentValue)";
          } else {
            setState(() {
              result = "Error (log of ≤0)";
            });
            return;
          }
          break;
        case Btn.ln:
          if (currentValue > 0) {
            newValue = log(currentValue);
            newExpression = "ln($currentValue)";
          } else {
            setState(() {
              result = "Error (ln of ≤0)";
            });
            return;
          }
          break;
        case Btn.sqrt:
          if (currentValue >= 0) {
            newValue = sqrt(currentValue);
            newExpression = "√($currentValue)";
          } else {
            setState(() {
              result = "Error (negative sqrt)";
            });
            return;
          }
          break;
        case Btn.square:
          newValue = currentValue * currentValue;
          newExpression = "$currentValue²";
          break;
        case Btn.cube:
          newValue = currentValue * currentValue * currentValue;
          newExpression = "$currentValue³";
          break;
        case Btn.fact:
          if (currentValue >= 0 && currentValue <= 170 && currentValue == currentValue.toInt()) {
            newValue = _factorial(currentValue.toInt()).toDouble();
            newExpression = "$currentValue!";
          } else {
            setState(() {
              result = "Error (invalid factorial)";
            });
            return;
          }
          break;
        case Btn.reciprocal:
          if (currentValue != 0) {
            newValue = 1 / currentValue;
            newExpression = "1/$currentValue";
          } else {
            setState(() {
              result = "Error (divide by zero)";
            });
            return;
          }
          break;
        case Btn.tenPower:
          newValue = pow(10, currentValue).toDouble();
          newExpression = "10^$currentValue";
          break;
        case Btn.pi:
          newValue = pi;
          newExpression = "π";
          break;
        case Btn.e_const:
          newValue = e;
          newExpression = "e";
          break;
        default:
          return;
      }

      // Format result (remove .0 if needed)
      String newResult = newValue.toString();
      if (newResult.contains('.')) {
        // Limit to 10 decimal places
        newResult = newValue.toStringAsFixed(10).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      }

      setState(() {
        result = newResult;
        _addToHistory(newExpression, newResult);
        expression = "";
      });

    } catch (e) {
      setState(() {
        result = "Error";
      });
    }
  }

  int _factorial(int n) {
    if (n <= 1) return 1;
    return n * _factorial(n - 1);
  }

  void _calculateResult() {
    if (expression.isEmpty) return;

    try {
      String expr = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('%', '/100');

      final calculatedResult = _evaluateExpression(expr);
      String resultStr = calculatedResult.toString();

      if (resultStr.endsWith(".0")) {
        resultStr = resultStr.substring(0, resultStr.length - 2);
      }

      setState(() {
        result = resultStr;
        _addToHistory(expression, result);
        expression = "";
      });
    } catch (e) {
      setState(() {
        result = "Error";
      });
    }
  }

  double _evaluateExpression(String expression) {
    // Support for % sign
    String expr = expression.replaceAll('×', '*').replaceAll('÷', '/');

    // Handle percentage
    if (expr.contains('%')) {
      expr = expr.replaceAll('%', '/100');
    }

    // Simple evaluation with order of operations
    // First handle multiplication and division
    List<String> addParts = expr.split(RegExp(r'(?=[+\-])'));

    double result = 0;
    String currentOp = "+";

    for (String part in addParts) {
      if (part.isEmpty) continue;

      String op = "+";
      String numStr = part;

      if (part.startsWith('+') || part.startsWith('-')) {
        op = part[0];
        numStr = part.substring(1);
      }

      // Handle multiplication and division in this part
      double value = _evaluateMulDiv(numStr);

      if (op == '+') {
        result += value;
      } else if (op == '-') {
        result -= value;
      }
    }

    return result;
  }

  double _evaluateMulDiv(String expression) {
    List<String> parts = expression.split(RegExp(r'([*/])'));
    List<String> operators = expression.split(RegExp(r'[0-9.]+')).where((op) => op.isNotEmpty).toList();

    if (parts.isEmpty) return 0;

    double value = double.parse(parts[0]);

    for (int i = 0; i < operators.length && i + 1 < parts.length; i++) {
      double next = double.parse(parts[i + 1]);
      if (operators[i] == '*') {
        value *= next;
      } else if (operators[i] == '/') {
        if (next != 0) {
          value /= next;
        } else {
          throw Exception("Division by zero");
        }
      }
    }

    return value;
  }

  void _appendValue(String value) {
    if (value == Btn.dot && expression.contains(Btn.dot)) return;
    setState(() {
      expression += value;
    });
  }

  void _delete() {
    setState(() {
      if (expression.isNotEmpty) {
        expression = expression.substring(0, expression.length - 1);
      }
    });
  }

  void _clearAll() {
    setState(() {
      expression = "";
      result = "0";
    });
  }

  void _addToHistory(String expr, String res) {
    history.insert(0, {"expression": expr, "result": res});
    if (history.length > 15) {
      history.removeLast();
    }
  }

  void _showHistory() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.6,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                "History (Last 15)",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              Expanded(
                child: history.isEmpty
                    ? const Center(child: Text("No history yet"))
                    : ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(history[index]["expression"]!),
                      subtitle: Text("= ${history[index]["result"]!}"),
                      onTap: () {
                        setState(() {
                          result = history[index]["result"]!;
                          expression = "";
                          Navigator.pop(context);
                        });
                      },
                    );
                  },
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    history.clear();
                    Navigator.pop(context);
                  });
                },
                child: const Text("Clear History"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }
}