
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class ArticleLoadingAnimation extends StatefulWidget {
  const ArticleLoadingAnimation({super.key});

  @override
  State<ArticleLoadingAnimation> createState() =>
      _ArticleLoadingAnimationState();
}

class _ArticleLoadingAnimationState
    extends State<ArticleLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final movement = _controller.value;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, -8 * movement),
              child: Icon(
                Icons.menu_book_rounded,
                size: 54,
                color: AppColors.action,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Discovering something new...',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Finding an interesting idea for you.',
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
