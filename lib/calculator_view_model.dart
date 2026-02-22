import 'dart:math';

/// Модель екрану калькулятора економічного ефекту.
class CalculatorViewModel {
  String pc = '';
  String sigma1 = '';
  String sigma2 = '';
  String b = '';

  double? result1;
  double? result2;

  String? errorMessage;
  String? infoMessage;

  static double? _parseDouble(String s) {
    final normalized = s.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  /// Щільність нормального розподілу.
  static double _normalPdf(double p, double sigma, double pc) {
    if (sigma <= 0.0) return 0.0;
    final z = p - pc;
    return (1.0 / (sigma * sqrt(2.0 * pi))) *
        exp(-(z * z) / (2.0 * sigma * sigma));
  }

  /// Інтегрування трапеціями.
  static double _trap(double Function(double) f, double a, double b, int n) {
    final h = (b - a) / n;
    double sum = 0.5 * (f(a) + f(b));
    double x = a + h;
    for (int i = 1; i < n; i++) {
      sum += f(x);
      x += h;
    }
    return sum * h;
  }

  /// Адаптивне інтегрування трапеціями з контролем точності.
  static double _integrateAdaptive(
    double Function(double) f,
    double a,
    double b, {
    int initialN = 128,
    int maxN = 1 << 20,
    double relTol = 1e-6,
    double absTol = 1e-12,
  }) {
    int n = initialN % 2 == 0 ? initialN : initialN + 1;
    double prev = _trap(f, a, b, n);
    while (n < maxN) {
      n *= 2;
      final cur = _trap(f, a, b, n);
      final err = (cur - prev).abs();
      final scale = max(1.0, cur.abs());
      if (err <= absTol + relTol * scale) return cur;
      prev = cur;
    }
    return prev;
  }

  void calculate() {
    errorMessage = null;
    infoMessage = null;
    result1 = null;
    result2 = null;

    final pcVal = _parseDouble(pc);
    final s1 = _parseDouble(sigma1);
    final s2 = _parseDouble(sigma2);
    final bVal = _parseDouble(b);

    if (pcVal == null || s1 == null || s2 == null || bVal == null) {
      errorMessage =
          'Перевірте введені значення: очікуються числа. Десятковий роздільник — крапка або кома.';
      return;
    }
    if (pcVal <= 0.0) {
      errorMessage = 'Pc має бути > 0.';
      return;
    }
    if (s1 <= 0.0 || s2 <= 0.0) {
      errorMessage = 'sigma1 і sigma2 мають бути > 0.';
      return;
    }

    final a = pcVal * 0.95;
    final c = pcVal * 1.05;

    // qW1
    final qW1 = _integrateAdaptive((p) => _normalPdf(p, s1, pcVal), a, c);
    final w1 = pcVal * 24.0 * qW1;
    final p1 = w1 * bVal;
    final w2 = pcVal * 24.0 * (1.0 - qW1);
    final sh1 = w2 * bVal;
    result1 = p1 - sh1;

    // qW2
    final qW2 = _integrateAdaptive((p) => _normalPdf(p, s2, pcVal), a, c);
    final w3 = pcVal * 24.0 * qW2;
    final p2 = w3 * bVal;
    final w4 = pcVal * 24.0 * (1.0 - qW2);
    final sh2 = w4 * bVal;
    result2 = p2 - sh2;

    infoMessage = 'Обчислення виконано.';
  }
}
