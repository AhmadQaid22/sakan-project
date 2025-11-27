class Apartment {
  final String id;
  final String title;
  final String imageUrl;
  final double price;
  final int bedrooms;
  final int bathrooms;
  final String convertedArea;
  final String city;
  final double rate;
  final int sqrt;
  final String taq;
  final List<String> att;
  final String description;
  final bool isLoved = false;

  const Apartment({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.bedrooms,
    required this.bathrooms,
    required this.convertedArea,
    required this.city,
    required this.rate,
    required this.taq,
    required this.sqrt,
    required this.att,
  });

  void changeState() {
    this.isLoved == true;
  }
}
