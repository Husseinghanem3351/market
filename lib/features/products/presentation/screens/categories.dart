import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/widgets/category_widget.dart';
import 'package:market/global/global_methods.dart';

import '../../domain/entities/category.dart';
import 'add_new_category.dart';

class Categories extends StatelessWidget {
  const Categories({
    super.key,
    required this.categories,
  });

  final List<CategoryEntity> categories;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        listener: (context, state) {},
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('قائمة أصناف وتصنيفات المواد',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      navigateTo(context, const AddNewCategory());
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة صنف جديد'),
                  ),
                ),
              ],
            ),
            body: categories.isEmpty
                ? const Center(child: Text('لا يوجد أصناف مسجلة'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) => CategoryWidget(
                      category: categories[index],
                    ),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemCount: categories.length,
                  ),
          );
        },
      ),
    );
  }
}
