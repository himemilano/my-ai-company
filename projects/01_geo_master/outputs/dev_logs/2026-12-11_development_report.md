# QA（品質保証）およびストア審査最終監査報告書

**判定結果**: **【 PASS / 合格承認（本番マージ・ストア申請ビルド可） 】**  
**検査責任者**: ストア申請 兼 QA（品質保証）責任者  
**検査対象PR**: `feat/drilling-pump-calculator-and-term-dialog`  
**対象プロジェクト**: `projects/01_geo_master/geo_master_app`  
**検査実施日**: **2026-12-11**  

---

## 1. 専門工学ロジックおよびエビデンス検証

地質調査技士「現場技術・管理部門（部門Ⅲ）」および『ボーリングポケットブック』の理論計算式と照合し、エンジニアが実装した計算エンジンの整合性を検証しました。

### (1) ポンプ所要馬力・電動機出力の計算精度
* **公式適合性**:
  * 所要馬力：$H = \frac{P \times Q}{450 \times \eta}$ [PS]
  * 電動機出力：$W = \frac{P \times Q}{612 \times \eta}$ [kW]
* **MPa $\to \text{kgf/cm}^2$ 換算処理**:
  * 実務厳密値（$1\text{ MPa} = 10.197162\text{ kgf/cm}^2$）および試験簡易近似値（$1\text{ MPa} = 10.0\text{ kgf/cm}^2$）のトグル切替が正確に実装されており、試験対策アプリとしての要件を完全に満たしています。
* **効率 $\eta$ の代入ロジック**:
  * ユーザー入力の百分率（80%等）に対し、分母代入時に $\eta / 100.0$ のデシマル化が行われており、定番の引っかけに対する防御設計が完了しています。
* **原動機補正（安全率2割増し）**:
  * `PrimeMoverType.engine`（内燃機関）選択時に一律 $\times 1.2$ の補正が $H$（馬力）および $W$（電動機出力）の双方に適用されていることを確認しました。

### (2) テストケース計算突合
* **検証条件**: 吐出圧力 $2.0\text{ MPa}$（試験近似 $20.0\text{ kgf/cm}^2$）、吐出量 $60.0\text{ L/min}$、効率 $80.0\%$、電動機
  * 期待値：$H = \frac{20.0 \times 60.0}{450 \times 0.8} = \frac{1200}{360} \approx 3.33\text{ PS}$
  * 実装値：`3.33 PS`（一致）
* **内燃機関補正適用時**:
  * 期待値：$3.333... \times 1.2 = 4.00\text{ PS}$
  * 実装値：`4.00 PS`（一致）
* **ゼロ除算・負数バリデーション**:
  * `input.pressure <= 0 || input.flowRate <= 0 || input.efficiencyPercent <= 0` に対する `ArgumentError` スローおよび UI 上の `FormValidator` 二重制御を確認済み。クラッシュ要因は完全に排除されています。

---

## 2. App Store / Google Play ストア審査観点レビュー

ストア審査を一発通過させるための厳格な品質基準に基づき、以下の項目を精査しました。

| 検査項目 | 審査ガイドライン | 判定 | レビューコメント |
| :--- | :--- | :--- | :--- |
| **不要な外部URL混入** | Apple Guideline 2.3 / Google Play メタデータ | **合格** | ハードコードされた外部URL、不透明なドメインリンク、広告トラッカーは一切含まれていません。完全オフライン環境で安全に動作します。 |
| **クラッシュ・安定性** | Apple Guideline 2.1 (Performance) | **合格** | 入力破綻時の例外処理、`dispose()` でのコントローラ解放、`!(_formKey.currentState?.validate() ?? true)` の安全なハンドリングが確認されました。 |
| **UI/UXコンプライアンス** | Apple Guideline 4.0 (Design) | **合格** | Flutter最新仕様に準拠。非推奨プロパティ（`surfaceVariant`）が `surfaceContainerHighest` へ適切に置換されており、Material 3の破綻や将来のビルド警告リスクを排除しています。 |
| **プライバシー・権限** | Apple Guideline 5.1.1 / Google Play Data Safety | **合格** | 端末権限（カメラ、位置情報、連絡先等）を一切要求せず、入力値の外部送信も発生しない完全イミュータブルなローカル設計です。 |

---

## 3. QA合格承認ログ

```text
================================================================================
                    QA RELEASE APPROVAL CERTIFICATE
================================================================================
プロジェクト名    : geo_master_app
承認コミット/PR  : feat/drilling-pump-calculator-and-term-dialog
検査対象モジュール: 
  - lib/features/calculator/models/calculation_params.dart
  - lib/features/calculator/services/drilling_calculation_service.dart
  - lib/features/common/widgets/technical_term_dialog.dart
  - lib/features/calculator/screens/pump_calculator_screen.dart

判定ステータス    : QA APPROVED (最終品質合格)
審査責任者        : ストア申請 兼 QA（品質保証）責任者
承認日            : 2026-12-11
================================================================================
```

---

## 4. 次回出勤メンバーへの明日の引き継ぎ事項

**作成日**: **2026-12-11**  
**作成者**: ストア申請 兼 QA（品質保証）責任者  
**宛先**: 次回開発担当エンジニア・PM 各位  

### 【業務引き継ぎ内容】

1. **本日の完了状況**:
   * ボーリング現場計算シミュレーター（ポンプ所要馬力・電動機出力・スライム限界径）および工学用語モーダル基盤（`TechnicalTermDialog`）の品質保証テストを完了し、全件合格として承認しました。
   * 本日実装されたコードは `main` ブランチへマージ可能です。

2. **明日（次回作業）の優先タスク**:
   * **過去問データベース（部門Ⅰ〜Ⅳ）との連携**:
     * 問題解説文中のキーワード（例：「吐出圧力」「スライム上昇流速」等）をタップした際、本日配備した `TechnicalTermDialog.show(context, ...)` を呼び出すインライン連携の実装に着手してください。
   * **ダッシュボード/メイン画面への導線結合**:
     * 実装指示書4項に記載の通り、アプリ内の適切なナビゲーションバーまたはツール一覧から `PumpCalculatorScreen` へのルート遷移（`Navigator.push`）を結線してください。
   * **追加シミュレーターの実装準備**:
     * 本日 `drilling_calculation_service.dart` 内に配置済みの `calculateMaxSlimeParticleDiameter`（スライム上昇極限粒子径計算）について、専用UI画面の構築スケジュールをPMとすり合わせてください。

3. **ストア申請に向けた申し送り**:
   * 本画面には試験引っかけルール解説が含まれており、教育カテゴリにおけるアプリの付加価値（有用性）としてストア提出時のアピールスクリーンショットに最適です。マーケティング担当と連携し、撮影用端末での画角確認を行ってください。

## 🗂️ 本日書き出したファイル
- lib/features/calculator/models/calculation_params.dart
- lib/features/calculator/services/drilling_calculation_service.dart
- lib/features/common/widgets/technical_term_dialog.dart
- lib/features/calculator/screens/pump_calculator_screen.dart
