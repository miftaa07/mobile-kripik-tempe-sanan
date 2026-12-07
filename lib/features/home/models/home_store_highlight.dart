class HomeStoreHighlight {
  final int id;
  final String name;
  final String image;
  final String address;
  final String openingHours;
  final String whatsapp;
  final String description;
  final String detailDescription;

  const HomeStoreHighlight({
    this.id = 0,
    required this.name,
    required this.image,
    required this.address,
    required this.openingHours,
    this.whatsapp = '',
    required this.description,
    required this.detailDescription,
  });
}
