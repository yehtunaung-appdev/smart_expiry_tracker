import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddItemScreen extends StatefulWidget {
  final String
  userPhone; // 👈 Login ကနေ သယ်လာတဲ့ ဖုန်းနံပါတ်ကို လက်ခံဖို့ ထည့်လိုက်တာပါ
  const AddItemScreen({super.key, required this.userPhone});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController nameController = TextEditingController();
  DateTime? selectedDate;

  // ရက်စွဲရွေးမည့် Function (ပုံထဲကအတိုင်း)
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // Firebase Firestore ထဲသို့ Data ထည့်သွင်းမည့် Function
  void saveItem() async {
    final name = nameController.text.trim();
    if (name.isEmpty || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ပစ္စည်းအမည်နှင့် သက်တမ်းကုန်ရက်ကို ဖြည့်စွက်ပါ'),
        ),
      );
      return;
    }

    try {
      // ရက်စွဲကို YYYY-MM-DD ပုံစံပြောင်းခြင်း
      String formattedDate =
          "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

      // =======================================================
      // ⚠️ ၄၇ ကြောင်းမြောက်မှ ၅၁ ကြောင်းမြောက် နေရာတွင် ပြင်လိုက်သော ကုဒ်အသစ်
      // =======================================================
      await _firestore
          .collection('users')
          .doc(widget.userPhone) // 👈 မိမိဖုန်းနံပါတ် အခန်းထဲ သီးသန့်ဝင်သွားမယ်
          .collection('my_items')
          .add({
            'name':
                name, // မင်းရဲ့ Home Screen ထဲက field နာမည် 'name' နဲ့ ကွက်တိတူအောင် ပြောင်းထားပါတယ်
            'expiryDate':
                formattedDate, // Home Screen က 'expiryDate' နဲ့ တူအောင် ပြောင်းထားပါတယ်
            'createdAt': Timestamp.now(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ပစ္စည်းထည့်သွင်းပြီးပါပြီ')),
        );
        Navigator.pop(context); // ထည့်ပြီးရင် Home သို့ ပြန်သွားရန်
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Item'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    selectedDate == null
                        ? 'No Date Chosen!'
                        : 'Expiry Date: ${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day}',
                  ),
                ),
                ElevatedButton(
                  onPressed: pickDate,
                  child: const Text('Choose Date'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: saveItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text(
                'Add',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
