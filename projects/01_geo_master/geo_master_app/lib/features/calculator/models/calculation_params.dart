import 'package:flutter/foundation.dart';

enum PressureUnit {
  mpa('MPa'),
  kgfCm2('kgf/cm²');

  final String label;
  const PressureUnit(this.label);
}

enum PrimeMoverType {
  electric('電動機 (モータ)'),
  engine('内燃機関 (ディーゼル/ガソリン)');

  final String label;
  const PrimeMoverType(this.label);
}

enum FluidType {
  freshWater('清水 (効率目安: 0.80〜0.90)'),
  mud('泥水 (効率目安: 0.75〜0.85)');

  final String label;
  const FluidType(this.label);
}

@immutable
class PumpCalculationInput {
  final double pressure; // 圧力
  final PressureUnit pressureUnit; // 圧力単位
  final double flowRate; // 吐出量 Q [L/min]
  final double efficiencyPercent; // ポンプ効率 η [%] (例: 80.0)
  final PrimeMoverType primeMoverType; // 原動機区分
  final FluidType fluidType; // 流体区分

  const PumpCalculationInput({
    required this.pressure,
    required this.pressureUnit,
    required this.flowRate,
    required this.efficiencyPercent,
    required this.primeMoverType,
    required this.fluidType,
  });

  PumpCalculationInput copyWith({
    double? pressure,
    PressureUnit? pressureUnit,
    double? flowRate,
    double? efficiencyPercent,
    PrimeMoverType? primeMoverType,
    FluidType? fluidType,
  }) {
    return PumpCalculationInput(
      pressure: pressure ?? this.pressure,
      pressureUnit: pressureUnit ?? this.pressureUnit,
      flowRate: flowRate ?? this.flowRate,
      efficiencyPercent: efficiencyPercent ?? this.efficiencyPercent,
      primeMoverType: primeMoverType ?? this.primeMoverType,
      fluidType: fluidType ?? this.fluidType,
    );
  }
}

@immutable
class PumpCalculationResult {
  final double normalizedPressureKgf; // kgf/cm² 換算値
  final double decimalEfficiency; // 小数点効率 (η)
  final double electricPowerKw; // 電動機所要出力 W [kW]
  final double requiredHorsepowerPs; // 所要馬力 H [PS]
  final bool isEngineApplied; // エンジン2割増し(×1.2)適用有無
  final String formulaExplanation; // ポケットブック理論解説テキスト

  const PumpCalculationResult({
    required this.normalizedPressureKgf,
    required this.decimalEfficiency,
    required this.electricPowerKw,
    required this.requiredHorsepowerPs,
    required this.isEngineApplied,
    required this.formulaExplanation,
  });
}
