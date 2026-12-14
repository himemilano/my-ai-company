import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/glossary_term.dart';
import 'term_detail_bottom_sheet.dart';

class InteractiveExplorableText extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;
  final TextStyle highlightStyle;

  const InteractiveExplorableText({
    super.key,
    required this.text,
    this.baseStyle = const TextStyle(
      fontSize: 15,
      height: 1.6,
      color: Color(0xFF1E293B),
    ),
    this.highlightStyle = const TextStyle(
      fontSize: 15,
      height: 1.6,
      color: Color(0xFF2563EB), // 鮮やかなブルー
      fontWeight: FontWeight.bold,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final List<InlineSpan> spans = [];
    final termsMap = BuiltInGlossary.terms;

    if (termsMap.isEmpty || text.isEmpty) {
      return Text(text, style: baseStyle);
    }

    // 登録されている用語を用語長の長い順にソート（最長一致）
    final sortedKeywords = termsMap.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    // 単語一致用正規表現を作成
    final pattern = RegExp(sortedKeywords.map(RegExp.escape).join('|'));
    int currentPosition = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > currentPosition) {
        // マッチ前のプレーンテキスト
        spans.add(TextSpan(
          text: text.substring(currentPosition, match.start),
          style: baseStyle,
        ));
      }

      final matchedWord = match.group(0)!;
      final termData = termsMap[matchedWord];

      spans.add(
        TextSpan(
          text: matchedWord,
          style: highlightStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              if (termData != null) {
                TermDetailBottomSheet.show(context, termData);
              }
            },
        ),
      );

      currentPosition = match.end;
    }

    if (currentPosition < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentPosition),
        style: baseStyle,
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }
}
