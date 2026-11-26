import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:pos_mobile/models/nutrition.dart';
import 'package:pos_mobile/models/product.dart';
import 'package:pos_mobile/services/api_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isFavorite = false;
  bool _isProductDetailExpanded = false;
  bool _isNutritionExpanded = false;

  int _quantity = 1;
  int selectedImageIndex = 0;

  late double rating;

  @override
  void initState() {
    super.initState();

    rating = widget.product.rating;
  }

  Widget _buildNutritionDetails() {
    final nutritions = widget.product.nutritions;

    if (nutritions.isEmpty) {
      return const Text(
        'No nutrition details are available.',
        style: TextStyle(
          color: Colors.grey,
        ),
      );
    }

       return Column(
      children: nutritions.map((nutrition) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 4,
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(
                nutrition.name,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
              Text(
                '${nutrition.value} ${nutrition.unit}',
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

    Widget _buildProductImage(String image) {
    final imageUrl = ApiService.imageUrl(image);

    if (imageUrl.isEmpty) {
      return const Icon(
        Icons.image_outlined,
        size: 100,
        color: Colors.black26,
      );
    }

    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        width: double.infinity,
        fit: BoxFit.contain,
        webHtmlElementStrategy:
            WebHtmlElementStrategy.prefer,
        errorBuilder: (_, __, ___) {
          return const Icon(
            Icons.image_outlined,
            size: 100,
            color: Colors.black26,
          );
        },
      );
    }

    return Image.asset(
      imageUrl,
      width: double.infinity,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) {
        return const Icon(
          Icons.image_outlined,
          size: 100,
          color: Colors.black26,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 1,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
          ),
        ),

        title: const Text(
          'Product detail',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),

        centerTitle: true,

        actions: [
          IconButton(
            onPressed: () {
              // Share product
            },
            icon: const Icon(
              Icons.share,
              color: Colors.black,
            ),
          ),

          const SizedBox(width: 10),
        ],
      ),

      // --------------------------------------------------
      // Body
      // --------------------------------------------------

      body: ListView(
        padding: EdgeInsets.zero,
        children: [

          // =================================================
          // Product Images
          // =================================================

          Container(
            height: 320,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: images.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 100,
                      color: Colors.black26,
                    ),
                  )
                : CarouselSlider.builder(
                    itemCount: images.length,

                    itemBuilder: (
                      context,
                      index,
                      realIndex,
                    ) {
                      return SizedBox(
                        width: double.infinity,
                        child: _buildProductImage(
                          images[index],
                        ),
                      );
                    },

                    options: CarouselOptions(
                      height: 320,

                      enableInfiniteScroll:
                          images.length > 1,

                      autoPlay:
                          images.length > 1,

                      autoPlayInterval:
                          const Duration(seconds: 3),

                      autoPlayAnimationDuration:
                          const Duration(
                        milliseconds: 800,
                      ),

                      enlargeCenterPage: false,

                      viewportFraction: 1.0,

                      onPageChanged: (
                        index,
                        reason,
                      ) {
                        setState(() {
                          selectedImageIndex =
                              index;
                        });
                      },
                    ),
                  ),
          ),

          // =================================================
          // Product Information
          // =================================================

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [

                // ------------------------------------------------
                // Title + Favorite
                // ------------------------------------------------

                Row(
                  children: [

                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        setState(() {
                          _isFavorite =
                              !_isFavorite;
                        });
                      },

                      icon: Icon(
                        _isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,

                        color: _isFavorite
                            ? Colors.red
                            : Colors.black,
                      ),
                    ),
                  ],
                ),

                // ------------------------------------------------
                // Unit
                // ------------------------------------------------

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    product.unitValue > 0 &&
                            product.unit.isNotEmpty
                        ? '${product.unitValue} ${product.unit}'
                        : product.description,

                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // =================================================
                // Quantity + Price
                // =================================================

                Row(
                  children: [

                    // Minus
                    IconButton(
                      icon: const Icon(
                        Icons.remove,
                      ),

                      onPressed: () {
                        if (_quantity > 1) {
                          setState(() {
                            _quantity--;
                          });
                        }
                      },
                    ),

                    // Quantity
                    Container(
                      width: 40,
                      height: 40,

                      alignment:
                          Alignment.center,

                      decoration:
                          BoxDecoration(
                        border: Border.all(
                          color: Colors.grey,
                        ),
                        borderRadius:
                            BorderRadius.circular(
                          10,
                        ),
                      ),

                      child: Text(
                        _quantity.toString(),
                      ),
                    ),

                    // Plus
                    IconButton(
                      onPressed: () {
                        if (_quantity <
                            product.stock) {
                          setState(() {
                            _quantity++;
                          });
                        }
                      },

                      icon: const Icon(
                        Icons.add,
                        color: Colors.green,
                      ),
                    ),

                    const Spacer(),

                    // ------------------------------------------------
                    // Price
                    // ------------------------------------------------

                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,

                      children: [

                        if (product.hasDiscount)
                          Row(
                            children: [

                              Container(
                                padding:
                                    const EdgeInsets
                                        .symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),

                                decoration:
                                    BoxDecoration(
                                  color: Colors.red,
                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    5,
                                  ),
                                ),

                                child: Text(
                                  '${product.discountPercent}% OFF',

                                  style:
                                      const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                width: 6,
                              ),

                              Text(
                                '\$${product.price.toStringAsFixed(2)}',

                                style:
                                    const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                  decoration:
                                      TextDecoration
                                          .lineThrough,
                                ),
                              ),
                            ],
                          ),

                        Text(
                          '\$${(product.finalPrice * _quantity).toStringAsFixed(2)}',

                          style:
                              const TextStyle(
                            fontSize: 28,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const Divider(
                  height: 40,
                ),

                // =================================================
                // Product Detail
                // =================================================

                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isProductDetailExpanded =
                          !_isProductDetailExpanded;
                    });
                  },

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        'Product Detail',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      Icon(
                        _isProductDetailExpanded
                            ? Icons
                                .keyboard_arrow_down
                            : Icons
                                .keyboard_arrow_right,
                      ),
                    ],
                  ),
                ),

                AnimatedSize(
                  duration:
                      const Duration(
                    milliseconds: 300,
                  ),

                  curve: Curves.easeInOut,

                  child:
                      _isProductDetailExpanded
                          ? Padding(
                              padding:
                                  const EdgeInsets
                                      .only(
                                top: 10,
                              ),

                              child: Align(
                                alignment:
                                    Alignment
                                        .centerLeft,

                                child: Text(
                                  product.description,

                                  style:
                                      const TextStyle(
                                    color:
                                        Colors.grey,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(),
                ),

                const Divider(
                  height: 40,
                ),

                // =================================================
                // Nutritions
                // =================================================

                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isNutritionExpanded =
                          !_isNutritionExpanded;
                    });
                  },

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,

                    children: [

                      const Text(
                        'Nutritions',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      Icon(
                        _isNutritionExpanded
                            ? Icons
                                .keyboard_arrow_down
                            : Icons
                                .keyboard_arrow_right,
                      ),
                    ],
                  ),
                ),

                AnimatedSize(
                  duration:
                      const Duration(
                    milliseconds: 300,
                  ),

                  curve: Curves.easeInOut,

                  child:
                      _isNutritionExpanded
                          ? Padding(
                              padding:
                                  const EdgeInsets
                                      .only(
                                top: 10,
                              ),

                              child: Align(
                                alignment:
                                    Alignment
                                        .centerLeft,

                                child:
                                    _buildNutritionDetails(),
                              ),
                            )
                          : const SizedBox(),
                ),

                const Divider(
                  height: 40,
                ),

                // =================================================
                // Review
                // =================================================

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,

                  children: [

                    const Text(
                      'Review',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Row(
                      children: [

                        RatingBar.builder(
                          initialRating: rating,

                          minRating: 1,

                          allowHalfRating: true,

                          itemCount: 5,

                          itemSize: 22,

                          itemPadding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 1,
                          ),

                          itemBuilder:
                              (context, _) {
                            return const Icon(
                              Icons.star,
                              color:
                                  Colors.orange,
                            );
                          },

                          onRatingUpdate:
                              (value) {
                            setState(() {
                              rating = value;
                            });

                            // TODO:
                            // Send rating to API
                            debugPrint(
                              'New rating: $value',
                            );
                          },
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        Text(
                          rating.toStringAsFixed(
                            1,
                          ),

                          style:
                              const TextStyle(
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(
                          width: 4,
                        ),

                        Text(
                          '(${product.reviewCount} reviews)',

                          style:
                              const TextStyle(
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(
                          width: 8,
                        ),

                        const Icon(
                          Icons
                              .arrow_forward_ios,
                          size: 14,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(
                  height: 30,
                ),

                // =================================================
                // Add To Basket
                // =================================================

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green,
                    ),

                    onPressed:
                        product.stock <= 0
                            ? null
                            : () {
                                // TODO:
                                // Add product to cart
                              },

                    child: Text(
                      product.stock <= 0
                          ? 'Out of Stock'
                          : 'Add To Basket',

                      style:
                          const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}