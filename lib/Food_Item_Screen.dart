import 'package:flutter/material.dart';
import 'dart:io';
import 'Food_item_addedit.dart';

class FoodItem {
  int id;
  String name;
  double price;
  bool isAvailable;
  String? imagePath;
  String icon;

  FoodItem({
    required this.id,
    required this.name,
    required this.price,
    this.isAvailable = true,
    this.imagePath,
    this.icon = "🍲",
  });
}

class FoodItemData {
  static final List<FoodItem> items = [
    FoodItem(id: 1, name: "Paneer Butter Masala", price: 180, icon: "🧀"),
    FoodItem(id: 2, name: "Dal Makhani", price: 150, icon: "🍲"),
    FoodItem(id: 3, name: "Steamed Rice", price: 90, icon: "🍚"),
    FoodItem(id: 4, name: "Mix Veg Sabji", price: 150, icon: "🥗"),
  ];
}

class FoodItemScreen extends StatefulWidget {
  const FoodItemScreen({super.key});

  @override
  State<FoodItemScreen> createState() => _FoodItemScreenState();
}

class _FoodItemScreenState extends State<FoodItemScreen> {
  void _toggleAvailability(int index) {
    setState(() {
      FoodItemData.items[index].isAvailable = !FoodItemData.items[index].isAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Items"),
        centerTitle: true,
        elevation: 2,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FoodItemAddEditScreen()),
          );
          setState(() {});
        },
        label: const Text("Add New"),
        icon: const Icon(Icons.add),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: FoodItemData.items.length,
        itemBuilder: (context, index) {
          final item = FoodItemData.items[index];
          return GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FoodItemAddEditScreen(
                    foodItem: item,
                  ),
                ),
              );
              setState(() {});
            },
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      ),
                      child: item.imagePath != null && item.imagePath!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              child: item.imagePath!.startsWith('http') 
                                ? Image.network(item.imagePath!, fit: BoxFit.cover)
                                : Image.file(File(item.imagePath!), fit: BoxFit.cover),
                            )
                          : Center(child: Text(item.icon, style: const TextStyle(fontSize: 50))),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("₹${item.price.toStringAsFixed(0)}", 
                              style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)
                            ),
                            SizedBox(
                              height: 24,
                              child: Switch(
                                value: item.isAvailable,
                                activeColor: Theme.of(context).primaryColor,
                                onChanged: (_) => _toggleAvailability(index),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
