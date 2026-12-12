import 'dart:math';

enum FluidType {
  freshWater(name: '清水', defaultEfficiency: 0.85, specificGravity: 1.0),
  mud(name: '泥水', defaultEfficiency: 0.80, specificGravity: 1.05);

  final String name;
  final double defaultEfficiency;
  final double specificGravity;

  const FluidType({
    required this.name,
    required this.defaultEfficiency,
    required this.specificGravity,
  });
}

enum PrimeMover {
  motor(name: '電動機 (モータ)', factor: 1.0),
  engine(name: '内燃機関 (エンジン)', factor: 1.2); // エンジンは2割増し

  final String name;
  final double factor;

  const PrimeMover({
    required this.name,
    required this.factor,
  });
}

class PumpCalculationInput {
  final double pressureMpa;
  final double flowRateLmin;
  final FluidType fluidType;
  final PrimeMover primeMover;
  final double? customEfficiency; // 0.0〜1.0
  final bool useExactConversion; // true: 10.197, false: 10.0 (試験用簡易計算)

  PumpCalculationInput({
    required this.pressureMpa,
    required this.flowRateLmin,
    this.fluidType = FluidType.mud,
    this.primeMover = PrimeMover.motor,
    this.customEfficiency,
    this.useExactConversion = false,
  });

  double get efficiency => customEfficiency ?? fluidType.defaultEfficiency;
  double get pressureKgf =>
      pressureMpa * (useExactConversion ? 10.197 : 10.0);
}

class PumpCalculationResult {
  final double pressureKgf;
  final double powerKw;
  final double horsepowerPs;
  final double maxSlimeDiameterMm; // スライム最大粒子径
  final String pocketBookExplanation;

  PumpCalculationResult({
    required this.pressureKgf,
    required this.powerKw,
    required this.horsepowerPs,
    required this.maxSlimeDiameterMm,
    required this.pocketBookExplanation,
  });
}

class PumpCalculatorService {
  static PumpCalculationResult calculate(PumpCalculationInput input) {
    final p = input.pressureKgf;
    final q = input.flowRateLmin;
    final eta = input.efficiency;
    final factor = input.primeMover.factor;

    if (eta <= 0 || p < 0 || q < 0) {
      throw ArgumentError('入力値が不正です。');
    }

    // 基本計算式 (ボーリングポケットブック準拠)
    // W = (P * Q) / (612 * η)
    // H = (P * Q) / (450 * η)
    final baseKw = (p * q) / (612.0 * eta);
    final basePs = (p * q) / (450.0 * eta);

    final finalKw = baseKw * factor;
    final finalPs = basePs * factor;

    // スライム限界粒子径の簡易算定 (標準流速 30cm/s と仮定した場合の目安)
    const double assumedVelocity = 30.0; // cm/s
    const double particleDensity = 2.65; // 土粒子比重
    final fluidDensity = input.fluidType.specificGravity;
    final maxDiameter = 0.0055 *
        pow(assumedVelocity, 2) *
        ((particleDensity - fluidDensity) / fluidDensity);

    final explanation = '''
【計算根拠（ボーリングポケットブック準拠）】
・換算圧力 P: ${p.toStringAsFixed(2)} kgf/cm² (${input.useExactConversion ? '厳密換算 10.197' : '試験簡略換算 10.0'})
・吐出量 Q: ${q.toStringAsFixed(1)} L/min
・効率 η: ${(eta * 100).toStringAsFixed(1)} % (${input.fluidType.name}標準)
・原動機区分: ${input.primeMover.name} (補正係数: ×${factor.toStringAsFixed(1)})

■ 出力計算式:
  電動機出力 W = (P × Q) / (612 × η) × 係数 = ${finalKw.toStringAsFixed(2)} kW
  所要馬力   H = (P × Q) / (450 × η) × 係数 = ${finalPs.toStringAsFixed(2)} PS
※内燃機関(エンジン)を使用する場合は出力ロスを考慮し、規定通り2割増し(×1.2)を適用しています。
''';

    return PumpCalculationResult(
      pressureKgf: p,
      powerKw: finalKw,
      horsepowerPs: finalPs,
      maxSlimeDiameterMm: maxDiameter,
      pocketBookExplanation: explanation,
    );
  }
}
