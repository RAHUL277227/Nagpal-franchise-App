import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:nagpal_b2b_app/pages/CartScreen.dart';
import 'package:nagpal_b2b_app/pages/HomeScreen.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/NagpalFranchisePlatform.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/NewServicesScreen.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/OtherServicesPage.dart';

class Bottomnavbar extends StatefulWidget {
  const Bottomnavbar({super.key});

  @override
  State<Bottomnavbar> createState() => _ZeptoNavDemoState();
}

class _ZeptoNavDemoState extends State<Bottomnavbar> {
  int _selectedIndex = 0;
  int cartCount = 1; // Example cart count

  // Example pages
  final List<Widget> _pages = [
    HomeScreen(),
    NewServicesScreen(),
    OtherServicesPage(),
    NagpalRevenueDashboard(),
    CartScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex], // change body based on index

      bottomNavigationBar: Container(
        height: 60,
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 250, 242, 169),
          border: Border(
            top: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Zepto tab
             InkWell(
              onTap: () => _onItemTapped(0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.home,
                      color: _selectedIndex == 0 ? Colors.amber.shade800 : Colors.black87),
                  const SizedBox(height: 4),
                  Text(
                    "Home",
                    style: TextStyle(
                      fontSize: 12,
                      color: _selectedIndex == 0 ? Colors.amber.shade800 : Colors.black87,
                    ),
                  )
                ],
              ),
            ),
            // Categories tab
            InkWell(
              onTap: () => _onItemTapped(1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.grid_view_rounded,
                      color: _selectedIndex == 1 ? Colors.amber.shade800 : Colors.black87),
                  const SizedBox(height: 4),
                  Text(
                    "Categories",
                    style: TextStyle(
                      fontSize: 12,
                      color: _selectedIndex == 1 ? Colors.amber.shade800 : Colors.black87,
                    ),
                  )
                ],
              ),
            ),

            InkWell(
              onTap: () => _onItemTapped(2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.design_services_outlined,
                      color: _selectedIndex == 2 ? Colors.amber.shade800 : Colors.black87),
                  const SizedBox(height: 4),
                  Text(
                    "Other",
                    style: TextStyle(
                      fontSize: 12,
                      color: _selectedIndex == 2 ? Colors.amber.shade800 : Colors.black87,
                    ),
                  )
                ],
              ),
            ),

            InkWell(
              onTap: () => _onItemTapped(3),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_graph_sharp,
                          color: _selectedIndex == 3 ? Colors.amber.shade800 : Colors.black87),
                      const SizedBox(height: 4),
                      Text(
                        "performance",
                        style: TextStyle(
                          fontSize: 12,
                          color: _selectedIndex == 3 ? Colors.amber.shade800 : Colors.black87,
                        ),
                      )
                    ],
                  ),
                  
                ],
              ),
            ),

            // Cart tab with badge
            InkWell(
              onTap: () => _onItemTapped(4),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          color: _selectedIndex == 4 ? Colors.amber.shade800 : Colors.black87),
                      const SizedBox(height: 4),
                      Text(
                        "Cart",
                        style: TextStyle(
                          fontSize: 12,
                          color: _selectedIndex == 4 ? Colors.amber.shade800 : Colors.black87,
                        ),
                      )
                    ],
                  ),
                  
                ],
              ),
            ),

            
          ],
        ),
      ),
    );
  }
}
