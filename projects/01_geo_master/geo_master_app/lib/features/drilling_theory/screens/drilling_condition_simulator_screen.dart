import 'package:flutter/material.dart';
import '../models/drilling_condition_model.dart';
import '../services/drilling_evaluator.dart';

class DrillingConditionSimulatorScreen extends StatefulWidget {
  const DrillingConditionSimulatorScreen({super.key});

  @override
  State<DrillingConditionSimulatorScreen> createState() => _DrillingConditionSimulatorScreenState();
}

class _DrillingConditionSimulatorScreenState extends State<DrillingConditionSimulatorScreen> {
  GeologyType _selectedGeology = GeologyType.hardRock;
  BitType _selectedBit = BitType.surfaceDiamond;
  double _loadKgf = 350;
  double _rpm = 250;
  double _waterFlow = 25;

  @override
  Widget build(BuildContext context) {
    final result = DrillingEvaluator.evaluate(
      geology: _selectedGeology,
      bit: _selectedBit,
      loadKgf: _loadKgf,
      rpm: _rpm,
      waterFlowLmin: _waterFlow,
    );

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('掘進3条件・ビット選定シミュレーター'),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 地質選定カード
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('1. 対象地質・岩盤の選定', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<GeologyType>(
                      value: _selectedGeology,
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: GeologyType.values.map((g) {
                        return DropdownMenuItem(
                          value: g,
                          child: Text('${g.label} (${g.description})', style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedGeology = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ビット選定カード
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('2. 使用ビットの選定', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<BitType>(
                      value: _selectedBit,
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: BitType.values.map((b) {
                        return DropdownMenuItem(
                          value: b,
                          child: Text('${b.label} - ${b.note}', style: const TextStyle(fontSize: 13)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedBit = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // パラメータスライダー群
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('3. 掘進3条件の設定 (ポケットブック表3.1検証)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    
                    // 荷重
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('給圧・ビット荷重 (kgf)'),
                        Text('${_loadKgf.toInt()} kgf', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                      ],
                    ),
                    Slider(
                      value: _loadKgf,
                      min: 0,
                      max: 800,
                      divisions: 16,
                      label: '${_loadKgf.toInt()} kgf',
                      onChanged: (v) => setState(() => _loadKgf = v),
                    ),

                    // 回転数
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ビット回転数 (rpm)'),
                        Text('${_rpm.toInt()} rpm', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                      ],
                    ),
                    Slider(
                      value: _rpm,
                      min: 0,
                      max: 500,
                      divisions: 25,
                      label: '${_rpm.toInt()} rpm',
                      onChanged: (v) => setState(() => _rpm = v),
                    ),

                    // 送水量
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('用水・泥水送水量 (L/min)'),
                        Text('${_waterFlow.toInt()} L/min', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                      ],
                    ),
                    Slider(
                      value: _waterFlow,
                      min: 0,
                      max: 80,
                      divisions: 16,
                      label: '${_waterFlow.toInt()} L/min',
                      onChanged: (v) => setState(() => _waterFlow = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 理論判定結果カード
            Container(
              decoration: BoxDecoration(
                color: result.isOptimal ? Colors.green[50] : Colors.amber[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: result.isOptimal ? Colors.green : Colors.orange),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            result.isOptimal ? Icons.check_circle : Icons.warning_amber_rounded,
                            color: result.isOptimal ? Colors.green[700] : Colors.orange[800],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            result.isOptimal ? '適正掘進パラメータ' : '要調整・リスクあり',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: result.isOptimal ? Colors.green[900] : Colors.orange[900],
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '理論適合度: ${result.score.toInt()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: result.isOptimal ? Colors.green[900] : Colors.orange[900],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Text('【ビット適応】 ${result.bitVerdict}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  if (result.warnings.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('【発生する孔内トラブル・リスク】', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                    ...result.warnings.map((w) => Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                          child: Text('• $w', style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
                        )),
                  ],
                  const SizedBox(height: 8),
                  const Text('【ボーリングポケットブック工学根拠】', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                  ...result.theoryNotes.map((n) => Padding(
                        padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                        child: Text('• $n', style: const TextStyle(fontSize: 12, color: Colors.black87)),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
