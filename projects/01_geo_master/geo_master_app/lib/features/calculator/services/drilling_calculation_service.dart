import '../models/calculation_params.dart';

class DrillingCalculationService {
  // 1 MPa = 10.197162 kgf/cm²
  static const double mpaToKgfCm2Factor = 10.197162;
  // 試験用簡易定数近似: 1 MPa ≈ 10.0 kgf/cm²
  static const double mpaToKgfCm2ExamApprox = 10.0;

  /// ボーリングポンプ所要馬力および電動機出力計算ロジック
  /// 出典: ボーリングポケットブック 掘進理論・流体計算式
  PumpCalculationResult calculatePumpPower({
    required PumpCalculationInput input,
    bool useExactConversion = true,
  }) {
    if (input.pressure <= 0 || input.flowRate <= 0 || input.efficiencyPercent <= 0) {
      throw ArgumentError('すべての入力値は正の数値である必要があります。');
    }

    // Step 1: 圧力単位を kgf/cm² に正規化
    final double pKgf = input.pressureUnit == PressureUnit.mpa
        ? (useExactConversion
            ? input.pressure * mpaToKgfCm2Factor
            : input.pressure * mpaToKgfCm2ExamApprox)
        : input.pressure;

    // Step 2: 効率のデシマル化 (η)
    final double eta = input.efficiencyPercent / 100.0;

    // Step 3: 電動機出力 W [kW] = (P * Q) / (612 * η)
    double kw = (pKgf * input.flowRate) / (612.0 * eta);

    // Step 4: 所要馬力 H [PS] = (P * Q) / (450 * η)
    double ps = (pKgf * input.flowRate) / (450.0 * eta);

    // Step 5: 原動機補正 (内燃機関・エンジンの場合は2割増し ×1.2)
    final bool isEngine = input.primeMoverType == PrimeMoverType.engine;
    if (isEngine) {
      ps = ps * 1.2;
      kw = kw * 1.2;
    }

    final StringBuffer explanation = StringBuffer();
    explanation.writeln('【ポケットブック公式適用】');
    explanation.writeln('・換算吐出圧力 P: ${pKgf.toStringAsFixed(2)} kgf/cm²');
    explanation.writeln('・小数化ポンプ効率 η: ${eta.toStringAsFixed(2)}');
    explanation.writeln('・基本計算式:');
    explanation.writeln('  所要馬力 H [PS] = (P × Q) / (450 × η)');
    explanation.writeln('  電動機出力 W [kW] = (P × Q) / (612 × η)');
    if (isEngine) {
      explanation.writeln('・原動機補正: 内燃機関採用のため安全率2割増し(×1.2)を適用');
    } else {
      explanation.writeln('・原動機補正: 電動機(モータ)駆動のため標準定数を適用');
    }

    return PumpCalculationResult(
      normalizedPressureKgf: pKgf,
      decimalEfficiency: eta,
      electricPowerKw: kw,
      requiredHorsepowerPs: ps,
      isEngineApplied: isEngine,
      formulaExplanation: explanation.toString(),
    );
  }

  /// スライム上昇の極限粒子径計算
  /// D = 0.0055 * v^2 * ((Gs - Gw) / Gw)
  /// 出典: ボーリングポケットブック 泥水理論
  double calculateMaxSlimeParticleDiameter({
    required double waterVelocityCmPerSec, // 上昇流速 v [cm/s]
    required double rockSpecificGravity, // 岩石粒子比重 Gs (例: 2.65)
    required double fluidSpecificGravity, // 流体比重 Gw (例: 1.05)
  }) {
    if (fluidSpecificGravity <= 0) return 0.0;
    final double densityFactor = (rockSpecificGravity - fluidSpecificGravity) / fluidSpecificGravity;
    return 0.0055 * (waterVelocityCmPerSec * waterVelocityCmPerSec) * densityFactor;
  }
}
