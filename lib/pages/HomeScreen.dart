import 'dart:convert';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:nagpal_b2b_app/model/Category.dart';
import 'package:nagpal_b2b_app/pages/CartScreen.dart';
import 'package:nagpal_b2b_app/pages/ProfileScreen.dart';
import 'package:nagpal_b2b_app/pages/RoyaltyScreen.dart';
import 'package:nagpal_b2b_app/pages/SubPages/SearchPage.dart';
import 'package:nagpal_b2b_app/widgets/TabBarScreenHome.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  int selectedIndex = 0;
  List<CategoryModel> categories = [];
  bool isLoading = true;

  int totalQuantity = 0;
  int alertFlag = 0;
  String daysRemaining = "";

  @override
  void initState() {
    super.initState();
    _loadData(); // initial fetch
  }

  /// 👇 Register route observer to detect when this page is re-opened
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ModalRoute? route = ModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route as PageRoute);
    }
  }

  /// 👇 Called every time the page is re-opened
  @override
  void didPopNext() {
    _loadData(); // reload all data when returning to this page
  }

  /// 👇 Unsubscribe route observer
  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// 👇 Combine all API calls in one method
  Future<void> _loadData() async {
    setState(() => isLoading = true);
      await Future.wait([
      fetchCategories(),
      fetchCartCount(),
      fetchRoyaltyStatus(),
    ]);
    setState(() => isLoading = false);
  }

  Future<void> fetchCartCount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/add_to_cart_and_checkout/add_to_cart/cart_count/cart_count.php?user_id=$userId",
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse["status"] == "success") {
        setState(() {
          totalQuantity = jsonResponse["data"]["total_quantity"] ?? 0;
        });
      }
    }
  }

  Future<void> fetchRoyaltyStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString("user_id") ?? "1";
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/royalty/royalty_status/royalty_status.php?user_id=$userId",
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse["status"] == "success") {
        final data = jsonResponse["data"];
        setState(() {
          alertFlag = data["alert_flag"] ?? 0;
          daysRemaining = data["days_remaining"]?.toString() ?? "";
        });
      }
    }
  }

  Future<void> fetchCategories() async {
    final url = Uri.parse(
      "https://nagpalcholebhature.in/nagpals/franchise/Product/category/categories_show/categories_show.php",
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List jsonResponse = jsonDecode(response.body);
      setState(() {
        categories = jsonResponse
            .map((json) => CategoryModel.fromJson(json))
            .toList();
      });
    } else {
      debugPrint("HTTP Error: ${response.statusCode}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: categories.isNotEmpty ? categories.length : 1,
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color.fromARGB(255, 249, 236, 121),
                    Colors.grey.shade200,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          // ✅ AppBar
                          AppBar(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            centerTitle: true,
                            title: Image.asset(
                              "assets/images/logo.png",
                              fit: BoxFit.cover,
                              scale: 6,
                            ),
                          ),

                          // ✅ Header Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delivery_dining,
                                          size: 28,
                                          color: Colors.amber.shade900,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "Delivery",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontFamily: "Cera",
                                            color: Colors.amber.shade900,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(' - Agarwal Metro Heights'),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const RoyaltyScreen(),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: 65,
                                        height: 45,
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade100,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: Colors.amber,
                                            width: 1.5,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.amber,
                                              offset: Offset(1.5, 2),
                                              blurRadius: 0,
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Image.asset(
                                              "assets/images/roy.png",
                                              scale: 1.5,
                                              color: Colors.amber,
                                            ),
                                            const Text(
                                              "Royalty",
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontFamily: "Cera",
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const ProfileScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Iconsax.profile_circle,
                                      size: 38,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // in this section
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: CarouselSlider(
                              options: CarouselOptions(
                                height: 80,
                                autoPlay: true,
                                enlargeCenterPage: true,
                                viewportFraction: 0.9,
                                aspectRatio: 16 / 9,
                                autoPlayInterval: const Duration(seconds: 3),
                                autoPlayAnimationDuration: const Duration(
                                  milliseconds: 800,
                                ),
                                enableInfiniteScroll: true,
                              ),
                              items: List.generate(3, (index) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 0,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        image: const DecorationImage(
                                          image: AssetImage(
                                            "assets/images/banner.jpeg",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.2,
                                            ),
                                            blurRadius: 5,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              }),
                            ),
                          ),

                          // ✅ Royalty Alert Banner
                          if (alertFlag == 1)
                            Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.red,
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Pay your royalty dues. ${daysRemaining.isNotEmpty ? "$daysRemaining days remaining" : ""}",
                                      style: TextStyle(
                                        fontFamily: "Cera",
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red.shade900,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const RoyaltyScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade600,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        "Pay Now",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontFamily: "Cera",
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // ✅ Search Bar
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      showSearch(
                                        context: context,
                                        delegate: CustomSearchDelegate(),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.search,
                                            color: Colors.grey,
                                            size: 24,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Search for "Chole Gravy"',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 14,
                                              fontFamily: "Cera",
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 55,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 1,
                                    ),
                                  ),
                                  child: Image.asset("assets/images/out.png"),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✅ TabBar
                    SliverAppBar(
                      backgroundColor: const Color.fromARGB(255, 241, 234, 184),
                      elevation: 0,
                      pinned: true,
                      toolbarHeight: 0,
                      bottom: isLoading
                          ? const PreferredSize(
                              preferredSize: Size.fromHeight(50),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : TabBar(
                              isScrollable: true,
                              dividerColor: Colors.transparent,
                              labelColor: Colors.black,
                              unselectedLabelColor: Colors.black54,
                              indicatorColor: Colors.amber.shade800,
                              indicatorWeight: 3,
                              onTap: (value) {
                                setState(() => selectedIndex = value);
                              },
                              labelStyle: const TextStyle(
                                fontSize: 12,
                                fontFamily: "Cera",
                              ),
                              tabs: categories.map((cat) {
                                return Tab(
                                  text: cat.name,
                                  icon: Image.network(
                                    "https://nagpalcholebhature.in/nagpals/franchise/Product/category/category_insert/${cat.image}",
                                    scale: 8,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                              Icons.error,
                                              color: Colors.red,
                                            ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ],
                  body: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          children: categories.map((cat) {
                            return MyGravyScreen(
                              txt: "Welcome to ${cat.name}",
                              categoryId: cat.id.toString(),
                              onCartUpdated: fetchCartCount,
                            );
                          }).toList(),
                        ),
                ),
              ),
            ),

            // ✅ View Cart button
            if (totalQuantity > 0)
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CartScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.pink,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.shopping_cart, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              "View Cart",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "$totalQuantity item${totalQuantity > 1 ? 's' : ''}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// 👇 Add this globally in your main.dart file
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
