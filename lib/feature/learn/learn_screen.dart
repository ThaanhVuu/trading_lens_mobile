import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/learn/learn_progress.dart';
import 'package:byte_trading_mobile/feature/learn/lesson.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key, required this.progress});

  final LearnProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.learnTitle),
      ),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: progress,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenH),
            children: [
              _Header(progress: progress),
              const SizedBox(height: AppSpacing.lg),
              NeuSectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final lesson in Lesson.values)
                      _LessonRow(lesson: lesson, progress: progress),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              NeuPressable(
                height: AppSizes.buttonHeight,
                radius: AppRadius.pill,
                onPressed: () => context.push(AppRouter.handbook),
                child: Text(
                  l10n.learnHandbook,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.accent,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.progress});

  final LearnProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final total = Lesson.values.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          progress.next == null ? l10n.learnAllDone : l10n.learnIntro,
          style: AppTextStyles.body.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.learnProgress(progress.doneCount, total),
          style: AppTextStyles.label.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < progress.doneCount
                          ? palette.accent
                          : palette.outline,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.progress});

  final Lesson lesson;
  final LearnProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final done = progress.isDone(lesson);
    final status = done
        ? l10n.learnDone
        : progress.quizDone(lesson)
        ? l10n.learnTaskLeft
        : l10n.learnMinutes;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(AppRouter.lesson(lesson.name)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: lesson.index == 0
                ? null
                : context.rowDivider(inset: AppSpacing.lg),
          ),
          child: Row(
            children: [
              Icon(
                done
                    ? CupertinoIcons.checkmark_circle_fill
                    : CupertinoIcons.circle,
                size: 24,
                color: done || lesson == progress.next
                    ? palette.accent
                    : palette.textSecondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${lesson.index + 1}. ${lesson.title(l10n)}',
                      style: AppTextStyles.headline.copyWith(
                        color: palette.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      status,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
