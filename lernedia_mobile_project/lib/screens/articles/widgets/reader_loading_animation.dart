
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class ReaderLoadingAnimation extends StatefulWidget {
  const ReaderLoadingAnimation({super.key});

  @override
  State<ReaderLoadingAnimation> createState() =>
      _ReaderLoadingAnimationState();
}

class _ReaderLoadingAnimationState
    extends State<ReaderLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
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
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, -7 * _controller.value),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 52,
                color: AppColors.action,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Preparing your reading...',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Gathering knowledge, one page at a time.',
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
