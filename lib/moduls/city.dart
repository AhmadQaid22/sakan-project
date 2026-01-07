class City {
  final String name;
  final List<String> cities;

  City({required this.name, required this.cities});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(name: json['name'], cities: List<String>.from(json['cities']));
  }
}
