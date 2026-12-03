/// 「扩展提示词」的本地兜底与提示词构造。
///
/// 为什么要有本地兜底：这个按钮的承诺是「点一下就能把这句话写清楚」，不能因为
/// 用户没配好 AI、或者模型接口临时抽风就什么都不给。AI 可用时用模型改写，不可用
/// 时用这里拼出来的结构化模板——两者都能让助手少猜、少跑偏。
library;

/// 模板里用到的文案，由界面按当前语言传入。
///
/// 放在 domain 层而不是直接读 l10n：这段逻辑要能被单测覆盖，不该依赖 BuildContext。
class PromptExpandLabels {
  const PromptExpandLabels({
    required this.goal,
    required this.context,
    required this.steps,
    required this.constraints,
    required this.output,
    required this.contextLines,
    required this.stepLines,
    required this.constraintLines,
    required this.outputLines,
  });

  final String goal;
  final String context;
  final String steps;
  final String constraints;
  final String output;

  /// 「需要先查清楚的事实」条目。
  final List<String> contextLines;

  /// 「按这个顺序做」条目。
  final List<String> stepLines;

  /// 「不许越界」条目。
  final List<String> constraintLines;

  /// 「怎么回话」条目。
  final List<String> outputLines;
}

/// 把一句短请求拼成结构化提示词。
///
/// 结构固定为：目标 → 需要先核查的事实 → 处理顺序 → 约束 → 输出格式。这五段正好
/// 对应助手最容易跑偏的五个地方：忘了要做什么、不看设备就下结论、跳步骤、越权
/// 建议外部工具、写了一堆没用的铺垫。
String buildLocalExpandedPrompt(
  String input,
  PromptExpandLabels labels,
) {
  final String request = input.trim();
  final StringBuffer buffer = StringBuffer()
    ..writeln('${labels.goal}:')
    ..writeln(request)
    ..writeln()
    ..writeln('${labels.context}:')
    ..writeAll(labels.contextLines.map((String line) => '- $line\n'))
    ..writeln()
    ..writeln('${labels.steps}:')
    ..writeAll(
      labels.stepLines.indexed.map(
        ((int, String) item) => '${item.$1 + 1}. ${item.$2}\n',
      ),
    )
    ..writeln()
    ..writeln('${labels.constraints}:')
    ..writeAll(labels.constraintLines.map((String line) => '- $line\n'))
    ..writeln()
    ..writeln('${labels.output}:')
    ..writeAll(labels.outputLines.map((String line) => '- $line\n'));

  return buffer.toString().trimRight();
}

/// 让模型改写提示词时用的系统指令。
///
/// [languageName] 是输出语言（「tiếng Việt」/「Chinese」/「English」），由界面按
/// 当前界面语言传入：用户在用越南语界面时，扩出来的提示词也该是越南语。
String promptExpandSystemInstruction(String languageName) => '''
You rewrite short user requests into precise prompts for an on-device Android
assistant that has real tools (device info, ADB shell, kernel profiles, payload
catalog, web/Coolapk search). The rewritten prompt is what the assistant will
receive, so it must make the assistant act instead of guessing.

Rules:
1. Keep the user's intent exactly. Never add requirements the user did not ask
   for, never invent device details, model names or version numbers.
2. Add what is missing for a good answer: the concrete goal, the facts that must
   be checked on the device first, the order of work, and the constraints.
3. Constraints must include: conclusions only from tool results, no guessing, no
   suggesting tools or flashing methods that are not in the assistant's tool
   list, no filler.
4. Ask for a short, structured answer: conclusion first, then evidence, then
   what is still unknown and the next action.
5. Output ONLY the rewritten prompt, in $languageName, as plain text. No
   preamble, no explanation, no markdown code fence, no quoting of this
   instruction.
''';
