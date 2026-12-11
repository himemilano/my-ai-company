import '../models/drilling_condition_model.dart';

class DrillingEvaluator {
  static EvaluationResult evaluate({
    required GeologyType geology,
    required BitType bit,
    required double loadKgf,
    required double rpm,
    required double waterFlowLmin,
  }) {
    final warnings = <String>[];
    final theoryNotes = <String>[];
    double penalty = 0.0;

    // 1. ビット選定チェック (表2.8準拠)
    String bitVerdict = '';
    switch (geology) {
      case GeologyType.softClay:
        if (bit == BitType.wing) {
          bitVerdict = '最適選定: 粘性土に適したウイングビットです。';
        } else {
          bitVerdict = '選定不適: 軟弱粘性土ではメタルクラウンまたはウイングビットを選定してください。';
          penalty += 30;
          warnings.add('ダイヤビットは軟弱土では目詰まりを起こし、不経済です。');
        }
        break;

      case GeologyType.softRock:
        if (bit == BitType.metalCrown) {
          bitVerdict = '最適選定: 新第三紀泥岩・砂岩には経済性に優れるメタルビットが最適です。';
        } else if (bit == BitType.surfaceDiamond) {
          bitVerdict = '許容: ダイヤモンドも可能ですが、メタルビットの方が経済的です。';
          penalty += 10;
        } else {
          bitVerdict = '不適: インプリ型はマトリックスが摩耗せず自生作用が働きません。';
          penalty += 25;
        }
        break;

      case GeologyType.mediumHardRock:
        if (bit == BitType.metalCrown || bit == BitType.surfaceDiamond) {
          bitVerdict = '適正選定: 中硬岩にはメタルビット（低速）またはサーフェスダイヤが適します。';
        } else {
          bitVerdict = '不適選定: 適切な切削能力を持つビットを選定してください。';
          penalty += 20;
        }
        break;

      case GeologyType.hardRock:
        if (bit == BitType.surfaceDiamond || bit == BitType.impregnatedDiamond) {
          bitVerdict = '最適選定: 硬岩にはダイヤモンドビットによる切削作用が不可欠です。';
        } else {
          bitVerdict = '危険: メタルビットではチップが圧壊・急速摩耗し掘進不能になります。';
          penalty += 35;
          warnings.add('硬岩に対するメタルビットの使用はチップ脱落事故の原因になります。');
        }
        break;

      case GeologyType.extremeHardRock:
        if (bit == BitType.impregnatedDiamond) {
          bitVerdict = '最適選定: 極硬岩には自生作用（セルフシャープニング）を持つインプリビット一択です。';
        } else {
          bitVerdict = '重大な選定ミス: 極硬岩にサーフェス型を使用するとダイヤが即座に脱落・破壊されます。';
          penalty += 40;
          warnings.add('極硬岩には微粒パウダーダイヤを焼結したインプリグネーテッド型が必須です。');
        }
        break;
    }

    // 2. 掘進3条件の判定 (表3.1 深度50m/孔径66mm基準)
    // 荷重判定
    if (geology == GeologyType.softClay) {
      if (loadKgf > 100) {
        warnings.add('過大荷重: コア詰まり・サンプラーの押し潰し破損のリスクがあります。');
        penalty += 15;
      }
    } else if (bit == BitType.metalCrown) {
      // 表3.1: 66mmメタル = 荷重150〜300kgf, 回転70〜150rpm
      if (loadKgf < 150) {
        warnings.add('荷重不足: メタルビットの切刃が岩盤に食い込まず掘進速度が停滞します。');
        penalty += 10;
      } else if (loadKgf > 300) {
        warnings.add('過大荷重: メタルチップの破損やロッド座屈振動を誘発します。');
        penalty += 15;
      }
    } else if (bit == BitType.impregnatedDiamond || bit == BitType.surfaceDiamond) {
      // 表3.1: ダイヤモンド = 450kgf前後推奨
      if (loadKgf < 300) {
        warnings.add('荷重不足: ダイヤモンドビットの自生作用に必要なマトリックス研削圧が得られません。');
        penalty += 15;
      } else if (loadKgf > 600) {
        warnings.add('過大荷重: ロッドのねじれ切断やダイヤモンドの異常偏摩耗を招きます。');
        penalty += 20;
      }
    }

    // 回転数判定
    if (bit == BitType.metalCrown) {
      if (rpm > 150) {
        warnings.add('高速回転危険: メタルビットでの高速回転は超硬チップの焼き付きを招きます (推奨: 70〜150rpm)。');
        penalty += 20;
      }
    } else if (bit == BitType.impregnatedDiamond) {
      if (rpm < 180) {
        warnings.add('低速回転不適: インプリビットは高速回転 (200〜400rpm) で真価を発揮します。');
        penalty += 15;
      }
    }

    // 送水量判定 (表3.1 & 流速ルール)
    if (waterFlowLmin < 15) {
      warnings.add('重大警告: 送水量不足によりスライム排出不能・ビット焼き付き（700℃酸化）の恐れがあります。');
      penalty += 30;
    } else if (waterFlowLmin > 50) {
      warnings.add('送水量過剰: 水圧によるコア洗掘（流失）および孔壁の侵食崩落を誘発します。');
      penalty += 15;
    }

    // 3. 理論エビデンス（納得解説）の付与
    theoryNotes.add('ボーリングポケットブック理論: 掘進速度は荷重と回転数に比例するが、送水量によるビット冷却（700℃以上の酸化防止）と上昇流速25〜40cm/sの維持が成立条件となる。');
    if (bit == BitType.impregnatedDiamond) {
      theoryNotes.add('自生作用メカニズム: マトリックス金属がスライムで摩耗しながら、常に下層の新鮮な極微粒ダイヤモンド刃を露出させて掘進する。');
    }

    final calculatedScore = (100.0 - penalty).clamp(0.0, 100.0);
    return EvaluationResult(
      isOptimal: calculatedScore >= 80.0,
      score: calculatedScore,
      bitVerdict: bitVerdict,
      warnings: warnings,
      theoryNotes: theoryNotes,
    );
  }
}
