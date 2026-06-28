import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ItemListsScreen extends StatefulWidget {
  final String userPhone; // 👈 HomeScreen ကနေ သယ်လာမယ့် ဖုန်းနံပါတ်
  const ItemListsScreen({super.key, required this.userPhone});

  @override
  State<ItemListsScreen> createState() => _ItemListsScreenState();
}

class _ItemListsScreenState extends State<ItemListsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ========================================================
      // 🟢 မင်းတောင်းဆိုထားတဲ့ AppBar ကို အစိမ်းရောင်နဲ့ ပြန်ထည့်ပေးလိုက်ပါပြီ
      // ========================================================
      appBar: AppBar(
        title: const Text('All Item Lists'),
        backgroundColor: Colors.green, // 👈 မူရင်း အစိမ်းရောင်
        foregroundColor: Colors.white,
        automaticallyImplyLeading:
            true, // Back ခလုတ်အလိုအလျောက် ပေါ်မလာအောင် ပိတ်ထားခြင်း
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Firebase ဒေတာလမ်းကြောင်းကို မိမိဖုန်းနံပါတ် သီးသန့် Path အဖြစ် သုံးခြင်း
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userPhone)
            .collection('my_items')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error တက်နေပါသည်'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('ပစ္စည်းများ မရှိသေးပါ'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final docId = doc.id;

              String itemName = data.containsKey('name')
                  ? data['name']
                  : 'Unknown';
              String expiryDate = data.containsKey('expiryDate')
                  ? data['expiryDate']
                  : 'N/A';

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.fastfood, color: Colors.green),
                  title: Text(
                    itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Expires: $expiryDate'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      // ပစ္စည်းဖျက်တဲ့နေရာမှာလည်း လမ်းကြောင်းအမှန်အတိုင်း ဖျက်ပေးခြင်း
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(widget.userPhone)
                          .collection('my_items')
                          .doc(docId)
                          .delete();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
