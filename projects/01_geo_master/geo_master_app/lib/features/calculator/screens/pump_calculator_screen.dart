import 'package:flutter/material.dart';
import '../models/calculation_params.dart';
import '../services/drilling_calculation_service.dart';
import '../../common/widgets/technical_term_dialog.dart';

class PumpCalculatorScreen extends StatefulWidget {
  const PumpCalculatorScreen({super.key});

  @override
  State<PumpCalculatorScreen> createState() => _PumpCalculatorScreenState();
}

class _PumpCalculatorScreenState extends State<PumpCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = DrillingCalculationService();

  final TextEditingController _pressureController =
      TextEditingController(text: '2.0');
  final TextEditingController _flowRateController =
      TextEditingController(text: '60.0');
  final TextEditingController _efficiencyController =
      TextEditingController(text: '80.0');

  PressureUnit _selectedUnit = PressureUnit.mpa;
  PrimeMoverType _primeMover = PrimeMoverType.electric;
  FluidType _fluidType = FluidType.freshWater;
  bool _useExactConversion = true;

  PumpCalculationResult? _result;

  @override
  void initState() {
    super.initState();
    _executeCalculation();
  }

  @override
  void dispose() {
    _pressureController.dispose();
    _flowRateController.dispose();
    _efficiencyController.dispose();
    super.dispose();
  }

  void _executeCalculation() {
    if (!(_formKey.currentState?.validate() ?? true)) return;

    final pressure = double.tryParse(_pressureController.text) ?? 0.0;
    final flowRate = double.tryParse(_flowRateController.text) ?? 0.0;
    final efficiency = double.tryParse(_efficiencyController.text) ?? 80.0;

    final input = PumpCalculationInput(
      pressure: pressure,
      pressureUnit: _selectedUnit,
      flowRate: flowRate,
      efficiencyPercent: efficiency,
      primeMoverType: _primeMover,
      fluidType: _fluidType,
    );

    setState(() {
      _result = _service.calculatePumpPower(
        input: input,
        useExactConversion: _useExactConversion,
      );
    });
  }

  void _onFluidTypeChanged(FluidType? val) {
    if (val == null) return;
    setState(() {
      _fluidType = val;
      // ポケットブック推奨初期値
      if (val == FluidType.freshWater) {
        _efficiencyController.text = '85.0';
      } else {
        _efficiencyController.text = '80.0';
      }
      _executeCalculation();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ボーリングポンプ所要馬力シミュレータ'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ガイド・用語解説バナー
            Card(
              color: theme.colorScheme.primaryContainer.withOpacity(0.35),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '地質調査技士試験「現場技術」頻出の換算公式を完全網羅。数値や単位をタップして公式の挙動を確認してください。',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 入力セクション
            Text('1. 吐出圧力・流量・条件の設定',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _pressureController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: '吐出圧力 (P)',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.help_outline, size: 20),
                        onPressed: () => TechnicalTermDialog.show(
                          context,
                          term: '吐出圧力 P [MPa / kgf/cm²]',
                          category: '水力計算・泥水管理',
                          definition:
                              'ポンプが流体を送り出す際に発生する単位面積あたりの圧力。試験ではMPaで出題され、公式適用のためにkgf/cm²への換算が必須となる。',
                          pocketbookEvidence:
                              '公式定数450および612はkgf/cm²前提。1 MPa ≈ 10.197 kgf/cm² (試験簡略値: 10 kgf/cm²)。これを怠ると解が10倍狂う定番の引っかけ。',
                        ),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || double.tryParse(v) == null || double.parse(v) <= 0)
                            ? '正の値を入力'
                            : null,
                    onChanged: (_) => _executeCalculation(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<PressureUnit>(
                    value: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: '単位',
                      border: OutlineInputBorder(),
                    ),
                    items: PressureUnit.values
                        .map((u) => DropdownMenuItem(
                              value: u,
                              child: Text(u.label),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() {
                        _selectedUnit = val;
                        _executeCalculation();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _flowRateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '吐出量 (Q) [L/min]',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.help_outline, size: 20),
                  onPressed: () => TechnicalTermDialog.show(
                    context,
                    term: '吐出流量 Q [L/min]',
                    category: '掘進3条件: 送水',
                    definition:
                        '1分間あたりにロッド・ビット先端へ供給される流体の体積。スライム上昇流速（25〜40cm/s）の維持とビット冷却の生命線。',
                    pocketbookEvidence:
                        '送水量が過少だとビット焼き付きやジャミングを誘発。過大だとコア洗掘や孔壁崩壊を招くトレードオフ関係にある。',
                  ),
                ),
              ),
              validator: (v) =>
                  (v == null || double.tryParse(v) == null || double.parse(v) <= 0)
                      ? '正の値を入力'
                      : null,
              onChanged: (_) => _executeCalculation(),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<FluidType>(
              value: _fluidType,
              decoration: const InputDecoration(
                labelText: '使用流体区分',
                border: OutlineInputBorder(),
              ),
              items: FluidType.values
                  .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                  .toList(),
              onChanged: _onFluidTypeChanged,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _efficiencyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'ポンプ効率 (η) [%]',
                helperText: '※ 分母計算時には η/100 として小数代入されます',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.help_outline, size: 20),
                  onPressed: () => TechnicalTermDialog.show(
                    context,
                    term: 'ポンプ効率 η (イータ)',
                    category: '機械損失理論',
                    definition:
                        '流体に与えられた有効エネルギーと原動機から供給された全仕事の比率。泥水は固形物摩擦のため清水より効率が低下する。',
                    pocketbookEvidence:
                        '清水では0.8〜0.9、泥水では0.75〜0.85が標準値。試験計算では分母に「80」ではなく「0.8」と代入することが鉄則。',
                  ),
                ),
              ),
              validator: (v) {
                if (v == null) return '入力必須';
                final n = double.tryParse(v);
                if (n == null || n <= 0 || n > 100) return '0〜100の範囲';
                return null;
              },
              onChanged: (_) => _executeCalculation(),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<PrimeMoverType>(
              value: _primeMover,
              decoration: InputDecoration(
                labelText: '原動機種類 (補正係数)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.help_outline, size: 20),
                  onPressed: () => TechnicalTermDialog.show(
                    context,
                    term: '原動機補正 (内燃機関 ×1.2)',
                    category: '動力設計・安全基準',
                    definition:
                        '電動機と異なり、ディーゼルやガソリン等のエンジンはトルク変動や過負荷耐性に劣るため、所要出力に2割の余裕を見込む工学規則。',
                    pocketbookEvidence:
                        'ボーリングポケットブック設計編：「原動機が内燃機関の場合は、計算馬力の2割増し(×1.2)を原動機出力として選定する」。',
                  ),
                ),
              ),
              items: PrimeMoverType.values
                  .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _primeMover = val;
                  _executeCalculation();
                });
              },
            ),
            const SizedBox(height: 8),

            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('厳密換算係数を使用 (10.197)'),
              subtitle: Text(_useExactConversion
                  ? '実務設計用 (1 MPa = 10.197 kgf/cm²)'
                  : '試験簡易近似用 (1 MPa ≈ 10.0 kgf/cm²)'),
              value: _useExactConversion,
              onChanged: (v) {
                setState(() {
                  _useExactConversion = v;
                  _executeCalculation();
                });
              },
            ),
            const SizedBox(height: 16),

            // 出力セクション
            Text('2. 計算判定結果（ポケットブック準拠）',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            if (_result != null) ...[
              Card(
                elevation: 2,
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.colorScheme.primaryContainer),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _ResultMetric(
                            label: '所要馬力 H',
                            value: _result!.requiredHorsepowerPs.toStringAsFixed(2),
                            unit: 'PS',
                            isPrimary: true,
                          ),
                          Container(width: 1, height: 50, color: theme.dividerColor),
                          _ResultMetric(
                            label: '電動機出力 W',
                            value: _result!.electricPowerKw.toStringAsFixed(2),
                            unit: 'kW',
                            isPrimary: false,
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _result!.formulaExplanation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // 試験対策ワンポイント解説
            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.lightbulb_outline, color: Colors.amber),
              title: const Text('試験で狙われる「4大引っかけ」ルール'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TrapRuleItem(
                        number: '1',
                        title: '単位の罠 (MPa と kgf/cm²)',
                        desc: '問題文に「2.0 MPa」とあっても、公式定数450/612はkgf/cm²用のため、約10倍して20 kgf/cm²を代入する。',
                      ),
                      _TrapRuleItem(
                        number: '2',
                        title: '効率ηの代入ミス',
                        desc: '「80%」と書かれていても分母には必ず小数「0.80」を代入する。',
                      ),
                      _TrapRuleItem(
                        number: '3',
                        title: '内燃機関の「1.2倍」掛け忘れ',
                        desc: '問題の主語が「エンジン馬力」なら最後に必ず ×1.2 を実施する。',
                      ),
                      _TrapRuleItem(
                        number: '4',
                        title: 'kW と PS の混同',
                        desc: 'kW を求めるなら分母は 612×η、PS を求めるなら分母は 450×η。',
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
}

class _ResultMetric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool isPrimary;

  const _ResultMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isPrimary ? theme.colorScheme.primary : theme.colorScheme.secondary;

    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrapRuleItem extends StatelessWidget {
  final String number;
  final String title;
  final String desc;

  const _TrapRuleItem({
    required this.number,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 10,
            child: Text(number, style: const TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: desc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
