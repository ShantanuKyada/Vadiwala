import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'Food_Item_Screen.dart';

class FoodItemAddEditScreen extends StatefulWidget {
  final FoodItem? foodItem;

  const FoodItemAddEditScreen({
    super.key,
    this.foodItem,
  });

  @override
  State<FoodItemAddEditScreen> createState() => _FoodItemAddEditScreenState();
}

class _FoodItemAddEditScreenState extends State<FoodItemAddEditScreen> {
  final _formKey         = GlobalKey<FormState>();
  final _nameController  = TextEditingController();
  final _priceController = TextEditingController();
  final _picker          = ImagePicker();

  File? _image;
  bool  _isActive = true;
  bool  _isSaving = false;

  @override
  void initState() {
    super.initState();

    final item = widget.foodItem;
    if (item != null) {
      _nameController.text  = item.name;
      _priceController.text = item.price.toString();
      _isActive             = item.isAvailable;

      final path = item.imagePath;
      if (path != null && path.isNotEmpty && !path.startsWith('http')) {
        final file = File(path);
        if (file.existsSync()) _image = file;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final name      = _nameController.text.trim();
    final price     = double.parse(_priceController.text.trim());
    final imagePath = _image?.path ?? widget.foodItem?.imagePath;

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    if (widget.foodItem == null) {
      FoodItemData.items.add(
        FoodItem(
          id:          DateTime.now().millisecondsSinceEpoch,
          name:        name,
          price:       price,
          isAvailable: _isActive,
          imagePath:   imagePath,
        ),
      );
    } else {
      final index = FoodItemData.items
          .indexWhere((e) => e.id == widget.foodItem!.id);
      if (index != -1) {
        FoodItemData.items[index] = FoodItem(
          id:          widget.foodItem!.id,
          name:        name,
          price:       price,
          isAvailable: _isActive,
          imagePath:   imagePath,
        );
      }
    }

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.foodItem == null
              ? '"$name" added successfully'
              : '"$name" updated successfully',
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.foodItem == null ? "Add Food Item" : "Edit Food Item",
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImagePicker(),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: "Food Item Name",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.fastfood),
                    ),
                    validator: (v) =>
                    v == null || v.trim().isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: "Rate per Kg",
                      prefixText: "₹ ",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    validator: (v) =>
                    v == null || double.tryParse(v) == null
                        ? "Enter valid amount"
                        : null,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Item Availability"),
                    subtitle: Text(
                      _isActive ? "Currently Available" : "Currently Unavailable",
                    ),
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveForm,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "Save Food Item",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    Widget content;

    if (_image != null) {
      content = Image.file(_image!, fit: BoxFit.cover);
    } else if (widget.foodItem?.imagePath != null &&
        widget.foodItem!.imagePath!.startsWith('http')) {
      content = Image.network(
        widget.foodItem!.imagePath!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      content = _placeholder();
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: content,
        ),
      ),
    );
  }

  Widget _placeholder() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo, size: 42, color: Colors.grey),
          SizedBox(height: 8),
          Text(
            "Tap to upload image",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
