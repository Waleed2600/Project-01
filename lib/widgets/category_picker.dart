import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/services.dart';
import '../models/category.dart';
import '../models/transaction.dart';

import '../repositories/categories_repository.dart';

/// Bottom sheet picker for selecting or creating categories
class CategoryPicker extends StatefulWidget {

  const CategoryPicker({
    Key? key,
    required this.initialType,
    this.selectedCategory,
  }) : super(key: key);
  final TransactionType initialType;
  final Category? selectedCategory;

  /// Show the category picker bottom sheet
  static Future<Category?> show(
    BuildContext context, {
    required TransactionType initialType,
    Category? selectedCategory,
  }) {
    return showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      showDragHandle: true,
      builder: (context) => CategoryPicker(
        initialType: initialType,
        selectedCategory: selectedCategory,
      ),
    );
  }

  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late TransactionType _currentType;
  CategoriesRepository? _repository;
  
  List<Category> _categories = [];
  bool _isLoading = true;
  bool _isCreating = false;

  // Create category form controllers
  final _createFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  Color _selectedColor = Colors.blue;
  IconData _selectedIcon = Icons.category;
  late bool _selectedIsIncome;

  @override
  void initState() {
    super.initState();
    _currentType = widget.initialType;
    _selectedIsIncome = _currentType == TransactionType.income;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _currentType == TransactionType.expense ? 0 : 1,
    );
    _tabController.addListener(_onTabChanged);
    _loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _currentType = _tabController.index == 0 
            ? TransactionType.expense 
            : TransactionType.income;
        _selectedIsIncome = _currentType == TransactionType.income;
      });
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      if (_repository != null) {
        final categories = await _repository!.getAll();
        setState(() {
          _categories = categories;
          _isLoading = false;
        });
      } else {
        // Fallback for web - use hardcoded categories
        setState(() {
          _categories = _getDefaultCategories();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading categories: $e')),
        );
      }
    }
  }

  List<Category> get _filteredCategories {
    return _categories
        .where((cat) => cat.isIncome == (_currentType == TransactionType.income))
        .toList();
  }

  void _selectCategory(Category category) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(category);
  }
  
  List<Category> _getDefaultCategories() {
    return Category.defaultCategories;
  }

  void _showCreateForm() {
    setState(() {
      _isCreating = true;
      _nameController.clear();
      _selectedColor = Colors.blue;
      _selectedIcon = Icons.category;
      _selectedIsIncome = _currentType == TransactionType.income;
    });
  }

  void _cancelCreate() {
    setState(() {
      _isCreating = false;
    });
  }

  Future<void> _saveNewCategory() async {
    if (!_createFormKey.currentState!.validate()) return;

    try {
      final newCategory = Category(
        name: _nameController.text.trim(),
        color: _selectedColor,
        isIncome: _selectedIsIncome,
        icon: _selectedIcon,
      );

      Category savedCategory;
      
      if (_repository != null) {
        final savedCategoryId = await _repository!.upsert(newCategory);
        savedCategory = newCategory.copyWith(id: savedCategoryId);
        
        // Refresh categories list
        await _loadCategories();
      } else {
        // On web, just add to local list for now
        final newId = _categories.map((c) => c.id ?? 0).fold(0, (max, id) => id > max ? id : max) + 1;
        savedCategory = newCategory.copyWith(id: newId);
        setState(() {
          _categories.add(savedCategory);
        });
      }
      
      // Close create form
      setState(() {
        _isCreating = false;
      });

      // Show success feedback
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category "${savedCategory.name}" created'),
          duration: const Duration(seconds: 2),
        ),
      );

      // Optionally auto-select the new category
      _selectCategory(savedCategory);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating category: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    
    return Container(
      constraints: BoxConstraints(
        maxHeight: mediaQuery.size.height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Text(
                  'Select Category',
                  style: theme.textTheme.headlineSmall,
                ),
                const Spacer(),
                if (_isCreating)
                  TextButton(
                    onPressed: _cancelCreate,
                    child: const Text('Cancel'),
                  )
                else
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
              ],
            ),
          ),

          if (_isCreating) ...[
            // Create category form
            _buildCreateForm(theme),
          ] else ...[
            // Tab bar
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(
                  icon: Icon(Icons.remove_circle_outline),
                  text: 'Expense',
                ),
                Tab(
                  icon: Icon(Icons.add_circle_outline),
                  text: 'Income',
                ),
              ],
            ),

            // Categories list
            Flexible(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildCategoriesList(theme),
            ),

            // Create new category button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: FilledButton.icon(
                onPressed: _showCreateForm,
                icon: const Icon(Icons.add),
                label: const Text('Create New Category'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCreateForm(ThemeData theme) {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _createFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a category name';
                  }
                  return null;
                },
                autofocus: true,
              ),
              const SizedBox(height: 16),

              // Type selector
              Text('Type', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Expense'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Income'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {_selectedIsIncome},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedIsIncome = selection.first;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Color picker
              Text('Color', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              _buildColorPicker(),
              const SizedBox(height: 16),

              // Icon picker  
              Text('Icon', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              _buildIconPicker(),
              const SizedBox(height: 24),

              // Save button
              FilledButton(
                onPressed: _saveNewCategory,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Create Category'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    const colors = [
      Colors.red, Colors.pink, Colors.purple, Colors.deepPurple,
      Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan,
      Colors.teal, Colors.green, Colors.lightGreen, Colors.lime,
      Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange,
      Colors.brown, Colors.grey, Colors.blueGrey,
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: colors.map((color) {
        final isSelected = _selectedColor == color;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedColor = color;
            });
            HapticFeedback.selectionClick();
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)]
                  : null,
            ),
            child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIconPicker() {
    const icons = [
      Icons.category, Icons.restaurant, Icons.home, Icons.directions_car,
      Icons.shopping_cart, Icons.flash_on, Icons.movie, Icons.local_hospital,
      Icons.school, Icons.work, Icons.money_off, Icons.card_giftcard,
      Icons.sports_esports, Icons.fitness_center, Icons.pets, Icons.flight,
      Icons.coffee, Icons.shopping_bag, Icons.local_gas_station, Icons.phone,
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: icons.map((icon) {
        final isSelected = _selectedIcon == icon;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedIcon = icon;
            });
            HapticFeedback.selectionClick();
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected ? _selectedColor : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: isSelected
                  ? Border.all(color: _selectedColor, width: 2)
                  : null,
            ),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoriesList(ThemeData theme) {
    final filteredCategories = _filteredCategories;

    if (filteredCategories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.category_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No ${_currentType.displayName.toLowerCase()} categories yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first category to get started',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: filteredCategories.length,
      itemBuilder: (context, index) {
        final category = filteredCategories[index];
        final isSelected = widget.selectedCategory?.id == category.id;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: isSelected ? 4 : 1,
          child: Semantics(
            label: 'Select ${category.name} category',
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: category.color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category.icon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(category.name),
              trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.green) : null,
              onTap: () => _selectCategory(category),
            ),
          ),
        );
      },
    );
  }
}