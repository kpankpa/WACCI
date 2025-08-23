import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import '../../config/theme.dart';
import '../../services/admin_product_service.dart';
import '../../providers/category_provider.dart';
import '../../models/product_model.dart';
import '../../utils/debug_logger.dart';

class AdminEditProductScreen extends ConsumerStatefulWidget {
  final ProductModel product;
  
  const AdminEditProductScreen({
    super.key,
    required this.product,
  });

  @override
  ConsumerState<AdminEditProductScreen> createState() => _AdminEditProductScreenState();
}

class _AdminEditProductScreenState extends ConsumerState<AdminEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _unitController;
  
  late String _selectedCategory;
  late String _selectedSubCategory;
  late bool _isAvailable;
  late bool _isFeatured;
  late bool _isOrganic;
  bool _isLoading = false;
  
  List<PlatformFile> _selectedImages = [];
  List<Uint8List> _imagesData = [];
  List<String> _existingImageUrls = [];
  final List<String> _imagesToDelete = [];
  
  final AdminProductService _productService = AdminProductService();

  @override
  void initState() {
    super.initState();
    DebugLogger.product('🔧 [EDIT_PRODUCT] Initializing edit screen for: ${widget.product.name}');
    
    // Initialize controllers with existing product data
    _nameController = TextEditingController(text: widget.product.name);
    _descriptionController = TextEditingController(text: widget.product.description);
    _priceController = TextEditingController(text: widget.product.price.toString());
    _stockController = TextEditingController(text: widget.product.stockQuantity.toString());
    _unitController = TextEditingController(text: widget.product.unit);
    
    // Initialize other fields
    _selectedCategory = widget.product.category;
    _selectedSubCategory = widget.product.subCategory ?? widget.product.category;
    _isAvailable = widget.product.isAvailable;
    _isFeatured = widget.product.isFeatured ?? false;
    _isOrganic = widget.product.isOrganic ?? false;
    _existingImageUrls = List.from(widget.product.imageUrls);
    
    DebugLogger.product('📝 [EDIT_PRODUCT] Product data loaded - Category: $_selectedCategory, Stock: ${widget.product.stockQuantity}');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    DebugLogger.product('📷 [EDIT_PRODUCT] Starting image picker...');
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedImages = result.files;
          _imagesData = result.files
              .where((file) => file.bytes != null)
              .map((file) => file.bytes!)
              .toList();
        });
        DebugLogger.product('✅ [EDIT_PRODUCT] Selected ${result.files.length} new images');
      }
    } catch (e) {
      DebugLogger.product('❌ [EDIT_PRODUCT] Image picker error: $e');
      _showSnackBar('Error picking images: $e', isError: true);
    }
  }

  void _removeExistingImage(String imageUrl) {
    DebugLogger.product('🗑️ [EDIT_PRODUCT] Marking image for deletion: $imageUrl');
    setState(() {
      _existingImageUrls.remove(imageUrl);
      _imagesToDelete.add(imageUrl);
    });
  }

  Future<void> _updateProduct() async {
    DebugLogger.product('⏳ [EDIT_PRODUCT] Starting product update...');
    if (!_formKey.currentState!.validate()) {
      DebugLogger.product('❌ [EDIT_PRODUCT] Form validation failed');
      return;
    }
    
    if (_selectedCategory.isEmpty) {
      _showSnackBar('Please select a category', isError: true);
      return;
    }
    
    if (_existingImageUrls.isEmpty && _imagesData.isEmpty) {
      _showSnackBar('Please add at least one product image', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      DebugLogger.product('📝 [EDIT_PRODUCT] Updating product data...');
      
      // Convert PlatformFile to File if available
      File? imageFile;
      if (_selectedImages.isNotEmpty && _selectedImages.first.path != null) {
        imageFile = File(_selectedImages.first.path!);
      }

      await _productService.updateProduct(
        productId: widget.product.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        category: _selectedCategory,
        subCategory: _selectedSubCategory.isEmpty ? _selectedCategory : _selectedSubCategory,
        stockQuantity: int.parse(_stockController.text),
        unit: _unitController.text.trim(),
        isAvailable: _isAvailable,
        isFeatured: _isFeatured,
        isOrganic: _isOrganic,
        existingImageUrls: _existingImageUrls,
        newImageFile: imageFile,
        imagesToDelete: _imagesToDelete,
      );

      DebugLogger.product('✅ [EDIT_PRODUCT] Product updated successfully');
      _showSnackBar('Product updated successfully!');
      Navigator.of(context).pop(true); // Return true to indicate success
    } catch (e) {
      DebugLogger.product('❌ [EDIT_PRODUCT] Update failed: $e');
      _showSnackBar('Error updating product: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppTheme.primaryGreen,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryNamesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit ${widget.product.name}'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _updateProduct,
              child: const Text(
                'SAVE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Images Section
                    _buildImageSection(),
                    const SizedBox(height: 24),
                    
                    // Basic Information
                    _buildBasicInfoSection(),
                    const SizedBox(height: 24),
                    
                    // Category Section
                    _buildCategorySection(categoriesAsync),
                    const SizedBox(height: 24),
                    
                    // Stock Information
                    _buildStockSection(),
                    const SizedBox(height: 24),
                    
                    // Settings
                    _buildSettingsSection(),
                    const SizedBox(height: 32),
                    
                    // Update Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _updateProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                'Update Product',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Images',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          // Existing Images
          if (_existingImageUrls.isNotEmpty) ...[
            const Text(
              'Current Images:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _existingImageUrls.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final imageUrl = _existingImageUrls[index];
                  return Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(IconlyLight.image),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeExistingImage(imageUrl),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // New Images
          if (_imagesData.isNotEmpty) ...[
            const Text(
              'New Images:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _imagesData.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        _imagesData[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // Add Images Button
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.primaryGreen.withOpacity(0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      IconlyLight.camera,
                      size: 32,
                      color: AppTheme.primaryGreen,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Add More Images',
                      style: TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Basic Information',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          // Product Name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Product Name',
              hintText: 'Enter product name',
              border: OutlineInputBorder(),
              prefixIcon: Icon(IconlyLight.bag),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Product name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Description
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Enter product description',
              border: OutlineInputBorder(),
              prefixIcon: Icon(IconlyLight.document),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Description is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Price
          TextFormField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Price (GHS)',
              hintText: 'Enter price',
              border: OutlineInputBorder(),
              prefixIcon: Icon(IconlyLight.wallet),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Price is required';
              }
              final price = double.tryParse(value);
              if (price == null || price <= 0) {
                return 'Please enter a valid price';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(AsyncValue<List<String>> categoriesAsync) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          categoriesAsync.when(
            loading: () => const CircularProgressIndicator(),
            error: (error, stack) => Text('Error loading categories: $error'),
            data: (categories) => Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedCategory.isNotEmpty ? _selectedCategory : null,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(IconlyLight.category),
                  ),
                  items: List<String>.from(categories).map<DropdownMenuItem<String>>((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value ?? '';
                      _selectedSubCategory = value ?? '';
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a category';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stock Information',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              // Stock Quantity
              Expanded(
                child: TextFormField(
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stock Quantity',
                    hintText: 'Enter quantity',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(IconlyLight.paper),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Stock quantity is required';
                    }
                    final stock = int.tryParse(value);
                    if (stock == null || stock < 0) {
                      return 'Please enter a valid quantity';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              
              // Unit
              Expanded(
                child: TextFormField(
                  controller: _unitController,
                  decoration: const InputDecoration(
                    labelText: 'Unit',
                    hintText: 'kg, pieces, etc.',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(IconlyLight.chart),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Unit is required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Settings',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          
          // Available
          SwitchListTile(
            title: const Text('Available for sale'),
            subtitle: const Text('Enable this to make the product available for customers'),
            value: _isAvailable,
            onChanged: (value) {
              setState(() {
                _isAvailable = value;
              });
            },
            activeColor: AppTheme.primaryGreen,
          ),
          
          // Featured
          SwitchListTile(
            title: const Text('Featured product'),
            subtitle: const Text('Featured products appear prominently on the home page'),
            value: _isFeatured,
            onChanged: (value) {
              setState(() {
                _isFeatured = value;
              });
            },
            activeColor: AppTheme.primaryGreen,
          ),
          
          // Organic
          SwitchListTile(
            title: const Text('Organic product'),
            subtitle: const Text('Mark this product as organically grown'),
            value: _isOrganic,
            onChanged: (value) {
              setState(() {
                _isOrganic = value;
              });
            },
            activeColor: AppTheme.primaryGreen,
          ),
        ],
      ),
    );
  }
}
