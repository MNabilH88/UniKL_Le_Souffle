import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../services/firestore_service.dart';
import '../models/menu_package.dart';

class AdminAddEditMenuScreen extends StatefulWidget {
  const AdminAddEditMenuScreen({super.key});

  @override
  State<AdminAddEditMenuScreen> createState() => _AdminAddEditMenuScreenState();
}

class _AdminAddEditMenuScreenState extends State<AdminAddEditMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _catController = TextEditingController();
  final _imgController = TextEditingController(); //URL/Path string

  // Dynamic Includes List
  final List<String> _includes = [];
  final _includeItemController = TextEditingController();

  bool _isEditing = false;
  String? _editingId;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as MenuPackage?;
    if (args != null && !_isEditing) {
      _isEditing = true;
      _editingId = args.id;
      _nameController.text = args.name;
      _descController.text = args.description;
      _priceController.text = args.price.toString();
      _catController.text = args.category;
      _imgController.text = args.imageUrl;
      _includes.addAll(args.includes);
    }
  }

  Future<void> _savePackage() async {
    if (_formKey.currentState!.validate()) {
      if (_includes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Please add at least one included item')));
        return;
      }

      setState(() => _isSaving = true);

      final firestoreService = FirestoreService();

      final newPkg = MenuPackage(
          id: _isEditing ? _editingId! : '',
          name: _nameController.text,
          description: _descController.text,
          price: double.parse(_priceController.text),
          category: _catController.text,
          imageUrl: _imgController.text.isNotEmpty
              ? _imgController.text
              : 'assets/images/placeholder_food.png',
          includes: List.from(_includes));

      try {
        if (_isEditing) {
          await firestoreService.updatePackage(newPkg);
        } else {
          await firestoreService.addPackage(newPkg);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Package saved successfully!')));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: $e')));
          setState(() => _isSaving = false);
        }
      }
    }
  }

  void _addIncludeItem() {
    if (_includeItemController.text.isNotEmpty) {
      setState(() {
        _includes.add(_includeItemController.text);
        _includeItemController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.getAdminTheme(),
      child: Scaffold(
        appBar: AppBar(
            title: Text(_isEditing ? 'Edit Package' : 'Add New Package')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField('Package Name *', _nameController,
                    hint: 'e.g., Campus Deal'),
                _buildTextField('Description *', _descController,
                    hint: 'Describe the package...', maxLines: 3),
                Row(
                  children: [
                    Expanded(
                        child: _buildTextField(
                            'Base Price (RM) *', _priceController,
                            isNumber: true, hint: '25.00')),
                    const SizedBox(width: 16),
                    Expanded(
                        child: _buildTextField('Category *', _catController,
                            hint: 'e.g., Lunch')),
                  ],
                ),
                _buildTextField('Image URL (Optional)', _imgController,
                    hint: 'assets/images/campus_deal.png'),
                const SizedBox(height: 20),
                const Text('Package Includes *',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _includeItemController,
                        decoration: const InputDecoration(
                            hintText: 'Add an item...',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _addIncludeItem,
                      icon: const Icon(Icons.add),
                    )
                  ],
                ),
                const SizedBox(height: 10),
                if (_includes.isEmpty)
                  const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('No items added yet',
                          style: TextStyle(color: Colors.grey))),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _includes
                      .map((item) => Chip(
                            label: Text(item),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () =>
                                setState(() => _includes.remove(item)),
                            backgroundColor: Colors.purple.shade50,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _savePackage,
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16)),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.save),
                              const SizedBox(width: 8),
                              Text(_isEditing
                                  ? 'Update Package'
                                  : 'Create Package'),
                            ],
                          ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isNumber = false, int maxLines = 1, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            maxLines: maxLines,
            decoration: InputDecoration(hintText: hint),
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
        ],
      ),
    );
  }
}
