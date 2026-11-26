import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pos_mobile/helpers/category_card.dart';
import 'package:pos_mobile/helpers/product_card.dart';
import 'package:pos_mobile/models/category.dart';
import 'package:pos_mobile/models/product.dart';
import 'package:pos_mobile/screens/explore_screen.dart';
import 'package:pos_mobile/services/api_service.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with AutomaticKeepAliveClientMixin {
  List<Product> _meat = [];

  List<Category> _groceries = [];

  List<Product> _bestSell = [];

  List<Product> _exclusiveOffers = [];

  final List<String> _slider = [
    'assets/images/B1.png',
    'assets/images/B2.png',
    'assets/images/B3.png',
    'assets/images/B4.png',
  ];

  final List<Color> _categoryCardColors = const [
    Color(0xffF7F0E7),
    Color(0xffE8F5E9),
  ];

  int currentSlideIndex = 0;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final categories = await ApiService.getCategories();

      final homeProducts = await ApiService.getHomeProducts();

      // Get normal product list
      final productData = await ApiService.getProducts();

      if (!mounted) return;

       // Find Meat category by NAME
    final meatCategory = categories.cast<Category?>().firstWhere(
      (category) =>
          category != null &&
          category.title == 'Fresh Meat, Seafood & Poultry',
      orElse: () => null,
    );

    // Get Meat category ID
    final meatCategoryId = meatCategory?.id;

    // debugPrint('Meat Category ID: $meatCategoryId');

    // Debug products
    for (final product in productData.products) {
      // debugPrint(
      //   'Product: ${product.name}, Category ID: ${product.categoryId}',
      // );
    }

    setState(() {
      // All active categories
      _groceries = categories
          .where((category) => category.isActive)
          .toList();

      // Best selling
      _bestSell = homeProducts.bestSellings
          .where((product) => product.isActive)
          .toList();

      // Exclusive offers
      _exclusiveOffers = homeProducts.exclusiveOffers
          .where((product) => product.isActive)
          .toList();

      // Fresh Meat
      _meat = productData.products
    .where(
      (product) =>
          product.isActive &&
          product.category?.title == 'Fresh Meat, Seafood & Poultry',
    )
    .toList();

      _isLoading = false;
      _loadError = null;
    });
  } catch (error) {
    debugPrint('FETCH ERROR: $error');

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _loadError = 'Unable to load shop data';
    });
  }
}

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: true,

          flexibleSpace: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 15),
                // Logo
                Image.asset('assets/images/Group.png', height: 30),

                const SizedBox(height: 15),

                // Location
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Dhaka, Bannassre',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_loadError!),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: fetchData,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            )
          : ListView(
              scrollDirection: Axis.vertical,
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: CupertinoSearchTextField(
                        // controller: _searchController,
                        backgroundColor: const Color.fromRGBO(242, 243, 242, 1),
                        padding: const EdgeInsets.all(16),
                        prefixInsets: const EdgeInsets.only(left: 16),
                        prefixIcon: const Icon(
                          CupertinoIcons.search,
                          size: 22,
                          color: Colors.black,
                        ),
                        placeholder: 'Search product',
                        placeholderStyle: const TextStyle(
                          color: Colors.black54,
                          fontSize: 16,
                        ),
                        // Text when typing
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        cursorColor: Colors.black,
                        itemColor: Colors.black54,

                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),

                //carousel slider
                Stack(
                  alignment: Alignment.bottomCenter,

                  children: [
                    CarouselSlider(
                      items: [
                        for (String item in _slider)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              item,
                              width: 360,
                              height: 140,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                      options: CarouselOptions(
                        height: 120,
                        autoPlay: true,
                        autoPlayInterval: Duration(seconds: 3),
                        viewportFraction: 1,
                        onPageChanged: (index, reason) {
                          currentSlideIndex = index;
                          setState(() {});
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int index = 0; index < _slider.length; index++)
                            AnimatedContainer(
                              duration: Duration(milliseconds: 500),
                              width: currentSlideIndex == index ? 16 : 6,
                              height: 6,
                              margin: EdgeInsets.only(
                                right: index == _slider.length - 1 ? 0 : 6,
                              ),
                              decoration: BoxDecoration(
                                color: currentSlideIndex == index
                                    ? Colors.green
                                    : Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),
                //exclusive offer
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Exclusive Offers',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          // padding: EdgeInsets.zero,
                          // minimumSize: Size.zero,
                          // tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'See All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: 320,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.all(20),
                    children: [
                      for (
                        int index = 0;
                        index < _exclusiveOffers.length;
                        index++
                      )
                        Padding(
                          padding: EdgeInsets.only(
                            right: index == _exclusiveOffers.length - 1
                                ? 0
                                : 16,
                          ),
                          child: ProductCard(product: _exclusiveOffers[index]),
                        ),
                    ],
                  ),
                ),

                //best selling
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Best Selling',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          // padding: EdgeInsets.zero,
                          // minimumSize: Size.zero,
                          // tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'See All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: 320,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.all(20),
                    children: [
                      for (int index = 0; index < _bestSell.length; index++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: index == _bestSell.length - 1 ? 0 : 16,
                          ),
                          child: ProductCard(product: _bestSell[index]),
                        ),
                    ],
                  ),
                ),

                //Groceries
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Groceries',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(),
                        child: Text(
                          'See All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: 140,
                  width: 220,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(20),
                    children: [
                      for (int index = 0; index < _groceries.length; index++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: index == _groceries.length - 1 ? 0 : 16,
                          ),
                          child: CategoryCard(
                            category: _groceries[index],
                            backgroundColor:
                                _categoryCardColors[index %
                                    _categoryCardColors.length],
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CategoryProductsScreen(
                                    category: _groceries[index],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                //meat
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Fresh Meat',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(),
                        child: Text(
                          'See All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 320,
                  child: _meat.isEmpty
                      ? const Center(
                          child: Text('No products available in this category'),
                        )
                      : ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.all(20),
                          children: [
                            for (int index = 0; index < _meat.length; index++)
                              Padding(
                                padding: EdgeInsets.only(
                                  right: index == _meat.length - 1 ? 0 : 16,
                                ),
                                child: ProductCard(product: _meat[index]),
                              ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}
