import 'package:cloud_firestore/cloud_firestore.dart';

/// A pet-care service offered by the signed-in user.
class ServiceItem {
  final String id;
  final String title;
  final String description;
  final String iconKey;
  final String category;
  final double price;
  final int durationMins;
  final bool available;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceItem({
    this.id = '',
    required this.title,
    required this.description,
    required this.iconKey,
    required this.category,
    required this.price,
    required this.durationMins,
    this.available = true,
    this.createdAt,
    this.updatedAt,
  });

  factory ServiceItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ServiceItem(
      id: doc.id,
      title: (d['title'] ?? '') as String,
      description: (d['description'] ?? '') as String,
      iconKey: (d['icon'] ?? 'pets') as String,
      category: (d['category'] ?? 'Other') as String,
      price: (d['price'] as num?)?.toDouble() ?? 0,
      durationMins: (d['durationMins'] as num?)?.toInt() ?? 0,
      available: (d['available'] ?? true) as bool,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Fields written to Firestore (timestamps are added by the service layer).
  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'icon': iconKey,
        'category': category,
        'price': price,
        'durationMins': durationMins,
        'available': available,
      };

  ServiceItem copyWith({bool? available}) => ServiceItem(
        id: id,
        title: title,
        description: description,
        iconKey: iconKey,
        category: category,
        price: price,
        durationMins: durationMins,
        available: available ?? this.available,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
