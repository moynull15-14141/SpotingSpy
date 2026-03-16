import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../providers/category_provider.dart';

class CategoryChips extends StatelessWidget {
  final List<Category> categories;
  final Function(List<int>) onCategoriesChanged;
  final bool isSelectable;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.onCategoriesChanged,
    this.isSelectable = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Consumer<CategoryProvider>(
        builder: (context, categoryProvider, child) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected =
                  categoryProvider.selectedCategories.contains(category.id);

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: FilterChip(
                  selected: isSelected,
                  onSelected: isSelectable
                      ? (selected) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            categoryProvider.toggleCategory(category.id);
                            onCategoriesChanged(
                                categoryProvider.selectedCategories);
                          });
                        }
                      : null,
                  label: Row(
                    children: [
                      Text(category.displayIcon),
                      SizedBox(width: 6),
                      Text(
                        category.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  selectedColor: Theme.of(context).colorScheme.primary,
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
