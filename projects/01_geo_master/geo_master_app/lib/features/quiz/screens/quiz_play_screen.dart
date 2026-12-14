import 'package:flutter/material.dart';
import '../widgets/interactive_explorable_text.dart';

class QuizQuestion {
  final String id;
  final String category;
  final String statement;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.category,
    required this.statement,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class QuizPlayScreen extends StatefulWidget {
  final List<QuizQuestion>? questions;

  const QuizPlayScreen({super.key, this.questions});

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  late final List<QuizQuestion> _questionList;
  int _currentIndex = 0;
  int? _selectedAnswerIndex;
  bool _hasAnswered = false;
  int _correctCount = 0;

  @override
  void initState() {
    super.initState();
    _questionList = widget.questions ?? _getSampleQuestions();
  }

  List<QuizQuestion> _getSampleQuestions() {
    return const [
      QuizQuestion(
        id: 'q_001',
        category: '現場技術・機械構造',
        statement: 'インプリグネーテッドビットによる削孔において、マトリックスの適切な摩耗によって新しいダイヤモンド粒子が次々に露出して切削性能を維持する現象を自生作用という。また、孔内循環時のトラブルである逸水を防ぐための管理として、泥水中の砂分管理も極めて重要である。この記述に関する次の記述のうち、最も適切なものはどれか。',
        options: [
          '自生作用はメタルクラウンでのみ発生し、ダイヤモンドビットでは生じない。',
          '泥水中の砂分が5%を超えるとマッドケーキが急激に肥厚し、逸水やツールの抑留事故リスクが増大する。',
          '逸水が生じた場合は給進圧力を最大にしてスイベルヘッドの回転数を倍加させる。',
          '固定ピストン式サンプラーは砂礫層の掘進ビットとして直接回転圧入される。',
        ],
        correctIndex: 1,
        explanation: '正解は「泥水中の砂分が5%を超えるとマッドケーキが急激に肥厚し、逸水やツールの抑留事故リスクが増大する。」です。\nボーリングポケットブック泥水管理基準において、泥水中の砂分は5%以下を厳守と規定されています。砂分過多はマッドケーキ肥厚、脱水量増大を招き孔壁崩壊や抑留を誘発します。また自生作用はインプリグネーテッドビット固有の機能であり、スイベルヘッドや固定ピストン式サンプラーの各仕様に基づいた適切な管理が求められます。',
      ),
      QuizQuestion(
        id: 'q_002',
        category: '調査・サンプリング',
        statement: '標準貫入試験において地盤の硬軟を判定するN値の測定に関する次の記述のうち、JIS A 1219の規定に照らして最も適切なものはどれか。',
        options: [
          '孔底にスライムが残留していてもN値測定値には全く影響を与えない。',
          '質量63.5kgのドライブハンマーを75cm自由落下させ、サンプラーを30cm貫入させる打撃回数をN値とする。',
          '本打ち30cmを測定後、最後に予備打ち15cmを実施して合計回数を記録する。',
          '軟弱粘性土の品質ランクA不攪乱試料採取にはスプリットサンプラーをそのまま用いる。',
        ],
        correctIndex: 1,
        explanation: '正解は「質量63.5kgのドライブハンマーを75cm自由落下させ、サンプラーを30cm貫入させる打撃回数をN値とする。」です。\nJIS A 1219規定により、予備打ち15cm後に本打ち30cmを測定します。孔底スライムの残留はN値を不当に小さく評価する最大要因です。なお、軟弱粘土の品質ランクA採取には固定ピストン式サンプラーが使用されます。',
      ),
    ];
  }

  void _onOptionSelected(int index) {
    if (_hasAnswered) return;
    setState(() {
      _selectedAnswerIndex = index;
      _hasAnswered = true;
      if (index == _questionList[_currentIndex].correctIndex) {
        _correctCount++;
      }
    });
  }

  void _onNextQuestion() {
    if (_currentIndex < _questionList.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswerIndex = null;
        _hasAnswered = false;
      });
    } else {
      _showResultDialog();
    }
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('演習完了'),
        content: Text('全${_questionList.length}問中、$_correctCount問正解しました！'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _currentIndex = 0;
                _selectedAnswerIndex = null;
                _hasAnswered = false;
                _correctCount = 0;
              });
            },
            child: const Text('もう一度挑戦'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
            ),
            child: const Text('終了する'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionStatement(String statement) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '【問題】※下線付き専門用語をタップすると解説を確認できます',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          InteractiveExplorableText(
            text: statement,
            baseStyle: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPocketbookExplanation(String explanation, bool isCorrect) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCorrect ? const Color(0xFF86EFAC) : const Color(0xFFFECACA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? '正解！理論解説' : '不正解…理論解説で復習',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isCorrect ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InteractiveExplorableText(
            text: explanation,
            baseStyle: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF1E293B)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentQ = _questionList[_currentIndex];
    final isCorrect = _selectedAnswerIndex == currentQ.correctIndex;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          '過去問理論演習',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 進捗バー
            LinearProgressIndicator(
              value: (_currentIndex + 1) / _questionList.length,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
              minHeight: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // カテゴリ・問題番号
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0E7FF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            currentQ.category,
                            style: const TextStyle(
                              color: Color(0xFF1E3A8A),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '第 ${_currentIndex + 1} 問 / 全 ${_questionList.length} 問',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 問題文エリア（InteractiveExplorableText）
                    _buildQuestionStatement(currentQ.statement),
                    const SizedBox(height: 16),

                    // 選択肢一覧
                    ...List.generate(currentQ.options.length, (index) {
                      final optionText = currentQ.options[index];
                      Color tileColor = Colors.white;
                      Color borderColor = const Color(0xFFCBD5E1);
                      Color textColor = const Color(0xFF334155);

                      if (_hasAnswered) {
                        if (index == currentQ.correctIndex) {
                          tileColor = const Color(0xFFDCFCE7);
                          borderColor = const Color(0xFF22C55E);
                          textColor = const Color(0xFF14532D);
                        } else if (_selectedAnswerIndex == index) {
                          tileColor = const Color(0xFFFEE2E2);
                          borderColor = const Color(0xFFEF4444);
                          textColor = const Color(0xFF7F1D1D);
                        }
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => _onOptionSelected(index),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: tileColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor, width: 1.5),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _hasAnswered && index == currentQ.correctIndex
                                        ? const Color(0xFF22C55E)
                                        : const Color(0xFFF1F5F9),
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: _hasAnswered && index == currentQ.correctIndex
                                          ? Colors.white
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    optionText,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: textColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    // 解答後：ポケットブック理論解説ブロック（InteractiveExplorableText）
                    if (_hasAnswered) ...[
                      _buildPocketbookExplanation(currentQ.explanation, isCorrect),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _onNextQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            _currentIndex < _questionList.length - 1 ? '次の問題へ進む' : '演習結果を確認する',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
