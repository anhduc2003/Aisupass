import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// 提交说明对话框；返回 null 表示取消。
Future<String?> showGithubCommitDialog(
  BuildContext context, {
  required String initialMessage,
  String? title,
  String? confirmLabel,
  bool destructive = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => _CommitDialog(
      initialMessage: initialMessage,
      title: title,
      confirmLabel: confirmLabel,
      destructive: destructive,
    ),
  );
}

class _CommitDialog extends HookWidget {
  const _CommitDialog({
    required this.initialMessage,
    this.title,
    this.confirmLabel,
    this.destructive = false,
  });

  final String initialMessage;
  final String? title;
  final String? confirmLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = useTextEditingController(
      text: initialMessage,
    );
    final ValueNotifier<String?> error = useState<String?>(null);
    final ColorScheme scheme = context.colorScheme;

    void submit() {
      final String message = controller.text.trim();
      if (message.isEmpty) {
        error.value = context.l10n.githubCommitMessageRequired;
        return;
      }
      Navigator.of(context).pop(message);
    }

    return AlertDialog(
      title: Text(title ?? context.l10n.githubCommitTitle),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          style: TextStyle(fontSize: 13.5, color: scheme.onSurface),
          decoration: InputDecoration(
            labelText: context.l10n.githubCommitMessageLabel,
            errorText: error.value,
          ),
          onSubmitted: (_) => submit(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.githubCancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: scheme.error)
              : null,
          onPressed: submit,
          child: Text(confirmLabel ?? context.l10n.githubCommitAction),
        ),
      ],
    );
  }
}
