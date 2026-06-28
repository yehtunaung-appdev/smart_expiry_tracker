// lib/item_model.dart
class ExpiryItem {
  String id;
  String name;
  DateTime expiryDate;

  ExpiryItem({required this.id, required this.name, required this.expiryDate});

  // Firebase (Firestore) ထဲက Data ကို Flutter ကုဒ်အဖြစ် ပြောင်းရန်
  factory ExpiryItem.fromMap(String id, Map<String, dynamic> map) {
    return ExpiryItem(
      id: id,
      name: map['name'] ?? '',
      expiryDate: DateTime.parse(map['expiryDate']),
    );
  }

  // Flutter ကုဒ်က Data ကို Firebase ထဲ သိမ်းဖို့ Map ပြောင်းရန်
  Map<String, dynamic> toMap() {
    return {'name': name, 'expiryDate': expiryDate.toIso8601String()};
  }
}
