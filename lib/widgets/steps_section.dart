import 'package:flutter/material.dart';
import '../models/recipe.dart';

class StepsSection extends StatefulWidget {
  final List<CookingStep> steps;

  const StepsSection({super.key, required this.steps});

  @override
  State<StepsSection> createState() => _StepsSectionState();
}

class _StepsSectionState extends State<StepsSection> {
  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text('手順情報がありません', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ステップナビゲーション
          Row(
            children: [
              Text(
                'ステップ ${_currentStep + 1} / ${widget.steps.length}',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '← →でナビゲート',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ステップ一覧（スクロール）
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.steps.length,
              itemBuilder: (context, index) {
                final isActive = index == _currentStep;
                final isDone = index < _currentStep;
                return GestureDetector(
                  onTap: () => setState(() => _currentStep = index),
                  child: Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(right: 8, top: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone
                          ? colorScheme.primary
                          : isActive
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceVariant,
                      border: isActive
                          ? Border.all(color: colorScheme.primary, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isActive
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // 現在のステップ詳細
          _StepCard(
            step: widget.steps[_currentStep],
            isLast: _currentStep == widget.steps.length - 1,
          ),

          const SizedBox(height: 16),

          // 前へ / 次へ ボタン
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _currentStep > 0
                      ? () => setState(() => _currentStep--)
                      : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('前へ'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _currentStep < widget.steps.length - 1
                      ? () => setState(() => _currentStep++)
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                  label: _currentStep < widget.steps.length - 1
                      ? const Text('次へ')
                      : const Text('完了！'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 全ステップ一覧（折り畳み）
          _AllStepsList(
            steps: widget.steps,
            currentStep: _currentStep,
            onStepTap: (idx) => setState(() => _currentStep = idx),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final CookingStep step;
  final bool isLast;

  const _StepCard({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${step.order}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (step.durationMinutes != null) ...[
                const SizedBox(width: 8),
                Icon(Icons.timer_outlined, size: 14, color: colorScheme.primary),
                const SizedBox(width: 2),
                Text(
                  '${step.durationMinutes}分',
                  style: TextStyle(color: colorScheme.primary, fontSize: 12),
                ),
              ],
              if (isLast) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '最後のステップ',
                    style: TextStyle(color: Colors.green, fontSize: 11),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            step.description,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          if (step.tip != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline,
                      size: 16, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step.tip!,
                      style: TextStyle(
                        color: Colors.amber.shade900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AllStepsList extends StatefulWidget {
  final List<CookingStep> steps;
  final int currentStep;
  final ValueChanged<int> onStepTap;

  const _AllStepsList({
    required this.steps,
    required this.currentStep,
    required this.onStepTap,
  });

  @override
  State<_AllStepsList> createState() => _AllStepsListState();
}

class _AllStepsListState extends State<_AllStepsList> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _expanded ? '手順一覧を閉じる' : '全手順を表示',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 13,
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          for (final step in widget.steps)
            InkWell(
              onTap: () => widget.onStepTap(step.order - 1),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(right: 12, top: 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step.order - 1 <= widget.currentStep
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surfaceVariant,
                      ),
                      child: Center(
                        child: step.order - 1 < widget.currentStep
                            ? const Icon(Icons.check, size: 12, color: Colors.white)
                            : Text(
                                '${step.order}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: step.order - 1 == widget.currentStep
                                      ? Colors.white
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        step.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: step.order - 1 < widget.currentStep
                              ? Colors.grey
                              : Colors.black87,
                          decoration: step.order - 1 < widget.currentStep
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
