/// A model class representing a single inventory item.
class Inventory {
  /// The Stock Keeping Unit (SKU), the unique identifier for the item.
  String sku;

  /// The name of the inventory item.
  String name;

  /// The quantity of the item in stock.
  int qty;

  /// The storage location(s) of the item.
  /// Stored as a comma-separated string (e.g., "display,freezer").
  String storageLocation;

  /// The file path to the item's image. Can be null if no image is provided.
  String? image;

  /// Constructs an [Inventory] instance.
  Inventory({
    required this.sku,
    required this.name,
    required this.qty,
    required this.storageLocation,
    this.image,
  });

  /// Converts an [Inventory] object into a [Map] object for database storage.
  Map<String, dynamic> toMap() {
    return {
      'sku': sku,
      'name': name,
      'qty': qty,
      'storageLocation': storageLocation,
      'image': image,
    };
  }

  /// A factory constructor that creates an [Inventory] object from a [Map] object.
  factory Inventory.fromMap(Map<String, dynamic> map) {
    return Inventory(
      sku: map['sku'],
      name: map['name'],
      qty: map['qty'],
      storageLocation: map['storageLocation'],
      image: map['image'],
    );
  }

  /// An override of the `toString` method for easier debugging.
  @override
  String toString() {
    return 'Inventory{sku: $sku, name: $name, qty: $qty, storageLocation: $storageLocation, image: $image}';
  }
}
