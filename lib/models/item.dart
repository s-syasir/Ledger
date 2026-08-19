class Item {
  final String id;
  final String name;
  final int quantity;

  /// Human-readable breadcrumb, e.g. "Left Drawer > Inside Drawer > Box with Stuff".
  final String location;

  /// Joplin resource id for this item's photo, if it has one - the photo
  /// itself lives in Joplin, not locally; this is just enough to build
  /// the `GET /items/:id/photo` URL.
  final String? photoResourceId;

  const Item({
    required this.id,
    required this.name,
    required this.quantity,
    required this.location,
    this.photoResourceId,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json['id'] as String,
    name: json['name'] as String,
    quantity: json['quantity'] as int,
    location: json['location'] as String,
    photoResourceId: json['photoResourceId'] as String?,
  );

  bool get hasPhoto => photoResourceId != null;

  List<String> get locationParts => location.split(' > ').where((p) => p.isNotEmpty).toList();

  String get room => locationParts.isNotEmpty ? locationParts.first : '';
}
