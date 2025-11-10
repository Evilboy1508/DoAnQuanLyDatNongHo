class Land {
  final String name;
  final double area;
  final String forestType;

  Land({
    required this.name,
    required this.area,
    required this.forestType,
  });

  factory Land.fromJson(Map<String, dynamic> json) {
    return Land(
      name: json['name'],
      area: (json['area'] ?? 0).toDouble(),
      forestType: json['forestType'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'area': area,
      'forestType': forestType,
    };
  }
}
