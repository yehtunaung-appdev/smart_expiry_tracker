import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotesScreen extends StatefulWidget {
  final String userPhone; // 👈 HomeScreen ကနေ သယ်လာမယ့် ဖုန်းနံပါတ်
  const NotesScreen({super.key, required this.userPhone});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _noteController = TextEditingController();

  // 📝 မှတ်စုအသစ်ထည့်ရန်အတွက် Dialog Box ပွင့်လာမည့် Function
  void _showAddNoteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('မှတ်စုအသစ်ထည့်ရန်'),
        content: TextField(
          controller: _noteController,
          decoration: const InputDecoration(hintText: "ဒီမှာ စာရိုက်ပါ..."),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () {
              _noteController.clear();
              Navigator.pop(context);
            },
            child: const Text('ပယ်ဖျက်'),
          ),
          ElevatedButton(
            onPressed: () async {
              String noteText = _noteController.text.trim();
              if (noteText.isNotEmpty) {
                // ဒေတာလမ်းကြောင်းကို users -> မိမိဖုန်းနံပါတ် -> my_notes အောက်မှာ သွားသိမ်းခြင်း
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.userPhone)
                    .collection(
                      'my_notes',
                    ) // 👈 Notes အတွက် သီးသန့် collection ခွဲလိုက်တာပါ
                    .add({'content': noteText, 'createdAt': Timestamp.now()});
                _noteController.clear();
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('သိမ်းမည်'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ၁။ AppBar ကို မင်းရဲ့ မူရင်းပုံစံအတိုင်း လှလှပပ ထည့်ပေးထားပါတယ်
      appBar: AppBar(
        title: const Text('My Personal Notes'),
        backgroundColor:
            Colors.orangeAccent, // 👈 Notes နဲ့ လိုက်ဖက်မယ့် လိမ္မော်ရောင်လေး
        foregroundColor: Colors.white,
        automaticallyImplyLeading: true,
      ),

      // ၂။ မိမိဖုန်းနံပါတ်အောက်က 'my_notes' ဒေတာတွေကို StreamBuilder နဲ့ ဆွဲပြခြင်း
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userPhone)
            .collection('my_notes')
            .orderBy(
              'createdAt',
              descending: true,
            ) // 👈 အသစ်ရေးတဲ့ Note ကို အပေါ်ဆုံးကပြရန်
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error တက်နေပါသည်'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'မှတ်စုများ မရှိသေးပါ၊ အောက်က + ကိုနှိပ်ပြီး ထည့်ပါဗျာ။',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              String content = data.containsKey('content')
                  ? data['content']
                  : '';

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.note, color: Colors.orange),
                  title: Text(content),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      // Note ကို ပြန်ဖျက်ပေးမည့် ကုဒ်
                      await doc.reference.delete();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),

      // ➕ မှတ်စုအသစ်ရေးဖို့ နှိပ်ရမယ့် ခလုတ်လေး
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orangeAccent,
        foregroundColor: Colors.white,
        onPressed: _showAddNoteDialog,
        child: const Icon(Icons.note_add),
      ),
    );
  }
}
