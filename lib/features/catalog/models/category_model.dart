class CategoryModel {
  final int id;
  final String uid;
  final String name;
  final bool isActive;
  final int level;
  final int? parentId;
  final String? urlPath;
  final String? urlKey;
  final int? position;
  final int? productCount;
  final int? childrenCount;
  final String? description;
  final String? image;
  final List<CategoryModel> children;

  CategoryModel({
    required this.id,
    required this.uid,
    required this.name,
    required this.isActive,
    required this.level,
    this.parentId,
    this.urlPath,
    this.urlKey,
    this.position,
    this.productCount,
    this.childrenCount,
    this.description,
    this.image,
    this.children = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    List<CategoryModel> childrenList = [];
    if (json['children_data'] != null) {
      childrenList = (json['children_data'] as List)
          .map((child) => CategoryModel.fromJson(child))
          .toList();
    }

    return CategoryModel(
      id: json['id'] as int,
      uid: json['uid']?.toString() ?? json['id'].toString(),
      name: json['name'] as String,
      isActive: json['is_active'] ?? true,
      level: json['level'] as int,
      parentId: json['parent_id'] as int?,
      urlPath: json['url_path'] as String?,
      urlKey: json['url_key'] as String?,
      position: json['position'] as int?,
      productCount: json['product_count'] as int?,
      childrenCount: json['children_count'] as int?,
      description: json['description'] as String?,
      image: json['image'] as String?,
      children: childrenList,
    );
  }

  factory CategoryModel.fromGraphQL(Map<String, dynamic> json) {
    List<CategoryModel> childrenList = [];
    if (json['children'] != null) {
      childrenList = (json['children'] as List)
          .map((child) => CategoryModel.fromGraphQL(child))
          .toList();
    }

    // Handle ID conversion - can be String or int
    int categoryId = 0;
    if (json['id'] != null) {
      if (json['id'] is String) {
        categoryId = int.tryParse(json['id']) ?? 0;
      } else if (json['id'] is int) {
        categoryId = json['id'] as int;
      }
    }

    // Handle level conversion - can be String or int
    int categoryLevel = 0;
    if (json['level'] != null) {
      if (json['level'] is String) {
        categoryLevel = int.tryParse(json['level']) ?? 0;
      } else if (json['level'] is int) {
        categoryLevel = json['level'] as int;
      }
    }

    // Handle position conversion - can be String or int
    int? categoryPosition;
    if (json['position'] != null) {
      if (json['position'] is String) {
        categoryPosition = int.tryParse(json['position']);
      } else if (json['position'] is int) {
        categoryPosition = json['position'] as int;
      }
    }

    // Handle product_count conversion - can be String or int
    int? categoryProductCount;
    if (json['product_count'] != null) {
      if (json['product_count'] is String) {
        categoryProductCount = int.tryParse(json['product_count']);
      } else if (json['product_count'] is int) {
        categoryProductCount = json['product_count'] as int;
      }
    }

    // Handle children_count conversion - can be String or int
    int? categoryChildrenCount;
    if (json['children_count'] != null) {
      if (json['children_count'] is String) {
        categoryChildrenCount = int.tryParse(json['children_count']);
      } else if (json['children_count'] is int) {
        categoryChildrenCount = json['children_count'] as int;
      }
    }

    return CategoryModel(
      id: categoryId,
      uid: json['uid']?.toString() ?? categoryId.toString(),
      name: json['name'] as String? ?? '',
      isActive: true,
      level: categoryLevel,
      parentId: null,
      urlPath: json['url_path'] as String?,
      urlKey: json['url_key'] as String?,
      position: categoryPosition,
      productCount: categoryProductCount,
      childrenCount: categoryChildrenCount,
      description: json['description'] as String?,
      image: json['image'] as String?,
      children: childrenList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'name': name,
      'is_active': isActive,
      'level': level,
      'parent_id': parentId,
      'url_path': urlPath,
      'url_key': urlKey,
      'position': position,
      'product_count': productCount,
      'children_count': childrenCount,
      'description': description,
      'image': image,
      'children_data': children.map((c) => c.toJson()).toList(),
    };
  }
}
