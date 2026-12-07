import 'package:flutter/material.dart';

/// GitHub 语言圆点颜色，取 GitHub 官方 linguist 色值。
const Map<String, Color> _languageColors = <String, Color>{
  'C': Color(0xFF555555),
  'C#': Color(0xFF178600),
  'C++': Color(0xFFF34B7D),
  'CSS': Color(0xFF563D7C),
  'Dart': Color(0xFF00B4AB),
  'Go': Color(0xFF00ADD8),
  'HTML': Color(0xFFE34C26),
  'Java': Color(0xFFB07219),
  'JavaScript': Color(0xFFF1E05A),
  'Kotlin': Color(0xFFA97BFF),
  'Lua': Color(0xFF000080),
  'Objective-C': Color(0xFF438EFF),
  'PHP': Color(0xFF4F5D95),
  'Python': Color(0xFF3572A5),
  'Ruby': Color(0xFF701516),
  'Rust': Color(0xFFDEA584),
  'Shell': Color(0xFF89E051),
  'Swift': Color(0xFFF05138),
  'TypeScript': Color(0xFF3178C6),
  'Vue': Color(0xFF41B883),
};

/// 未知语言用主题主色兜底。
Color githubLanguageColor(String language, Color fallback) =>
    _languageColors[language] ?? fallback;
