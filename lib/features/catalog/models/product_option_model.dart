class ProductOption {
  final String id;
  final String label;
  final List<ProductOptionValue> values;

  ProductOption({
    required this.id,
    required this.label,
    required this.values,
  });

  factory ProductOption.fromJson(Map<String, dynamic> json) {
    return ProductOption(
      id: json['id']?.toString() ?? '',
      label: json['label'] ?? json['title'] ?? '',
      values: (json['values'] as List?)
              ?.map((v) => ProductOptionValue.fromJson(v))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'values': values.map((v) => v.toJson()).toList(),
    };
  }
}

class ProductOptionValue {
  final String id;
  final String label;
  final String? colorHex;
  final bool inStock;

  ProductOptionValue({
    required this.id,
    required this.label,
    this.colorHex,
    this.inStock = true,
  });

  factory ProductOptionValue.fromJson(Map<String, dynamic> json) {
    // Extract color from swatch_data if available (GraphQL format)
    String? colorHex;
    if (json['swatch_data'] != null && json['swatch_data']['value'] != null) {
      colorHex = json['swatch_data']['value'] as String?;
    } else if (json['color_hex'] != null) {
      colorHex = json['color_hex'] as String?;
    }

    return ProductOptionValue(
      id: json['uid']?.toString() ??
          json['id']?.toString() ??
          json['value_index']?.toString() ??
          '',
      label: json['label'] ?? json['title'] ?? '',
      colorHex: colorHex,
      inStock: json['in_stock'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'color_hex': colorHex,
      'in_stock': inStock,
    };
  }
}

class SelectedOptions {
  final Map<String, String> options;

  SelectedOptions({Map<String, String>? options}) : options = options ?? {};

  String? getOption(String optionId) => options[optionId];

  void setOption(String optionId, String valueId) {
    options[optionId] = valueId;
  }

  bool isComplete(List<ProductOption> availableOptions) {
    for (final option in availableOptions) {
      if (!options.containsKey(option.id)) {
        return false;
      }
    }
    return true;
  }

  SelectedOptions copy() {
    return SelectedOptions(options: Map.from(options));
  }
}
