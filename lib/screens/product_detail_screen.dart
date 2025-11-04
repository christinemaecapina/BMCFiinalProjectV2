import 'package:flutter/material.dart';

class ProductDetailScreen extends StatelessWidget {

  // The full product data map from Firestore
  final Map<String, dynamic> productData;
  // The unique ID of the Firestore document
  final String productId;

  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    // Extract data from the map for cleaner access
    final String name = productData['name'];
    final String description = productData['description'];
    final String imageUrl = productData['imageUrl'];
    final double price = (productData['price'] as num? ?? 0.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
      ),
      // SingleChildScrollView allows the content to scroll
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Full-width Image
            Image.network(
              imageUrl,
              height: 250,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 250,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(),
                );
              },
            ),

            // Details Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price Tag
                  Text(
                    '₱${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Product Name
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Divider(height: 30),

                  // Description Header
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Product Description
                  Text(
                    description,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),

                  // Empty space at the bottom for aesthetic purposes
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),

      // Fixed bottom button
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).padding.bottom + 10, // Adjust for notch
          top: 8,
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            // TODO: Implement 'Add to Cart' logic in the next module
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Product added to cart! (Placeholder)')),
            );
          },
          icon: const Icon(Icons.shopping_cart),
          label: const Text('Add to Cart'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ),
    );
  }
}