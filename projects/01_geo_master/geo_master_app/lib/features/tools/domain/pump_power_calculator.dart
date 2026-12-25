/// ボーリングポンプ所要馬力・電動機出力の計算ドメインロジック
/// 根拠: ボーリングポケットブックおよび地質調査技士現場技術基準

enum PrimeMoverType {
  motor,  // 電動機 (補正なし)
  engine, // 内燃機関エンジン (1.2倍補正)
}

enum PressureUnit {
  mpa,     // MPa
  kgfCm2,  // kgf/cm2
}

class PumpCalculationInput {
  final double pressure;          // 吐出圧力
  final PressureUnit pressureUnit; // 圧力単位
  final double flowRate;          // 吐出量 Q [L/min]
  final double efficiencyPercent; // ポンプ効率 η [%] (例: 80.0)
  final PrimeMoverType moverType; // 原動機種別
  final bool useExamApproximation;// 試験用簡略値 (1MPa = 10kgf/cm2) を使用するか

  const PumpCalculationInput({
    required this.pressure,
    required this.pressureUnit,
    required this.flowRate,
    required this.efficiencyPercent,
    required this.moverType,
    this.useExamApproximation = true,
  });
}

class PumpCalculationResult {
  final double normalizedPressureKgf; // kgf/cm2 換算後圧力
  final double efficiencyDecimal;     // 小数効率 (0.0 - 1.0)
  final double electricPowerKw;       // 電動機出力 W [kW]
  final double baseHorsepowerPs;      // 基準所要馬力 H [PS] (補正前)
  final double requiredHorsepowerPs;  // 最終所要馬力 H [PS] (エンジン補正後)
  final double correctionFactor;      // 補正係数 (1.0 or 1.2)
  final String formulaExplanation;    // 計算過程テキスト

  const PumpCalculationResult({
    required this.normalizedPressureKgf,
    required this.efficiencyDecimal,
    required this.electricPowerKw,
    required this.baseHorsepowerPs,
    required this.requiredHorsepowerPs,
    required this.correctionFactor,
    required this.formulaExplanation,
  });
}

class PumpPowerCalculator {
  static PumpCalculationResult calculate(PumpCalculationInput input) {
    if (input.flowRate <= 0 || input.efficiencyPercent <= 0 || input.pressure < 0) {
      throw ArgumentError('入力値は正の数値である必要があります。');
    }

    // 1. 圧力単位の正規化 (kgf/cm2 へ)
    double pKgf;
    if (input.pressureUnit == PressureUnit.mpa) {
      final factor = input.useExamApproximation ? 10.0 : 10.197;
      pKgf = input.pressure * factor;
    } else {
      pKgf = input.pressure;
    }

    // 2. 効率のデシマル化
    final eta = input.efficiencyPercent / 100.0;

    // 3. 基本出力の計算
    // W = (P * Q) / (612 * eta) [kW]
    final kw = (pKgf * input.flowRate) / (612.0 * eta);

    // H = (P * Q) / (450 * eta) [PS]
    final basePs = (pKgf * input.flowRate) / (450.0 * eta);

    // 4. 原動機補正 (エンジンの場合は1.2倍)
    final factor = (input.moverType == PrimeMoverType.engine) ? 1.2 : 1.0;
    final finalPs = basePs * factor;

    // 計算プロセスの生成
    final pressureStr = input.pressureUnit == PressureUnit.mpa
        ? '${input.pressure} MPa × ${input.useExamApproximation ? "10.0" : "10.197"} = ${pKgf.toStringAsFixed(2)} kgf/cm²'
        : '${pKgf.toStringAsFixed(2)} kgf/cm²';

    final buffer = StringBuffer();
    buffer.writeln('【計算ステップ】');
    buffer.writeln('1. 換算圧力 P = $pressureStr');
    buffer.writeln('2. ポンプ効率 η = ${input.efficiencyPercent}% (${eta.toStringAsFixed(2)})');
    buffer.writeln('3. 電動機出力 W = ($pKgf × ${input.flowRate}) / (612 × $eta) = ${kw.toStringAsFixed(2)} kW');
    if (input.moverType == PrimeMoverType.engine) {
      buffer.writeln('4. 所要馬力 (エンジン1.2倍補正) = [($pKgf × ${input.flowRate}) / (450 × $eta)] × 1.2');
      buffer.writeln('   = ${basePs.toStringAsFixed(2)} × 1.2 = ${finalPs.toStringAsFixed(2)} PS');
    } else {
      buffer.writeln('4. 所要馬力 (モータ基準) = ($pKgf × ${input.flowRate}) / (450 × $eta) = ${finalPs.toStringAsFixed(2)} PS');
    }

    return PumpCalculationResult(
      normalizedPressureKgf: pKgf,
      efficiencyDecimal: eta,
      electricPowerKw: kw,
      baseHorsepowerPs: basePs,
      requiredHorsepowerPs: finalPs,
      correctionFactor: factor,
      formulaExplanation: buffer.toString(),
    );
  }
}
