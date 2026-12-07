class HampersItem {
  final String image;
  final String name;
  final String store;
  final String description;
  final String price;
  final List<String> storeNames;

  const HampersItem({
    required this.image,
    required this.name,
    required this.store,
    required this.description,
    required this.price,
    this.storeNames = const [],
  });
}
