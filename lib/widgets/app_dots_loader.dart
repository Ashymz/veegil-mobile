import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

/// Dot wave loader matching in-button / auth loading style.
class AppDotsLoader extends StatelessWidget {
  const AppDotsLoader({
    super.key,
    this.color,
    this.size = 20,
  });

  /// Defaults to [Theme] primary / accent when omitted.
  final Color? color;
  final double size;

  /// Compact loader for buttons and inline rows.
  const AppDotsLoader.button({
    super.key,
    this.color = Colors.white,
    this.size = 22,
  });

  /// Page-level centered loader.
  const AppDotsLoader.page({
    super.key,
    this.color,
    this.size = 42,
  });

  /// Overlay / sheet processing state.
  const AppDotsLoader.sheet({
    super.key,
    this.color,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? Theme.of(context).colorScheme.primary;
    return LoadingAnimationWidget.staggeredDotsWave(
      color: resolved,
      size: size,
    );
  }
}

/// Convenience centered page/sheet loading block with optional caption.
class AppLoadingBlock extends StatelessWidget {
  const AppLoadingBlock({
    super.key,
    this.message,
    this.size = 42,
    this.color,
  });

  final String? message;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppDotsLoader(color: color ?? theme.colorScheme.primary, size: size),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
