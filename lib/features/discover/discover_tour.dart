import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';

class AppTourStatus {
  AppTourStatus._();

  static const onboardingCompletedKey = 'onboardingCompleted';
  static const appTourCompletedKey = 'appTourCompleted';

  static bool _startedThisRun = false;

  static Future<bool> shouldShowTour({
    bool forceForLocalTesting = kDebugMode,
  }) async {
    if (forceForLocalTesting) return !_startedThisRun;

    final preferences = await SharedPreferences.getInstance();
    return !_startedThisRun &&
        !(preferences.getBool(appTourCompletedKey) ?? false);
  }

  static void markStarted() {
    _startedThisRun = true;
  }

  static Future<void> markCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(appTourCompletedKey, true);
  }

  @visibleForTesting
  static void resetForTesting() {
    _startedThisRun = false;
  }
}

class DiscoverTour extends StatefulWidget {
  const DiscoverTour({super.key, required this.targetKeys, required this.child})
    : assert(targetKeys.length == _steps.length);

  final List<GlobalKey> targetKeys;
  final Widget child;

  @override
  State<DiscoverTour> createState() => _DiscoverTourState();
}

class _DiscoverTourState extends State<DiscoverTour> {
  final _stackKey = GlobalKey();
  int? _activeStep;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startIfNeeded());
  }

  Future<void> _startIfNeeded() async {
    if (!await AppTourStatus.shouldShowTour() || !mounted) return;

    AppTourStatus.markStarted();
    setState(() => _activeStep = 0);
  }

  Future<void> _showStep(int index) async {
    final targetIndex = _steps[index].targetIndex;
    final targetContext = widget.targetKeys[targetIndex].currentContext;
    if (targetContext != null && index >= 2) {
      await Scrollable.ensureVisible(
        targetContext,

        alignment: 1,
        duration: Duration.zero,
      );
      if (!mounted) return;
      _alignTargetToOverlay(targetContext);
      await WidgetsBinding.instance.endOfFrame;
    }

    if (mounted) setState(() => _activeStep = index);
  }

  void _alignTargetToOverlay(BuildContext targetContext) {
    final targetBox = targetContext.findRenderObject();
    final stackBox = _stackKey.currentContext?.findRenderObject();
    final scrollable = Scrollable.maybeOf(targetContext);
    if (targetBox is! RenderBox ||
        stackBox is! RenderBox ||
        !targetBox.attached ||
        !stackBox.attached ||
        !targetBox.hasSize ||
        !stackBox.hasSize ||
        scrollable == null ||
        !scrollable.position.hasContentDimensions) {
      return;
    }

    final top = stackBox
        .globalToLocal(targetBox.localToGlobal(Offset.zero))
        .dy;
    final bottom = top + targetBox.size.height;
    final adjustment = bottom > stackBox.size.height
        ? bottom - stackBox.size.height
        : top < 0
        ? top
        : 0.0;
    if (adjustment == 0) return;

    final position = scrollable.position;
    position.jumpTo(
      (position.pixels + adjustment)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble(),
    );
  }

  Future<void> _finish() async {
    await AppTourStatus.markCompleted();
    if (mounted) setState(() => _activeStep = null);
  }

  Rect? _targetRect(int index, Size size) {
    final targetContext = widget.targetKeys[index].currentContext;
    final stackContext = _stackKey.currentContext;
    final targetBox = targetContext?.findRenderObject();
    final stackBox = stackContext?.findRenderObject();
    if (targetBox is! RenderBox ||
        stackBox is! RenderBox ||
        !targetBox.attached ||
        !stackBox.attached ||
        !targetBox.hasSize ||
        !stackBox.hasSize) {
      return null;
    }

    final globalOrigin = targetBox.localToGlobal(Offset.zero);
    final origin = stackBox.globalToLocal(globalOrigin);
    final visibleRect = (origin & targetBox.size).intersect(Offset.zero & size);
    return visibleRect.isEmpty ? null : visibleRect;
  }

  @override
  Widget build(BuildContext context) {
    final stepIndex = _activeStep;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final target = stepIndex == null
            ? null
            : _targetRect(_steps[stepIndex].targetIndex, size);

        return Stack(
          key: _stackKey,
          fit: StackFit.expand,
          children: [
            widget.child,
            if (stepIndex != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SpotlightPainter(
                      target == null ? const [] : [target],
                    ),
                  ),
                ),
              ),
            if (stepIndex != null)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final popupWidth = math.min(
                      360.0,
                      math.max(0.0, constraints.maxWidth - 32),
                    );
                    return CustomSingleChildLayout(
                      delegate: _PopupPositionDelegate(target),
                      child: SizedBox(
                        width: popupWidth,
                        child: _TourPopup(
                          index: stepIndex,
                          onBack: () => _showStep(stepIndex - 1),
                          onNext: () => _showStep(stepIndex + 1),
                          onFinish: _finish,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TourStep {
  const _TourStep({required this.targetIndex, required this.message});

  final int targetIndex;
  final String message;
}

const _steps = [
  _TourStep(
    targetIndex: 0,
    message: 'Looking for a flatmate in a particular area? Your location helps you discover people around your preferred place.',
  ),
  _TourStep(
    targetIndex: 1,
    message: "Not everyone's lifestyle is the same. Use filters to find people who match your preferences, habits, and living style.",
  ),
  _TourStep(
    targetIndex: 2,
    message: 'Take a look at their rent, move-in plans, lifestyle tags, and match percentage to get a better idea of who they are.',
  ),
  _TourStep(
    targetIndex: 3,
    message: "See why you match, then Pass if it's not the right fit or Like if you'd like to connect.",
  ),
];

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter(this.targets);

  final List<Rect> targets;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.saveLayer(bounds, Paint());
    canvas.drawRect(bounds, Paint()..color = const Color(0x99000000));

    for (final target in targets) {
      final highlight = RRect.fromRectAndRadius(
        target.inflate(6),
        const Radius.circular(8),
      );
      canvas.drawRRect(highlight, Paint()..blendMode = BlendMode.clear);
      canvas.drawRRect(
        highlight,
        Paint()
          ..color = AppColors.yellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      !listEquals(targets, oldDelegate.targets);
}

class _PopupPositionDelegate extends SingleChildLayoutDelegate {
  const _PopupPositionDelegate(this.target);

  final Rect? target;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final maxWidth = math.min(360.0, math.max(0.0, constraints.maxWidth - 32));
    return BoxConstraints(maxWidth: maxWidth, maxHeight: constraints.maxHeight);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final left = ((size.width - childSize.width) / 2)
        .clamp(16.0, math.max(16, size.width - childSize.width - 16))
        .toDouble();
    if (target == null) {
      return Offset(left, (size.height - childSize.height) / 2);
    }

    final below = target!.bottom + 14;
    final top = below + childSize.height <= size.height - 12
        ? below
        : target!.top - childSize.height - 14;
    return Offset(
      left,
      top
          .clamp(12.0, math.max(12, size.height - childSize.height - 12))
          .toDouble(),
    );
  }

  @override
  bool shouldRelayout(covariant _PopupPositionDelegate oldDelegate) =>
      target != oldDelegate.target;
}

class _TourPopup extends StatelessWidget {
  const _TourPopup({
    required this.index,
    required this.onBack,
    required this.onNext,
    required this.onFinish,
  });

  final int index;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final isLastStep = index == _steps.length - 1;
    return NBCard(
      key: const ValueKey('discover-tour-popup'),
      color: AppColors.paper,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${index + 1} of ${_steps.length}',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(_steps[index].message),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                key: const ValueKey('discover-tour-skip'),
                onPressed: onFinish,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('SKIP TOUR'),
              ),
              if (index > 0)
                TextButton(
                  key: const ValueKey('discover-tour-back'),
                  onPressed: onBack,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: const Text('BACK'),
                ),
              NBButton(
                label: isLastStep ? "LET'S GO" : 'NEXT',
                onPressed: isLastStep ? onFinish : onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
