import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <<< 1. ADD: Firestore Import
import 'package:digitalcomicsmanga_app/screens/admin_panel_screen.dart'; // <<< 2. ADD: Admin Screen Import
import 'package:digitalcomicsmanga_app/widgets/product_card.dart'; // <<< 3. ADD: Product Card Widget
import 'package:digitalcomicsmanga_app/screens/product_detail_screen.dart'; // <<< 4. ADD: Product Detail Screen

// 5. Change StatelessWidget to StatefulWidget for role management
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // State variables for role check
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _fetchUserRole(); // Start fetching the role when the screen initializes
  }

  // Function to fetch the user's role from the Firestore 'users' collection
  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      // Query the document matching the current user's UID
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      // If the document exists, update the role
      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = doc.data()!['role'] ?? 'user'; // Use 'user' if role field is missing
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
    }
  }

  // Function to sign out the user
  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentUser != null ? 'Welcome, ${_currentUser!.email}' : 'Home'),
        actions: [

          // <<< KEY CHANGE: Conditional Admin Panel Button
          // The button is only included in the list IF _userRole is 'admin'
          if (_userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Panel',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanelScreen(),
                  ),
                );
              },
            ),

          // The logout button (always visible)
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _signOut,
          ),
        ],
      ),

      // <<< KEY CHANGE: Body replaced with StreamBuilder for Products
      body: StreamBuilder<QuerySnapshot>(

        // The stream listens for real-time changes in the 'products' collection
        stream: FirebaseFirestore.instance
            .collection('products')
            .orderBy('createdAt', descending: true) // Sort products by newest first
            .snapshots(),

        builder: (context, snapshot) {

          // State 1: Show loading spinner while fetching data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // State 2: Show error message if data fails to load
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // State 3: Show message if no products exist
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('No products found. Add some in the Admin Panel!', textAlign: TextAlign.center),
              ),
            );
          }

          // State 4: Data is ready, display the grid
          final products = snapshot.data!.docs;

          // Use GridView.builder for a scrollable, 2-column layout
          return GridView.builder(
            padding: const EdgeInsets.all(10.0),

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 items per row
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3 / 4, // Card height-to-width ratio
            ),

            itemCount: products.length,
            itemBuilder: (context, index) {
              final productDoc = products[index];
              final productData = productDoc.data() as Map<String, dynamic>;

              // Use the ProductCard widget for a clean display
              return ProductCard(
                productName: productData['name'],
                // Ensure price is read as a double, with a fallback
                price: (productData['price'] as num? ?? 0.0).toDouble(),
                imageUrl: productData['imageUrl'],
                onTap: () { // Navigate to the product detail screen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                        productData: productData,
                        productId: productDoc.id, // Pass the Firestore Document ID
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}