/// 对话轮次上的非错误提示，文案由 UI 侧按语言映射。
enum ChatNotice {
  /// 无提示。
  none,
  /// 本轮已渲染需要用户操作的组件，等用户处理完再续跑。
  awaitingUser,
  emptyReply,

  /// 本轮工具调用达到上限，模型被停止；用户再发一条即可继续。
  toolLimit;

  /// 名称解析；非法值回落到 [ChatNotice.none]。
  static ChatNotice fromName(String? value) {
    for (final ChatNotice item in ChatNotice.values) {
      if (item.name == value) return item;
    }
    return ChatNotice.none;
  }
}
