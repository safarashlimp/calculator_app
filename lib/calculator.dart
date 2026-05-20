double add(double a, double b) => a + b;
double substract(double a, double b) => a - b;
double multiply(double a, double b) => a * b;

//return null if devided by zero
double? divide(double a, double b) => b == 0 ? null : a / b;

double? calculate(double a, double b, String operation) {
  switch (operation) {
    case '+':
      return add(a, b);
    case '-':
      return substract(a, b);
    case 'x':
      return multiply(a, b);
    case '÷':
      return divide(a, b);
    default:
      return null;
  }
}
