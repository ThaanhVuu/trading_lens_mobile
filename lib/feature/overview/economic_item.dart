class EconomicColumn {
  const EconomicColumn(this.name, {this.growth = false});

  final String name;

  /// Giá trị là phần trăm tăng giảm.
  final bool growth;
}

class EconomicRow {
  const EconomicRow({
    required this.label,
    required this.values,
    this.indent = 0,
    this.highlight = false,
  });

  final String label;

  /// Rỗng khi dòng chỉ là tiêu đề nhóm.
  final List<double?> values;
  final int indent;

  /// Dòng ứng đúng với số liệu đang hỏi.
  final bool highlight;
}

class EconomicTable {
  const EconomicTable({
    required this.title,
    required this.unit,
    required this.columns,
    required this.rows,
  });

  final String title;
  final String unit;
  final List<EconomicColumn> columns;
  final List<EconomicRow> rows;

  factory EconomicTable.fromJson(Map<String, dynamic> json) => EconomicTable(
    title: json['title']?.toString() ?? '',
    unit: json['unit']?.toString() ?? '',
    columns: [
      for (final c in json['columns'] as List? ?? const [])
        EconomicColumn(c['name'].toString(), growth: c['growth'] == true),
    ],
    rows: [
      for (final r in json['rows'] as List? ?? const [])
        EconomicRow(
          label: r['label'].toString(),
          indent: (r['indent'] as num?)?.toInt() ?? 0,
          highlight: r['highlight'] == true,
          values: [
            for (final v in r['values'] as List? ?? const [])
              (v as num?)?.toDouble(),
          ],
        ),
    ],
  );
}

/// Số liệu của một dòng trong lịch, lấy từ báo cáo gần nhất đã có.
class EconomicItem {
  const EconomicItem({
    required this.period,
    required this.releasedOn,
    required this.source,
    required this.pending,
    required this.sentences,
    required this.tables,
  });

  /// Tháng số liệu; báo cáo quý là tháng cuối quý.
  final DateTime? period;
  final String? releasedOn;
  final String source;

  /// Kỳ đang hỏi chưa công bố, đây là số của kỳ trước.
  final bool pending;
  final List<String> sentences;
  final List<EconomicTable> tables;

  factory EconomicItem.fromJson(Map<String, dynamic> json) => EconomicItem(
    period: DateTime.tryParse(json['period']?.toString() ?? ''),
    releasedOn: json['releasedOn']?.toString(),
    source: json['source']?.toString() ?? '',
    pending: json['pending'] == true,
    sentences: [
      for (final s in json['sentences'] as List? ?? const []) s.toString(),
    ],
    tables: [
      for (final t in json['tables'] as List? ?? const [])
        EconomicTable.fromJson(Map<String, dynamic>.from(t as Map)),
    ],
  );
}
