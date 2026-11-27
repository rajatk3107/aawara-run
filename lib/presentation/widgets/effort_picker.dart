import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Perceived effort 1–10 as ten tap targets (easier to hit than a slider).
class EffortPicker extends StatelessWidget {
  const EffortPicker(
      {super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  static String _caption(int v) => v <= 3
      ? 'Easy'
      : v <= 6
          ? 'Moderate'
          : v <= 8
              ? 'Hard'
              : 'Max effort';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text('HOW HARD WAS IT?', style: AppText.label),
          const Spacer(),
          if (value != null)
            TextButton(
              onPressed: () => onChanged(null),
              child: const Text('Clear',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
        ]),
        const SizedBox(height: AppSpace.sm),
        Row(
          children: [
            for (var n = 1; n <= 10; n++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    key: Key('effort-$n'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onChanged(n),
                    child: Container(
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: value != null && n <= value!
                            ? AppColors.lime
                                .withValues(alpha: 0.25 + 0.075 * n)
                            : AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: n == value
                              ? AppColors.lime
                              : AppColors.hairline,
                        ),
                      ),
                      child: Text('$n',
                          style: AppText.bodyStrong.copyWith(
                            color: value != null && n <= value!
                                ? AppColors.onLime
                                : AppColors.textSecondary,
                          )),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          value == null
              ? 'Optional. 1 is very easy, 10 is all-out.'
              : '$value · ${_caption(value!)}',
          style: AppText.caption,
        ),
      ],
    );
  }
}
