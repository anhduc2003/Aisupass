import 'package:flutter/material.dart';

/// 圆形 GitHub 头像；链接为空或加载失败时显示占位图标。
class GithubAvatar extends StatelessWidget {
  const GithubAvatar({super.key, required this.url, this.size = 40});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        shape: BoxShape.circle,
        border: Border.all(color: scheme.outline.withValues(alpha: 0.18)),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.trim().isEmpty
          ? _placeholder(scheme)
          : Image.network(
              url,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, _, _) => _placeholder(scheme),
            ),
    );
  }

  Widget _placeholder(ColorScheme scheme) => Center(
    child: Icon(
      Icons.person_rounded,
      size: size * 0.52,
      color: scheme.onSurfaceVariant,
    ),
  );
}
