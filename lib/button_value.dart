class Btn {
  // Basic operations
  static const String del = "DEL";
  static const String clr = "CLR";
  static const String per = "%";
  static const String multiply = "×";
  static const String divide = "÷";
  static const String add = "+";
  static const String subtract = "-";
  static const String calculate = "=";
  static const String dot = ".";

  // Scientific functions
  static const String sin = "sin";
  static const String cos = "cos";
  static const String tan = "tan";
  static const String arcsin = "sin⁻¹";
  static const String arccos = "cos⁻¹";
  static const String arctan = "tan⁻¹";
  static const String log = "log";
  static const String ln = "ln";
  static const String sqrt = "√";
  static const String power = "^";
  static const String pi = "π";
  static const String e_const = "e";
  static const String fact = "n!";
  static const String square = "x²";
  static const String cube = "x³";
  static const String tenPower = "10ˣ";
  static const String reciprocal = "1/x";

  // Numbers
  static const String n0 = "0";
  static const String n1 = "1";
  static const String n2 = "2";
  static const String n3 = "3";
  static const String n4 = "4";
  static const String n5 = "5";
  static const String n6 = "6";
  static const String n7 = "7";
  static const String n8 = "8";
  static const String n9 = "9";

  // Button layout for scientific calculator
  static const List<String> buttonValues = [
    del, clr, sqrt, power,
    sin, cos, tan, pi,
    arcsin, arccos, arctan, e_const,
    log, ln, fact, reciprocal,
    square, cube, tenPower, per,
    n7, n8, n9, divide,
    n4, n5, n6, multiply,
    n1, n2, n3, subtract,
    n0, dot, calculate, add,
  ];
}