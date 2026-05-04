

// --- 1. THE INVENTORY ITEM MODEL ---
class UniformItem {
  final int id;
  final String name;
  final String itemType;
  final double price;
  final String? image;
  final int totalQuantity;
  final int availableQuantity;

  UniformItem({
    required this.id,
    required this.name,
    required this.itemType,
    required this.price,
    this.image,
    required this.totalQuantity,
    required this.availableQuantity,
  });

  factory UniformItem.fromJson(Map<String, dynamic> json) => UniformItem(
        id: json['id'],
        name: json['name'],
        itemType: json['item_type'] ?? "General",
        // Using toString() then parse handles both int and double from JSON
        price: double.parse(json['price'].toString()),
        image: json['image'],
        totalQuantity: json['total_quantity'] ?? 0,
        availableQuantity: json['available_quantity'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "item_type": itemType,
        "price": price,
        "image": image,
        "total_quantity": totalQuantity,
        "available_quantity": availableQuantity,
      };
}

// --- 2. THE MAIN ORDER MODEL (Virtual Bill) ---
class UniformOrder {
  final int id;
  final String cadetName;
  final String status;
  final String paymentMethod;
  final double totalAmount;
  final String? officerNote;
  final List<OrderItem> items;

  UniformOrder({
    required this.id,
    required this.cadetName,
    required this.status,
    required this.paymentMethod,
    required this.totalAmount,
    this.officerNote,
    required this.items,
  });

  factory UniformOrder.fromJson(Map<String, dynamic> json) => UniformOrder(
        id: json['id'],
        // Provides a fallback name for UI stability
        cadetName: json['cadet_name'] ?? "Unknown Cadet",
        status: json['status'] ?? "PENDING",
        paymentMethod: json['payment_method'] ?? "CASH",
        totalAmount: double.parse(json['total_amount'].toString()),
        officerNote: json['officer_note'],
        items: json["items"] != null 
            ? List<OrderItem>.from(json["items"].map((x) => OrderItem.fromJson(x)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "cadet_name": cadetName,
        "status": status,
        "payment_method": paymentMethod,
        "total_amount": totalAmount,
        "officer_note": officerNote,
        "items": List<dynamic>.from(items.map((x) => x.toJson())),
      };
}

// --- 3. THE LINE ITEM MODEL (Individual items inside an order) ---
class OrderItem {
  final String itemName;
  final int quantity;
  final double priceAtOrder;

  OrderItem({
    required this.itemName,
    required this.quantity,
    required this.priceAtOrder,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        itemName: json['item_name'] ?? "Unknown Item",
        quantity: json['quantity'] ?? 1,
        priceAtOrder: double.parse(json['price_at_order'].toString()),
      );

  Map<String, dynamic> toJson() => {
        "item_name": itemName,
        "quantity": quantity,
        "price_at_order": priceAtOrder,
      };
}