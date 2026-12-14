class GlossaryTerm {
  final String id;
  final String term;
  final String reading;
  final String category; // '掘進理論', '泥水管理', 'サンプリング', '機械構造'
  final String shortDescription;
  final String engineeringEvidence; // ボーリングポケットブック根拠
  final String? formulaText; // 計算式等がある場合
  final List<String> relatedStandards; // JIS A 1219, JGS等

  const GlossaryTerm({
    required this.id,
    required this.term,
    required this.reading,
    required this.category,
    required this.shortDescription,
    required this.engineeringEvidence,
    this.formulaText,
    this.relatedStandards = const [],
  });
}

/// アプリ起動・オフライン時にも確実に動作するビルトイン用語集データ
class BuiltInGlossary {
  static final Map<String, GlossaryTerm> terms = {
    '自生作用': const GlossaryTerm(
      id: 'term_self_sharpening',
      term: '自生作用',
      reading: 'じせいさよう',
      category: '掘進理論',
      shortDescription: 'インプリグネーテッドビットにおいて、マトリックス金属が摩耗しながら新しいダイヤモンド粉末が次々と表面に露出するセルフシャープニング機構。',
      engineeringEvidence: 'ポケットブック理論：地層強度に応じたマトリックス硬さ選定が必須。硬すぎると目詰まりを起こし、軟らかすぎると早期脱落を招く。極硬岩（一軸圧縮強度1800kgf/cm²以上）や破砕帯で最も切削能率を維持できる。',
    ),
    '逸水': const GlossaryTerm(
      id: 'term_mud_loss',
      term: '逸水',
      reading: 'いっすい',
      category: '泥水管理',
      shortDescription: '孔内の循環泥水が地層の亀裂や空洞、砂礫層に吸い込まれ、孔口へ戻ってこなくなる現象。',
      engineeringEvidence: 'ポケットブック理論：泥水圧が地層圧・耐圧強度を上回った場合や開放亀裂で生じる。放置すると孔壁崩壊やツールの抑留（ジャミング）に直結するため、テルストップ（綿実）やテルシール（蛭石）等の逸水防止剤注入、またはセメンティングが必要。',
    ),
    '砂分': const GlossaryTerm(
      id: 'term_sand_content',
      term: '砂分',
      reading: 'さぶん',
      category: '泥水管理',
      shortDescription: '泥水中に混入した掘り屑（スライム）の体積比率。',
      engineeringEvidence: 'ポケットブック基準値：泥水中の砂分は5%以下を厳守。5%を超えると泥膜（マッドケーキ）が急激に肥厚し、脱水量が増加して孔径縮小・抑留事故を引き起こす。200メッシュ（目開き75μm）のふるいで測定する。',
      formulaText: '砂分(%) = (沈殿した砂の体積cc / 泥水全量500cc) × 100',
    ),
    '固定ピストン式サンプラー': const GlossaryTerm(
      id: 'term_stationary_piston',
      term: '固定ピストン式サンプラー',
      reading: 'こていぴすとんしきさんぷらー',
      category: 'サンプリング',
      shortDescription: 'ピストンを定位置に固定した状態でシンウォール管を一定速度で圧入し、管内に負圧（真空吸引）を発生させて試料を保持する器具。',
      engineeringEvidence: 'JGS 1221準拠。軟弱な粘性土から品質ランクA（不攪乱試料：圧密試験・三軸圧縮試験用）を採取するために不可欠。貫入速度は毎秒2〜10cmを維持し、途中で停止させないことで間隙水圧の急変と静止摩擦による試料の乱れを防ぐ。',
      relatedStandards: ['JGS 1221', '品質ランクA適用'],
    ),
    'N値': const GlossaryTerm(
      id: 'term_n_value',
      term: 'N値',
      reading: 'えぬち',
      category: '現場技術',
      shortDescription: '標準貫入試験（SPT）において、質量63.5kgのドライブハンマーを75cm自由落下させ、サンプラーを30cm貫入させるのに要した合計打撃回数。',
      engineeringEvidence: 'JIS A 1219規定。予備打ち15cm後に本打ち30cmを測定。累計50回貫入不能時はその貫入量を記録。孔底スライムの残留はN値を不当に小さく（軟らかく）評価する最大要因であるため清掃徹底が必須。',
      relatedStandards: ['JIS A 1219'],
    ),
    'スイベルヘッド': const GlossaryTerm(
      id: 'term_swivel_head',
      term: 'スイベルヘッド',
      reading: 'すいべるへっど',
      category: '機械構造',
      shortDescription: 'スピンドルを介してボーリングロッドに回転運動と推力（給進・進退）を同時に与えるせん孔装置部。',
      engineeringEvidence: 'ボーリングポケットブック図2.5主要パーツ。油圧フィード式では給圧シリンダーとチャックが連動し、地質強度（軟岩〜極硬岩）に合わせた精密なビット荷重制御を行う。',
    ),
  };
}
