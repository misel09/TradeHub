// lib/screens/products/add_product_screen.dart
// TradeHub Add Product — Redesigned for Navy & Cream minimalist aesthetic

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_helpers.dart';
import '../../utils/app_constants.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  String? _selectedCategory;
  final List<File> _pickedImages = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final xFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (xFile != null) setState(() => _pickedImages.add(File(xFile.path)));
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = context.watch<ProductProvider>().isUploading;
    final categories = ['Electronics', 'Fashion', 'Home', 'Sports'];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(title: const Text('Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Description', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.navy, fontSize: 16)),
              const SizedBox(height: 8),
              TextField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Description and customer...',
                  fillColor: AppTheme.softGrey,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Price', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.navy, fontSize: 16)),
              const SizedBox(height: 8),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixText: '\$ ',
                  fillColor: AppTheme.softGrey,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Category', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.navy, fontSize: 16)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(fillColor: AppTheme.softGrey, hintText: 'Select category'),
                items: categories.map((cat) {
                  return DropdownMenuItem(value: cat, child: Text(cat));
                }).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              const SizedBox(height: 24),
              
              // Photo upload placeholders from Mockup
              const Text('Photo upload', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.navy, fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(3, (index) {
                  return GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.softGrey,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                      ),
                      child: index < _pickedImages.length 
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(_pickedImages[index], fit: BoxFit.cover),
                          )
                        : Icon(Icons.camera_alt_outlined, color: Colors.grey.shade400, size: 32),
                    ),
                  );
                }),
              ),
              
              const SizedBox(height: 60),

              // Large Navy "Photo upload" (List Product) button at bottom
              ElevatedButton(
                onPressed: isUploading ? null : () async {
                  if (_pickedImages.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please upload at least one photo')));
                    return;
                  }
                  // Submit logic triggered here
                  final auth = context.read<AuthProvider>();
                  final productProvider = context.read<ProductProvider>();
                  final success = await productProvider.addProduct(
                    sellerId: auth.currentUser!.uid,
                    sellerName: auth.currentUser!.name,
                    sellerPhotoUrl: auth.currentUser!.photoUrl,
                    title: _descController.text.split('\n')[0],
                    description: _descController.text,
                    price: double.tryParse(_priceController.text) ?? 0.0,
                    category: _selectedCategory ?? 'Other',
                    imageFiles: _pickedImages,
                  );
                  if (success && mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: isUploading ? const CircularProgressIndicator(color: Colors.white) : const Text('Photo upload'), // Button text matches the mockup literal "Photo upload"
              ),
            ],
          ),
        ),
      ),
    );
  }
}
