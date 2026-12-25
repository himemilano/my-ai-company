import 'package:flutter/material.dart';
import '../domain/pump_power_calculator.dart';

class PumpCalculatorScreen extends StatefulWidget {
  const PumpCalculatorScreen({super.key});

  @override
  State<PumpCalculatorScreen> createState() => _PumpCalculatorScreenState();
}

class _PumpCalculatorScreenState extends State<PumpCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pressureController = TextEditingController(text: '2.0');
  final _flowRateController = TextEditingController(text: '50.0');

  PressureUnit _pressureUnit = PressureUnit.mpa;
  double _efficiency = 80.0;
  PrimeMoverType _moverType = PrimeMoverType.engine;
  bool _useExamApproximation = true;

  PumpCalculationResult? _result;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  @override
  void dispose() {
    _pressureController.dispose();
    _flowRateController.dispose();
    super.dispose();
  }

  void _recalculate() {
    final p = double.tryParse(_pressureController.text);
    final q = double.tryParse(_flowRateController.text);
    if (p == null || q == null || p < 0 || q <= 0) {
      setState(() => _result = null);
      return;
    }

    final input = PumpCalculationInput(
      pressure: p,
      pressureUnit: _pressureUnit,
      flowRate: q,
      efficiencyPercent: _efficiency,
      moverType: _moverType,
      useExamApproximation: _useExamApproximation,
    );

    setState(() {
      _result = PumpPowerCalculator.calculate(input);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ボーリングポンプ所要馬力計算'),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildResultCard(theme),
              const SizedBox(height: 16),
              _buildInputSection(theme),
              const SizedBox(height: 16),
              _buildTheoryAccordion(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(ThemeData theme) {
    if (_result == null) {
      return Card(
        color: Colors.grey.shade100,
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('数値を入力すると計算結果がここに表示されます。', textAlign: TextAlign.center),
        ),
      );
    }

    final r = _result!;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.blueGrey.shade900,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Text(
              '所要馬力（計算結果）',
              style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text(
                      r.requiredHorsepowerPs.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _moverType == PrimeMoverType.engine ? '所要馬力 [PS] (1.2倍)' : '所要馬力 [PS]',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
                Container(height: 40, width: 1, color: Colors.white24),
                Column(
                  children: [
                    Text(
                      r.electricPowerKw.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.lightGreenAccent,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('電動機出力 [kW]', style: TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ],
            ),
            const Divider(color: Colors.white24, height: 24),
            Text(
              r.formulaExplanation,
              style: const TextStyle(color: Colors.white70, fontSize: 12, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('入力パラメータ', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // 吐出圧力
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _pressureController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: '吐出圧力 P',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => _recalculate(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<PressureUnit>(
                    value: _pressureUnit,
                    decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                    items: const [
                      DropdownMenuItem(value: PressureUnit.mpa, child: Text('MPa')),
                      DropdownMenuItem(value: PressureUnit.kgfCm2, child: Text('kgf/cm²')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _pressureUnit = val);
                        _recalculate();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 吐出量
            TextFormField(
              controller: _flowRateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: '吐出量 (流量) Q [L/min]',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => _recalculate(),
            ),
            const SizedBox(height: 12),
            // ポンプ効率
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ポンプ効率 η: ${_efficiency.toStringAsFixed(0)}%'),
                Wrap(
                  spacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('清水 85%'),
                      selected: _efficiency == 85.0,
                      onSelected: (_) {
                        setState(() => _efficiency = 85.0);
                        _recalculate();
                      },
                    ),
                    ChoiceChip(
                      label: const Text('泥水 80%'),
                      selected: _efficiency == 80.0,
                      onSelected: (_) {
                        setState(() => _efficiency = 80.0);
                        _recalculate();
                      },
                    ),
                  ],
                ),
              ],
            ),
            Slider(
              value: _efficiency,
              min: 50.0,
              max: 95.0,
              divisions: 45,
              label: '${_efficiency.toStringAsFixed(0)}%',
              onChanged: (val) {
                setState(() => _efficiency = val);
                _recalculate();
              },
            ),
            const Divider(height: 24),
            // 原動機種別
            const Text('原動機の種別（補正の有無）', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            SegmentedButton<PrimeMoverType>(
              segments: const [
                ButtonSegment(value: PrimeMoverType.motor, label: Text('電動機モータ')),
                ButtonSegment(value: PrimeMoverType.engine, label: Text('エンジン (+20%)')),
              ],
              selected: {_moverType},
              onSelectionChanged: (newVal) {
                setState(() => _moverType = newVal.first);
                _recalculate();
              },
            ),
            const SizedBox(height: 12),
            // 換算モードトグル
            SwitchListTile(
              title: const Text('試験用簡略値 (1 MPa ≈ 10 kgf/cm²)', style: TextStyle(fontSize: 13)),
              subtitle: const Text('OFF時は工学厳密値 (10.197 kgf/cm²) で計算', style: TextStyle(fontSize: 11)),
              value: _useExamApproximation,
              dense: true,
              contentPadding: EdgeInsets.zero,
              onChanged: (val) {
                setState(() => _useExamApproximation = val);
                _recalculate();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTheoryAccordion(ThemeData theme) {
    return ExpansionTile(
      title: const Text('試験直前！ 引っかけ要注意ポイント', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      children: const [
        Text(
          '① 単位の罠 (MPa vs kgf/cm²)\n'
          '公式定数 450 および 612 は圧力が「kgf/cm²」であることを前提としています。問題文が MPa 表記の場合は必ず 10倍 (または 10.197倍) してから代入すること。\n\n'
          '② 原動機が「エンジン」の場合の2割増し\n'
          '電動機(モータ)ではなく内燃機関(ディーゼル/ガソリン)と指定されている場合、出力ロスを見込んで計算結果を 1.2倍 します。\n\n'
          '③ 効率 η の代入\n'
          '80% の場合は必ず 0.8 として分母に代入すること。',
          style: TextStyle(fontSize: 12, height: 1.5),
        ),
      ],
    );
  }
}
