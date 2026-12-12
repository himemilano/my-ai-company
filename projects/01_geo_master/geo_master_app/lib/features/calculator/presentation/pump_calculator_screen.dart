import 'package:flutter/material.dart';
import '../domain/pump_calculator.dart';

class PumpCalculatorScreen extends StatefulWidget {
  static const routeName = '/calculator/pump';

  const PumpCalculatorScreen({super.key});

  @override
  State<PumpCalculatorScreen> createState() => _PumpCalculatorScreenState();
}

class _PumpCalculatorScreenState extends State<PumpCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pressureController = TextEditingController(text: '2.0');
  final _flowRateController = TextEditingController(text: '40.0');

  FluidType _fluidType = FluidType.mud;
  PrimeMover _primeMover = PrimeMover.motor;
  bool _useExactConversion = false;
  PumpCalculationResult? _result;

  @override
  void initState() {
    super.initState();
    _performCalculation();
  }

  void _performCalculation() {
    final pressure = double.tryParse(_pressureController.text);
    final flowRate = double.tryParse(_flowRateController.text);

    if (pressure != null && flowRate != null) {
      final input = PumpCalculationInput(
        pressureMpa: pressure,
        flowRateLmin: flowRate,
        fluidType: _fluidType,
        primeMover: _primeMover,
        useExactConversion: _useExactConversion,
      );
      setState(() {
        _result = PumpCalculatorService.calculate(input);
      });
    }
  }

  @override
  void dispose() {
    _pressureController.dispose();
    _flowRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ポンプ所要馬力シミュレーター'),
        backgroundColor: const Color(0xFF1E3A8A), // 工学ブルー
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          onChanged: _performCalculation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '設計・試験条件入力',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pressureController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: '吐出圧力 (MPa)',
                          border: OutlineInputBorder(),
                          suffixText: 'MPa',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _flowRateController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: '吐出量 (流量 Q)',
                          border: OutlineInputBorder(),
                          suffixText: 'L/min',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('循環流体種別 (効率 η)', style: TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        children: FluidType.values.map((type) {
                          return Expanded(
                            child: RadioListTile<FluidType>(
                              title: Text('${type.name} (${(type.defaultEfficiency * 100).toInt()}%)'),
                              value: type,
                              groupValue: _fluidType,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _fluidType = val);
                                  _performCalculation();
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                      const Text('原動機種別 (内燃機関補正)', style: TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        children: PrimeMover.values.map((mover) {
                          return Expanded(
                            child: RadioListTile<PrimeMover>(
                              title: Text(mover.name),
                              value: mover,
                              groupValue: _primeMover,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _primeMover = val);
                                  _performCalculation();
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                      SwitchListTile(
                        title: const Text('厳密換算を使用 (1MPa = 10.197 kgf/cm²)'),
                        subtitle: const Text('OFF時は試験用簡略式 (×10.0)'),
                        value: _useExactConversion,
                        onChanged: (val) {
                          setState(() => _useExactConversion = val);
                          _performCalculation();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_result != null) ...[
                Card(
                  color: const Color(0xFFF0FDF4), // 成功・算出グリーン背景
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xFF22C55E), width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          '計算結果（即時出力）',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildResultMetric(
                              '電動機出力 (W)',
                              '${_result!.powerKw.toStringAsFixed(2)} kW',
                            ),
                            _buildResultMetric(
                              '所要馬力 (H)',
                              '${_result!.horsepowerPs.toStringAsFixed(2)} PS',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '工学的エビデンス・解説',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _result!.pocketBookExplanation,
                          style: const TextStyle(fontSize: 13, height: 1.5, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultMetric(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
        ),
      ],
    );
  }
}
