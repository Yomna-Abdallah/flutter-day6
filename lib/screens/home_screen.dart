import 'package:flutter/material.dart';
// import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:dio/dio.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> categories = [];
  List products = [];
  bool isLoading = true;
  String selectedCategory = '';

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  // 🟠 1. جلب التصنيفات
  Future<void> fetchCategories() async {
    final dio = Dio();
    final res = await dio.get('https://dummyjson.com/products/categories');

    if (res.statusCode == 200) {
      setState(() {
        print(res.data); // شوفي شكل الداتا في الكونسول
        categories = (res.data as List)
            .map((cat) => cat['name'] as String)
            .toList();
        isLoading = false;
      });
      if (categories.isNotEmpty) {
        fetchProductsByCategory(categories[0]);
      }
    }
  }

  // 🟠 2. دالة لجلب منتجات كاتيجوري معين (هنستخدمها بعدين)
  Future<void> fetchProductsByCategory(String category) async {
    setState(() {
      isLoading = true;
      selectedCategory = category;
    });

    final dio = Dio();
    final res = await dio.get(
      'https://dummyjson.com/products/category/$category',
    );

    if (res.statusCode == 200) {
      setState(() {
        products = res.data['products'];
        isLoading = false;
        // print("✅ Products for $category: ${res.data['products'].length}");
      });
    }
  }

  @override
  Widget build(BuildContext content) {
    if (isLoading && products.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Products')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Product'),

          bottom: TabBar(
            isScrollable: true,
            tabs: categories.map((cat) => Tab(text: cat)).toList(),
            onTap: (index) {
              fetchProductsByCategory(categories[index]);
            },
          ),
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : GridView.builder(
                padding: EdgeInsets.all(10),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.7,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];

                  return Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Image.network(
                            product['thumbnail'],
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            product['title'],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            '\$${product['price']}',
                            style: TextStyle(color: Colors.deepOrange),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
