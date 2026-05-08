class AggregationOption {
  final String label;
  final String value;
  final int count;

  const AggregationOption({
    required this.label,
    required this.value,
    required this.count,
  });

  factory AggregationOption.fromJson(Map<String, dynamic> json) {
    return AggregationOption(
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class AggregationModel {
  final String attributeCode;
  final String label;
  final int count;
  final List<AggregationOption> options;

  const AggregationModel({
    required this.attributeCode,
    required this.label,
    required this.count,
    required this.options,
  });

  factory AggregationModel.fromJson(Map<String, dynamic> json) {
    final opts = (json['options'] as List? ?? [])
        .map((o) => AggregationOption.fromJson(o as Map<String, dynamic>))
        .toList();
    return AggregationModel(
      attributeCode: json['attribute_code'] as String? ?? '',
      label: json['label'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      options: opts,
    );
  }
}
