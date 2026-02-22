import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calculator_view_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Розрахунок економічного ефекту',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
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
  final _vm = CalculatorViewModel();
  late final TextEditingController _pcCtrl;
  late final TextEditingController _sigma1Ctrl;
  late final TextEditingController _sigma2Ctrl;
  late final TextEditingController _bCtrl;

  @override
  void initState() {
    super.initState();
    _pcCtrl = TextEditingController(text: _vm.pc);
    _sigma1Ctrl = TextEditingController(text: _vm.sigma1);
    _sigma2Ctrl = TextEditingController(text: _vm.sigma2);
    _bCtrl = TextEditingController(text: _vm.b);
  }

  @override
  void dispose() {
    _pcCtrl.dispose();
    _sigma1Ctrl.dispose();
    _sigma2Ctrl.dispose();
    _bCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Розрахунок економічного ефекту'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Розрахунок економічного ефекту',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              _InputField(
                label: 'Середньодобова потужність, МВт',
                controller: _pcCtrl,
                onChanged: (v) => _vm.pc = v,
              ),
              _InputField(
                label: 'Середньоквадратичне відхилення, МВт',
                controller: _sigma1Ctrl,
                onChanged: (v) => _vm.sigma1 = v,
              ),
              _InputField(
                label: 'Зменшене середньоквадратичне відхилення, МВт',
                controller: _sigma2Ctrl,
                onChanged: (v) => _vm.sigma2 = v,
              ),
              _InputField(
                label: 'Тариф, грн/кВт*год',
                controller: _bCtrl,
                onChanged: (v) => _vm.b = v,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  _vm.pc = _pcCtrl.text;
                  _vm.sigma1 = _sigma1Ctrl.text;
                  _vm.sigma2 = _sigma2Ctrl.text;
                  _vm.b = _bCtrl.text;
                  setState(() => _vm.calculate());
                },
                child: const Text('Розрахувати'),
              ),
              const SizedBox(height: 16),
              if (_vm.errorMessage != null) ...[
                Text(
                  _vm.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 8),
              ],
              if (_vm.infoMessage != null) ...[
                Text(
                  _vm.infoMessage!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(height: 8),
              ],
              if (_vm.result1 != null) ...[
                Text(
                  'Прибуток до: ${_vm.result1!.toStringAsFixed(2)} тис.грн',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
              ],
              if (_vm.result2 != null)
                Text(
                  'Прибуток після: ${_vm.result2!.toStringAsFixed(2)} тис.грн',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d.,\-]')),
        ],
      ),
    );
  }
}
