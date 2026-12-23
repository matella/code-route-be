import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/models/exam_models.dart';
import '../../../data/models/question.dart';
import '../../../domain/exam_generator.dart';
import '../../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../theme/platform_adaptive.dart';
import '../../widgets/region_badge.dart';
import 'exam_play_screen.dart';

/// Official Belgian Category B 50-question mock exam introduction screen
/// presenting real exam conditions, regional coverage, last score, and 1-tap start.
class ExamIntroScreen extends StatelessWidget {
  const ExamIntroScreen({super.key, required this.appState, this.random});

  final AppState appState;
  final Random? random;

  /// Generates a balanced 50-question Category B exam and opens [ExamPlayScreen].
  static void launchExam(
    BuildContext context, {
    required AppState appState,
    Random? random,
    bool replace = false,
  }) {
    if (appState.questions.length < ExamGenerator.examLength) {
      return;
    }
    final examQuestions = ExamGenerator(
      random: random,
    ).generate(appState.questions);
    final route = PlatformAdaptive.adaptivePageRoute<void>(
      context: context,
      builder: (_) =>
          ExamPlayScreen(questions: examQuestions, appState: appState),
    );
    final navigator = Navigator.of(context);
    if (replace) {
      navigator.pushReplacement(route);
    } else {
      navigator.push(route);
    }
  }

  static ExamSummary? _latestExam(List<ExamSummary> history) {
    if (history.isEmpty) {
      return null;
    }
    ExamSummary latest = history.first;
    for (final entry in history.skip(1)) {
      if (entry.completedAt.isAfter(latest.completedAt)) {
        latest = entry;
      }
    }
    return latest;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final strings = appState.strings;
        final colors = AppColors.of(context);
        final lastExam = _latestExam(appState.progress.examHistory);
        final canStart = appState.questions.length >= ExamGenerator.examLength;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 720;
            final hPad = isWide ? 28.0 : 16.0;

            final heroCard = Card(
              child: Padding(
                padding: EdgeInsets.all(isWide ? 22 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: colors.redSoft,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: colors.redBorder),
                          ),
                          child: Icon(
                            Icons.fact_check_rounded,
                            color: colors.redText,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                strings.examIntroTitle,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontSize: 17),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.examIntroSubtitle,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        RegionBadge(
                          region: RegionCode.brussels,
                          strings: strings,
                        ),
                        RegionBadge(
                          region: RegionCode.wallonia,
                          strings: strings,
                        ),
                        RegionBadge(
                          region: RegionCode.flanders,
                          strings: strings,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (lastExam != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: lastExam.passed
                              ? colors.greenSoft
                              : colors.redSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: lastExam.passed
                                ? colors.greenBorder
                                : colors.redBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              lastExam.passed
                                  ? Icons.check_circle_rounded
                                  : Icons.warning_amber_rounded,
                              size: 15,
                              color: lastExam.passed
                                  ? colors.green
                                  : colors.red,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                strings.lastExamSummary(
                                  lastExam.score,
                                  lastExam.passed,
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: lastExam.passed
                                      ? colors.greenText
                                      : colors.redText,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        strings.noExamYet,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontStyle: FontStyle.italic),
                      ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.record_voice_over_rounded,
                            size: 20,
                            color: appState.examVoiceEnabled
                                ? colors.primaryText
                                : colors.inkMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  strings.examVoiceTitle,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  strings.examVoiceSubtitle,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Switch.adaptive(
                            value: appState.examVoiceEnabled,
                            onChanged: (_) => appState.toggleExamVoice(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: canStart
                            ? () => launchExam(
                                context,
                                appState: appState,
                                random: random,
                              )
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.examCtaBg,
                          foregroundColor: colors.examCtaFg,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 21),
                        label: Text(strings.startExamButton),
                      ),
                    ),
                  ],
                ),
              ),
            );

            final rulesCard = Card(
              child: Padding(
                padding: EdgeInsets.all(isWide ? 22 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      strings.examRulesCardTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    _ExamRuleRow(
                      icon: Icons.quiz_outlined,
                      iconColor: colors.primaryText,
                      iconBg: colors.primarySoft,
                      text: strings.examRule50Questions,
                    ),
                    const SizedBox(height: 12),
                    _ExamRuleRow(
                      icon: Icons.timer_outlined,
                      iconColor: colors.amberText,
                      iconBg: colors.amberSoft,
                      text: strings.examRule15Seconds,
                    ),
                    const SizedBox(height: 12),
                    _ExamRuleRow(
                      icon: Icons.gavel_rounded,
                      iconColor: colors.redText,
                      iconBg: colors.redSoft,
                      text: strings.examRulePenalties,
                    ),
                    const SizedBox(height: 12),
                    _ExamRuleRow(
                      icon: Icons.verified_outlined,
                      iconColor: colors.greenText,
                      iconBg: colors.greenSoft,
                      text: strings.examRulePassMark,
                    ),
                    const SizedBox(height: 12),
                    _ExamRuleRow(
                      icon: Icons.visibility_off_outlined,
                      iconColor: colors.inkMuted,
                      iconBg: colors.canvas,
                      text: strings.examRuleNoMidExamReveal,
                    ),
                  ],
                ),
              ),
            );

            return ListView(
              physics: PlatformAdaptive.scrollPhysics(context),
              padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 16, hPad, 28),
              children: <Widget>[
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 5, child: heroCard),
                      const SizedBox(width: 18),
                      Expanded(flex: 7, child: rulesCard),
                    ],
                  )
                else ...<Widget>[
                  heroCard,
                  const SizedBox(height: 14),
                  rulesCard,
                ],
              ],
            );
          },
        );
      },
    );
  }
}

class _ExamRuleRow extends StatelessWidget {
  const _ExamRuleRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.44,
                fontWeight: FontWeight.w500,
                color: colors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
