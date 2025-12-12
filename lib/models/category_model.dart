class CategoryModel {
    String id;
    String name;
    bool isIncome;

CategoryModel({
    required this.id,
    required this.name,
    required this.isIncome,
  });

Map<String, dynamic> toMap() {
    return {
    'id': id,
    'name': name,
    'isIncome': isIncome ? 1 : 0,
    };
}


factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      isIncome: (map['isIncome'] as int) == 1,
    );
  } 
}