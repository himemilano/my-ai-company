import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ボーリングポンプ所要馬力計算シミュレーター
/// ナレッジベース: knowledge_pump_power.md に完全準拠
class PumpPowerCalculatorScreen extends StatefulWidget {
  const PumpPowerCalculatorScreen({Key? key}) : super(key: key);

  @override
  State<PumpPowerCalculatorScreen> createState() => _PumpPowerCalculatorScreenState();
}

class _PumpPowerCalculatorScreenState extends State<PumpPowerCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();

  // 入力コントローラー
  final TextEditingController _pressureController = TextEditingController(text: '2.0');
  final TextEditingController _flowRateController = TextEditingController(text: '40.0');
  final TextEditingController _efficiencyController = TextEditingController(text: '80.0');

  bool _isEngine = false; // エンジン（内燃機関）補正フラグ (1.2倍)

  // 計算結果
  double _pressureKgf = 0.0;
  double _powerKw = 0.0;
  double _horsepowerPs = 0.0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _pressureController.dispose();
    _flowRateController.dispose();
    _efficiencyController.dispose();
    super.dispose();
  }

  /// ポケットブック理論に基づく計算ロジック
  void _calculate() {
    final double pressureMpa = double.tryParse(_pressureController.text) ?? 0.0;
    final double flowRate = double.tryParse(_flowRateController.text) ?? 0.0;
    final double efficiencyPercent = double.tryParse(_efficiencyController.text) ?? 1.0;

    if (pressureMpa <= 0 || flowRate <= 0 || efficiencyPercent <= 0) {
      setState(() {
        _pressureKgf = 0.0;
        _powerKw = 0.0;
        _horsepowerPs = 0.0;
      });
      return;
    }

    // Step 1: MPa -> kgf/cm2 (10.197倍)
    final double pKgf = pressureMpa * 10.197;

    // Step 2: 効率のデシマル化 (0.0 ~ 1.0)
    final double eta = efficiencyPercent / 100.0;

    // Step 3: 公式による計算
    // W [kW] = (P * Q) / (612 * eta)
    // H [PS] = (P * Q) / (450 * eta)
    double calculatedKw = (pKgf * flowRate) / (612.0 * eta);
    double calculatedPs = (pKgf * flowRate) / (450.0 * eta);

    // Step 4: 原動機補正 (エンジン選択時は2割増し = 1.2倍)
    if (_isEngine) {
      calculatedKw *= 1.2;
      calculatedPs *= 1.2;
    }

    setState(() {
      _pressureKgf = pKgf;
      _powerKw = calculatedKw;
      _horsepowerPs = calculatedPs;
    });
  }

  /// 過去問標準データのプリセット適用
  void _applyPreset(double mpa, double lmin, double eff, bool isEngine) {
    setState(() {
      _pressureController.text = mpa.toString();
      _flowRateController.text = lmin.toString();
      _efficiencyController.text = eff.toString();
      _isEngine = isEngine;
    });
    _calculate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ボーリングポンプ所要馬力計算'),
        backgroundColor: const Color(0xFF1E3A8A), // コンサルタント・現場ネイビー
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 概要カード
            Card(
              elevation: 2,
              color: Colors.blue.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: const Padding(
                padding: EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    Icon(Icons.calculate, color: Color(0xFF1E3A8A), size: 32),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'ボーリングポケットブックの公式に基づき、吐出圧力・流量・ポンプ効率から必要馬力(PS)および電動機出力(kW)を精密に算出します。',
                        style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // クイックプリセット
            const Text(
              '試験頻出・現場標準プリセット',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ActionChip(
                    label: const Text('標準泥水 (2.0MPa / 40L)'),
                    onPressed: () => _applyPreset(2.0, 40.0, 80.0, false),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('高圧深部 (3.5MPa / 60L)'),
                    onPressed: () => _applyPreset(3.5, 60.0, 75.0, true),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('浅孔清水 (1.0MPa / 30L)'),
                    onPressed: () => _applyPreset(1.0, 30.0, 85.0, false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 入力フォーム
            Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    // 圧力 (MPa)
                    TextFormField(
                      controller: _pressureController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                      decoration: InputDecoration(
                        labelText: '吐出圧力 P (MPa)',
                        helperText: '※公式用単位 kgf/cm² に自動換算 (1MPa ≈ 10.197kgf/cm²)',
                        suffixText: 'MPa',
                        border: const OutlineInputBorder(),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF1E3A8A), width: 2),
                        ),
                      ),
                      onChanged: (_) => _calculate(),
                    ),
                    const SizedBox(height: 16),

                    // 吐出量 (L/min)
                    TextFormField(
                      controller: _flowRateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                      decoration: const InputDecoration(
                        labelText: '吐出量（流量） Q (L/min)',
                        suffixText: 'L/min',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => _calculate(),
                    ),
                    const SizedBox(height: 16),

                    // ポンプ効率 (%)
                    TextFormField(
                      controller: _efficiencyController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                      decoration: const InputDecoration(
                        labelText: 'ポンプ効率 η (%)',
                        helperText: '標準目安: 清水 80〜90% / 泥水 75〜85%',
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => _calculate(),
                    ),
                    const SizedBox(height: 12),

                    // 原動機フラグ
                    SwitchListTile(
                      title: const Text('原動機にエンジン（内燃機関）を使用'),
                      subtitle: const Text('エンジン使用時は伝動ロス等を考慮し2割増し(1.2倍)に補正'),
                      value: _isEngine,
                      activeColor: const Color(0xFF1E3A8A),
                      onChanged: (val) {
                        setState(() {
                          _isEngine = val;
                        });
                        _calculate();
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 計算結果表示カード
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.shade200.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    '【計算算出結果】',
                    style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildResultItem('所要馬力 (PS)', _horsepowerPs.toStringAsFixed(2), 'PS'),
                      Container(width: 1, height: 40, color: Colors.white30),
                      _buildResultItem('電動機出力 (kW)', _powerKw.toStringAsFixed(2), 'kW'),
                    ],
                  ),
                  const Divider(color: Colors.white30, height: 24),
                  Text(
                    '換算圧力: ${_pressureKgf.toStringAsFixed(2)} kgf/cm²  |  適用効率: ${(double.tryParse(_efficiencyController.text) ?? 0) / 100}  |  補正: ${_isEngine ? "1.2倍(エンジン)" : "なし(電動機)"}',
                    style: const TextStyle(color: Colors.white90, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 試験対策引っ掛け解説アコーディオン
            ExpansionTile(
              leading: const Icon(Icons.school, color: Colors.orange),
              title: const Text(
                '地質調査技士試験：計算問題の「4大引っ掛け罠」',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ExamTipItem(
                        title: '1. 圧力単位の罠 (MPa → kgf/cm²)',
                        description:
                            '公式の定数「450」や「612」は圧力が [kgf/cm²] であることを前提としています。問題文に「2.0 MPa」とあれば、必ず10.197倍（計算上は10倍）して「20.4 kgf/cm²」にして代入してください。',
                      ),
                      _ExamTipItem(
                        title: '2. 効率 η の代入ミス',
                        description: '効率「80%」を分母に代入する際は「80」ではなく「0.8」として計算します。',
                      ),
                      _ExamTipItem(
                        title: '3. エンジン（内燃機関）の2割増しルール',
                        description:
                            '「必要なエンジン馬力を求めよ」と問われた場合は、公式で出た数値に必ず×1.2（2割増し）を行います。電動機（モータ）の場合はそのままです。',
                      ),
                      _ExamTipItem(
                        title: '4. 単位による公式の使い分け',
                        description:
                            '馬力 [PS] を求めるなら分母は「450×η」、kW [キロワット] を求めるなら分母は「612×η」です。（1 kW ≈ 1.36 PS）',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(String title, String value, String unit) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white90, fontSize: 12)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 4),
            Text(unit, style: const TextStyle(color: Colors.white80, fontSize: 14)),
          ],
        ),
      ],
    );
  }
}

class _ExamTipItem extends StatelessWidget {
  final String title;
  final String description;

  const _ExamTipItem({Key? key, required this.title, required this.description}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13)),
          const SizedBox(height: 2),
          Text(description, style: const TextStyle(color: Colors.black70, fontSize: 12, height: 1.3)),
        ],
      ),
    );
  }
}
