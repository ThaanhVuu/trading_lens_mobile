import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

class PinnedTableRow {
  const PinnedTableRow({
    required this.label,
    required this.cells,
    this.indent = 0,
    this.strong = false,
  });

  final String label;

  /// Thiếu ô nào thì ô đó để trống.
  final List<String> cells;
  final int indent;
  final bool strong;
}

/// Bảng số có cột tên đứng yên, các cột số cuộn ngang.
class PinnedColumnTable extends StatelessWidget {
  const PinnedColumnTable({
    super.key,
    required this.corner,
    required this.columns,
    required this.rows,
    this.columnWidth = 92,
    this.headerHeight = 48,
  });

  static const _rowHeight = 48.0;
  static const _labelWidth = 150.0;

  final String corner;
  final List<String> columns;
  final List<PinnedTableRow> rows;
  final double columnWidth;
  final double headerHeight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final header = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
      fontWeight: FontWeight.w700,
      height: 1.2,
    );

    Widget cell(
      Widget child, {
      double height = _rowHeight,
      Alignment align = Alignment.centerRight,
      double indent = 0,
      bool strong = false,
    }) => Container(
      height: height,
      alignment: align,
      padding: EdgeInsets.only(
        left: AppSpacing.sm + indent,
        right: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: strong ? palette.accent.withValues(alpha: 0.12) : null,
        border: Border(top: BorderSide(color: palette.outline)),
      ),
      child: child,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _labelWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cell(
                Text(corner, style: header),
                height: headerHeight,
                align: Alignment.centerLeft,
              ),
              for (final row in rows)
                cell(
                  Text(
                    row.label,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textPrimary,
                      height: 1.2,
                      fontWeight: row.strong || row.cells.isEmpty
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                  align: Alignment.centerLeft,
                  indent: row.indent * AppSpacing.sm,
                  strong: row.strong,
                ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (i, name) in columns.indexed)
                    SizedBox(
                      // Ít cột thì giãn ra hết chiều ngang, nhiều cột thì cuộn.
                      width: math.max(
                        columnWidth,
                        box.maxWidth / columns.length,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          cell(
                            Text(
                              name,
                              style: header,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.fade,
                            ),
                            height: headerHeight,
                          ),
                          for (final row in rows)
                            cell(
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  i < row.cells.length ? row.cells[i] : '',
                                  style: AppTextStyles.labelNumber.copyWith(
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              strong: row.strong,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
