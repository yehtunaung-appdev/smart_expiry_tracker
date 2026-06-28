import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ၁။ userPhone လက်ခံနိုင်ရန် StatefulWidget အဖြစ် ပြောင်းလဲလိုက်ပါတယ်
class ExpiredItemsScreen extends StatefulWidget {
  final String userPhone; // 👈 HomeScreen ကနေ သယ်လာမယ့် ဖုန်းနံပါတ်
  const ExpiredItemsScreen({super.key, required this.userPhone});

  @override
  State<ExpiredItemsScreen> createState() => _ExpiredItemsScreenState();
}

class _ExpiredItemsScreenState extends State<ExpiredItemsScreen> {
  @override
  Widget build(BuildContext context) {
    // ယနေ့ရက်စွဲကို YYYY-MM-DD ပုံစံ ယူခြင်း
    final now = DateTime.now();
    final todayStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    return Scaffold(
      // ၂။ AppBar ကို မင်းရဲ့ မူရင်း RedAccent အရောင်အတိုင်း ထားပေးထားပါတယ်
      appBar: AppBar(
        title: const Text('Expired Items'),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: true, // Back ခလုတ် ပိတ်ထားခြင်း
      ),
      body: StreamBuilder<QuerySnapshot>(
        // ၃။ ဒေတာလမ်းကြောင်းကို မိမိဖုန်းနံပါတ်အောက်က 'my_items' သို့ ပြောင်းလဲခြင်း
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userPhone) // 👈 မိမိဖုန်းနံပါတ်အခန်း
            .collection('my_items')
            .where(
              'expiryDate',
              isLessThanOrEqualTo: todayStr,
            ) // 👈 သက်တမ်းကုန်တာတွေကိုပဲ စစ်ထုတ်မည်
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error တက်နေပါသည်'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.red),
            );
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'သက်တမ်းကုန်ဆုံးသော ပစ္စည်းမရှိပါ',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final docId = doc.id;

              // Key နာမည်များကို 'name' နှင့် 'expiryDate' အဖြစ် ညှိထားပါတယ်
              String itemName = data.containsKey('name')
                  ? data['name']
                  : 'Unknown';
              String expiryDate = data.containsKey('expiryDate')
                  ? data['expiryDate']
                  : 'N/A';

              return Card(
                color: Colors
                    .red
                    .shade50, // သက်တမ်းကုန်မှန်းသိသာအောင် နောက်ခံရောင်ဖျော့လေး
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red,
                  ),
                  title: Text(
                    itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Expired on: $expiryDate'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      // သက်တမ်းကုန်စာရင်းထဲကနေ ဖျက်ရင် Firebase ပေါ်ကပါ ဖျက်ပေးခြင်း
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
