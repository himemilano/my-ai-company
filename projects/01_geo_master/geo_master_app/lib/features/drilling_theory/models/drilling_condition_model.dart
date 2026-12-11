enum GeologyType {
  softClay('軟弱地盤・粘性土', 'N値 < 10 (沖積層)', 66),
  softRock('軟岩 (泥岩・砂岩)', '圧縮強度 100〜500 kgf/cm²', 66),
  mediumHardRock('中硬岩 (片岩・石灰岩)', '圧縮強度 500〜1200 kgf/cm²', 66),
  hardRock('硬岩 (花崗岩・安山岩)', '圧縮強度 1200〜1800 kgf/cm²', 66),
  extremeHardRock('極硬岩 (珪岩・チャート)', '圧縮強度 > 1800 kgf/cm²', 66);

  final String label;
  final String description;
  final double standardDiameterMm;

  const GeologyType(this.label, this.description, this.standardDiameterMm);
}

enum BitType {
  wing('メタルビット / ウイング', '軟弱地盤用。スライム排出重視'),
  metalCrown('メタルクラウン (超硬チップ)', '軟岩〜中硬岩用。低速・高荷重'),
  surfaceDiamond('サーフェスセット ダイヤ', '中硬岩〜硬岩用。大粒〜小粒ダイヤ直接切削'),
  impregnatedDiamond('インプリグネーテッド ダイヤ', '硬岩〜極硬岩・破砕帯。粉末焼結・自生作用');

  final String label;
  final String note;

  const BitType(this.label, this.note);
}

class EvaluationResult {
  final bool isOptimal;
  final double score; // 0.0 〜 100.0
  final String bitVerdict;
  final List<String> warnings;
  final List<String> theoryNotes;

  const EvaluationResult({
    required this.isOptimal,
    required this.score,
    required this.bitVerdict,
    required this.warnings,
    required this.theoryNotes,
  });
}
