import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_item_screen.dart';
import 'item_lists_screen.dart';
import 'expired_items_screen.dart';
import 'notes_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userPhone;
  const HomeScreen({super.key, required this.userPhone});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // 🛠️ Dashboard Grid Button များ တည်ဆောက်ပေးသည့် Function
  Widget _buildGridButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey[800]!, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark Mode Theme Background
      // 📱 AppBar ပိုင်း (Hamburger Menu Icon အလိုအလျောက် ပါဝင်မည်)
      appBar: AppBar(
        title: const Text(
          'Smart Expiry Tracker',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // 🍔 ဘေးထွက် Menu (Drawer Settings) ပိုင်း
      drawer: Drawer(
        child: Container(
          color: Colors.grey[950],
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: Colors.grey[900]),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.greenAccent,
                  child: Icon(Icons.person, size: 40, color: Colors.black),
                ),
                accountName: const Text(
                  'User Account',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: Text('Phone: ${widget.userPhone}'),
              ),
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.blueAccent),
                title: const Text(
                  'Settings',
                  style: TextStyle(color: Colors.blue),
                ),
                onTap: () {
                  Navigator.pop(context); // Menu ပြန်ပိတ်မည်
                },
              ),
              const Divider(color: Colors.grey),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Log Out',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 ၁။ စာရိုက်ရှာဖွေရန် Search Box အဝိုင်းဒီဇိုင်း
            TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search items...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                fillColor: Colors.grey[900],
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(color: Colors.grey[800]!),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery =
                      value; // စာရိုက်လိုက်တာနဲ့ ရှာဖွေရေးကို အသက်သွင်းမည်
                });
              },
            ),
            const SizedBox(height: 24),

            // 🎛️ ၂။ Grid View အကွက် ၄ ကွက်
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildGridButton(
                  icon: Icons.add_circle_outline,
                  label: 'Add New Item',
                  color: Colors.blueAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddItemScreen(userPhone: widget.userPhone),
                    ),
                  ),
                ),
                _buildGridButton(
                  icon: Icons.assignment_outlined,
                  label: 'Item Lists',
                  color: Colors.greenAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ItemListsScreen(userPhone: widget.userPhone),
                    ),
                  ),
                ),
                _buildGridButton(
                  icon: Icons.hourglass_disabled_outlined,
                  label: 'Expired Items',
                  color: Colors.redAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ExpiredItemsScreen(userPhone: widget.userPhone),
                    ),
                  ),
                ),
                _buildGridButton(
                  icon: Icons.edit_note_outlined,
                  label: 'Notes',
                  color: Colors.orangeAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          NotesScreen(userPhone: widget.userPhone),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // 📜 ၃။ Recent Additions စာတန်း
            const Text(
              'Recent Additions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // 🔄 ၄။ Search လုပ်ထားခြင်း ရှိ/မရှိ ပေါ်မူတည်ပြီး Real-time Filter ပြုလုပ်ပေးမည့် နေရာ
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(15),
              ),
              child: StreamBuilder<QuerySnapshot>(
                stream: searchQuery.isEmpty
                    ? FirebaseFirestore.instance
                          .collection('users')
                          .doc(widget.userPhone)
                          .collection('my_items')
                          .orderBy('createdAt', descending: true)
                          .limit(
                            3,
                          ) // ပုံမှန်ဆို နောက်ဆုံးထည့်ထားတဲ့ ၃ ခုပဲ ပြမယ်
                          .snapshots()
                    : FirebaseFirestore.instance
                          .collection('users')
                          .doc(widget.userPhone)
                          .collection('my_items')
                          .where('name', isGreaterThanOrEqualTo: searchQuery)
                          .where(
                            'name',
                            isLessThanOrEqualTo: '$searchQuery\uf8ff',
                          ) // စာရိုက်ရှာရင် ရိုက်သလောက်ပဲ ပြမယ်
                          .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Error တက်နေပါသည်',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.greenAccent,
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'ရှာဖွေထားသော ပစ္စည်းမတွေ့ပါ',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      String name = data['name'] ?? 'Unknown';
                      String expiryDate = data['expiryDate'] ?? 'N/A';

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.fastfood,
                          color: Colors.orange,
                        ),
                        title: Text(
                          '${index + 1}. $name',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Expires: $expiryDate',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
