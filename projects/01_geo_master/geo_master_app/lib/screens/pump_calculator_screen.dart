import 'package:flutter/material.dart';

class PumpCalculatorScreen extends StatefulWidget {
  const PumpCalculatorScreen({super.key});

  @override
  State<PumpCalculatorScreen> createState() => _PumpCalculatorScreenState();
}

class _PumpCalculatorScreenState extends State<PumpCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();

  // 入力コントローラー
  final TextEditingController _pressureController = TextEditingController(text: '2.0');
  final TextEditingController _flowRateController = TextEditingController(text: '60');
  
  // 計算パラメータ
  String _pressureUnit = 'MPa'; // 'MPa' or 'kgf/cm²'
  bool _useExamApprox = false; // 試験用概算 (1 MPa = 10 kgf/cm²)
  String _fluidType = 'mud'; // 'clean' or 'mud'
  double _efficiency = 0.80; // 泥水標準 0.80
  bool _isEngine = true; // 原動機: エンジン(2割増) or 電動機

  // 計算結果
  double _calculatedKw = 0.0;
  double _calculatedPs = 0.0;
  double _finalPs = 0.0;
  bool _hasCalculated = false;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _onFluidTypeChanged(String type) {
    setState(() {
      _fluidType = type;
      if (type == 'clean') {
        _efficiency = 0.85; // 清水標準: 0.8〜0.9の中央値
      } else {
        _efficiency = 0.80; // 泥水標準: 0.75〜0.85の中央値
      }
      _calculate();
    });
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final double rawPressure = double.tryParse(_pressureController.text) ?? 0.0;
    final double flowRate = double.tryParse(_flowRateController.text) ?? 0.0;

    // Step 1: 圧力単位を kgf/cm² に正規化
    double pKgf = 0.0;
    if (_pressureUnit == 'MPa') {
      pKgf = _useExamApprox ? (rawPressure * 10.0) : (rawPressure * 10.197);
    } else {
      pKgf = rawPressure;
    }

    // Step 2: 効率
    final double eta = _efficiency;

    if (eta <= 0 || flowRate <= 0 || pKgf <= 0) {
      setState(() {
        _hasCalculated = false;
      });
      return;
    }

    // Step 3: 公式計算
    // 電動機出力 W [kW] = (P * Q) / (612 * η)
    final double kw = (pKgf * flowRate) / (612 * eta);

    // 所要馬力 H [PS] = (P * Q) / (450 * η)
    final double ps = (pKgf * flowRate) / (450 * eta);

    // Step 4: エンジン補正 (1.2倍)
    final double finalPs = _isEngine ? (ps * 1.2) : ps;

    setState(() {
      _calculatedKw = kw;
      _calculatedPs = ps;
      _finalPs = finalPs;
      _hasCalculated = true;
    });
  }

  @override
  void dispose() {
    _pressureController.dispose();
    _flowRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1B4332);
    const accentColor = Color(0xFF2D6A4F);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ポンプ所要馬力シミュレーター'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 概要説明カード
              Card(
                color: const Color(0xFFD8F3DC),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Icon(Icons.menu_book, color: primaryColor),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ボーリングポケットブック理論式準拠\n現場での適正機材選定および計算問題対策用',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 入力エリア
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. 吐出圧力 (P)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _pressureController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                isDense: true,
                              ),
                              onChanged: (_) => _calculate(),
                              validator: (val) {
                                if (val == null || val.isEmpty) return '入力必須';
                                if (double.tryParse(val) == null) return '無効な数値';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: DropdownButtonFormField<String>(
                              value: _pressureUnit,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                isDense: true,
                              ),
                              items: const [
                                DropdownMenuItem(value: 'MPa', child: Text('MPa')),
                                DropdownMenuItem(value: 'kgf/cm²', child: Text('kgf/cm²')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _pressureUnit = val;
                                    _calculate();
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      if (_pressureUnit == 'MPa') ...[
                        Row(
                          children: [
                            Checkbox(
                              value: _useExamApprox,
                              activeColor: primaryColor,
                              onChanged: (val) {
                                setState(() {
                                  _useExamApprox = val ?? false;
                                  _calculate();
                                });
                              },
                            ),
                            const Expanded(
                              child: Text(
                                '試験用概算換算 (1 MPa ≈ 10 kgf/cm²)',
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),

                      const Text(
                        '2. 吐出量 (Q) [L/min]',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _flowRateController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          hintText: '例: 60',
                          suffixText: 'L/min',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          isDense: true,
                        ),
                        onChanged: (_) => _calculate(),
                        validator: (val) {
                          if (val == null || val.isEmpty) return '入力必須';
                          if (double.tryParse(val) == null) return '無効な数値';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        '3. 流体仕様 & ポンプ効率 (η)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('清水 (η: 85%)'),
                            selected: _fluidType == 'clean',
                            selectedColor: primaryColor,
                            labelStyle: TextStyle(color: _fluidType == 'clean' ? Colors.white : Colors.black),
                            onSelected: (_) => _onFluidTypeChanged('clean'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('泥水 (η: 80%)'),
                            selected: _fluidType == 'mud',
                            selectedColor: primaryColor,
                            labelStyle: TextStyle(color: _fluidType == 'mud' ? Colors.white : Colors.black),
                            onSelected: (_) => _onFluidTypeChanged('mud'),
                          ),
                        ],
                      ),
                      Slider(
                        value: _efficiency,
                        min: 0.60,
                        max: 0.95,
                        divisions: 35,
                        label: '${(_efficiency * 100).toStringAsFixed(1)}%',
                        activeColor: primaryColor,
                        onChanged: (val) {
                          setState(() {
                            _efficiency = val;
                            _calculate();
                          });
                        },
                      ),
                      Text(
                        '選択効率: ${(_efficiency * 100).toStringAsFixed(1)}% (清水標準: 0.80〜0.90 / 泥水標準: 0.75〜0.85)',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        '4. 原動機種別（補正係数）',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('エンジン (×1.2)', style: TextStyle(fontSize: 13)),
                              subtitle: const Text('内燃機関ロス補正', style: TextStyle(fontSize: 10)),
                              value: true,
                              groupValue: _isEngine,
                              activeColor: primaryColor,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) {
                                setState(() {
                                  _isEngine = val ?? true;
                                  _calculate();
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('電動機 (モータ)', style: TextStyle(fontSize: 13)),
                              subtitle: const Text('補正なし', style: TextStyle(fontSize: 10)),
                              value: false,
                              groupValue: _isEngine,
                              activeColor: primaryColor,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) {
                                setState(() {
                                  _isEngine = val ?? false;
                                  _calculate();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 出力・結果表示カード
              if (_hasCalculated) ...[
                Card(
                  color: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          '計算結果（所要動力）',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Text('最終必要馬力', style: TextStyle(color: Colors.white, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  '${_finalPs.toStringAsFixed(2)} PS',
                                  style: const TextStyle(
                                    color: Color(0xFF95D5B2),
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (_isEngine)
                                  const Text('(エンジン2割増適用済)', style: TextStyle(color: Colors.white70, fontSize: 10)),
                              ],
                            ),
                            Container(width: 1, height: 50, color: Colors.white30),
                            Column(
                              children: [
                                const Text('電動機基準出力', style: TextStyle(color: Colors.white, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  '${_calculatedKw.toStringAsFixed(2)} kW',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '基準馬力: ${_calculatedPs.toStringAsFixed(2)} PS',
                                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 試験直結トラップ解説（納得型フィードバック）
                Card(
                  color: const Color(0xFFFFF3CD),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Color(0xFF856404)),
                            SizedBox(width: 6),
                            Text(
                              '【試験直結】絶対落とせない3大ひっかけ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF856404),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildTrapItem(
                          '① 単位の罠 (MPa → kgf/cm²)',
                          '公式分母「450」「612」は圧力が [kgf/cm²] 前提。問題文が「2.0 MPa」の場合、必ず約10倍（10.197倍）して代入すること！',
                        ),
                        _buildTrapItem(
                          '② 原動機補正 (×1.2)',
                          '問題文の主語が「エンジン馬力」の場合、算出した馬力に必ず 1.2 を乗算する。電動機の場合は補正不要。',
                        ),
                        _buildTrapItem(
                          '③ ポンプ効率の代入',
                          '効率80%の場合、分母には「0.80」を代入する（80をそのまま入れると計算が破綻する）。',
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

  Widget _buildTrapItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF856404))),
          Text(desc, style: const TextStyle(fontSize: 11, color: Color(0xFF533F03))),
        ],
      ),
    );
  }
}
