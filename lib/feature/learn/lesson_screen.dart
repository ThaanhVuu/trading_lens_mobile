import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/feature/learn/learn_progress.dart';
import 'package:byte_trading_mobile/feature/learn/lesson.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

/// Một bài: đọc, trả lời câu hỏi, rồi làm thử ngay trong app.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson, required this.progress});

  final Lesson lesson;
  final LearnProgress progress;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  /// Lựa chọn hiện tại của từng câu. Học lại bài đã xong thì hiện sẵn đáp án đúng.
  late final List<int?> _picked = [
    for (final question in widget.lesson.questions)
      widget.progress.quizDone(widget.lesson) ? question.answer : null,
  ];

  void _pick(int question, int option) {
    setState(() => _picked[question] = option);
    final questions = widget.lesson.questions;
    final passed = [
      for (final (i, q) in questions.indexed) _picked[i] == q.answer,
    ].every((right) => right);
    if (passed) widget.progress.finishQuiz(widget.lesson);
  }

  void _doTask() {
    final lesson = widget.lesson;
    // Bài mua thử chỉ xong khi danh mục thật sự có giao dịch.
    if (lesson.taskDoneOnOpen) widget.progress.finishTask(lesson);
    context.push(lesson.taskRoute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final lesson = widget.lesson;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(
        backgroundColor: palette.background,
        middle: Text(l10n.learnLesson(lesson.index + 1)),
      ),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: widget.progress,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenH),
            children: [
              Text(
                lesson.title(l10n),
                style: AppTextStyles.title.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: AppSpacing.lg),
              _card(
                children: [
                  SectionTitle(l10n.learnRead),
                  for (final term in lesson.terms) TermText(term),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _card(
                children: [
                  SectionTitle(l10n.learnQuiz),
                  for (final (i, question) in lesson.questions.indexed) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.lg),
                    _QuestionView(
                      question: question,
                      picked: _picked[i],
                      onPick: (option) => _pick(i, option),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _card(
                children: [
                  SectionTitle(
                    l10n.learnTask,
                    trailing: widget.progress.taskDone(lesson)
                        ? Icon(
                            CupertinoIcons.checkmark_circle_fill,
                            color: palette.accent,
                            semanticLabel: l10n.learnDone,
                          )
                        : null,
                  ),
                  Text(
                    lesson.task(l10n),
                    style: AppTextStyles.body.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _button(l10n.learnTaskGo, _doTask),
                ],
              ),
              if (widget.progress.isDone(lesson)) ...[
                const SizedBox(height: AppSpacing.lg),
                _nextButton(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _nextButton(BuildContext context) {
    final following = widget.lesson.index + 1;
    return following < Lesson.values.length
        ? _button(
            context.l10n.learnNext,
            () => context.pushReplacement(
              AppRouter.lesson(Lesson.values[following].name),
            ),
          )
        : _button(context.l10n.learnFinish, () => context.pop());
  }

  Widget _card({required List<Widget> children}) => NeuSectionCard(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      0,
      AppSpacing.lg,
      AppSpacing.lg,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _button(String label, VoidCallback onPressed) => NeuPressable(
    fill: context.palette.accent,
    height: AppSizes.buttonHeight,
    radius: AppRadius.pill,
    onPressed: onPressed,
    child: Text(
      label,
      style: AppTextStyles.headline.copyWith(
        color: context.palette.onAccent,
        fontSize: 15,
      ),
    ),
  );
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.picked,
    required this.onPick,
  });

  final QuizQuestion question;
  final int? picked;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final chosen = picked;
    final right = chosen == question.answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          question.text(l10n),
          style: AppTextStyles.body.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        for (final (i, option) in question.options(l10n).indexed) ...[
          const SizedBox(height: AppSpacing.md),
          _Option(
            label: option,
            right: i == chosen ? right : null,
            onTap: right ? null : () => onPick(i),
          ),
        ],
        if (chosen != null) ...[
          const SizedBox(height: AppSpacing.md),
          Semantics(
            liveRegion: true,
            child: Text(
              right ? question.why(l10n) : l10n.learnTryAgain,
              style: AppTextStyles.body.copyWith(
                color: right ? palette.textSecondary : palette.danger,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// [right] null là chưa chọn; chọn rồi thì lõm xuống và hiện đúng hay sai.
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.right, this.onTap});

  final String label;
  final bool? right;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const padding = EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    );
    final row = Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
        ),
        if (right case final correct?)
          Icon(
            correct
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.xmark_circle_fill,
            size: 20,
            color: correct ? context.market.up : palette.danger,
          ),
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
      child: right != null
          ? NeuInset(depth: 3, padding: padding, child: row)
          : NeuPressable(
              depth: 3,
              padding: padding,
              onPressed: onTap ?? () {},
              child: row,
            ),
    );
  }
}
