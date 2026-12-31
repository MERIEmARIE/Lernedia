
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';

class ArticleErrorAnimation extends StatefulWidget {
  final VoidCallback onRetry;

  const ArticleErrorAnimation({
    super.key,
    required this.onRetry,
  });

  @override
  State<ArticleErrorAnimation> createState() =>
      _ArticleErrorAnimationState();
}

class _ArticleErrorAnimationState
    extends State<ArticleErrorAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(
                0,
                -6 * _controller.value,
              ),
              child: Icon(
                Icons.travel_explore_rounded,
                size: 58,
                color: AppColors.action,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noDiscoveriesThisTime,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.articleLoadErrorMessage,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: widget.onRetry,
              child: Text(l10n.tryAgain),
            ),
          ],
        );
      },
    );
  }
}
