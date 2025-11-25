import 'package:flutter/material.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/MarketingPlansAnimatedScreen.dart';
import 'package:nagpal_b2b_app/pages/SubPages/NewScreen/SideTabBarExample.dart';
import 'package:nagpal_b2b_app/widgets/ServicesReqPage.dart';

class NewServicesScreen extends StatefulWidget {
  const NewServicesScreen({super.key});

  @override
  State<NewServicesScreen> createState() => _NewServicesScreenState();
}

class _NewServicesScreenState extends State<NewServicesScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color.fromARGB(255, 252, 240, 136),
                Colors.grey.shade200,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0001, 1.0],
            ),
          ),
          child: Column(
            children: [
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
              Container(
                margin: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black,
                      offset: Offset(2.5, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: TabBar(
                  indicatorAnimation: TabIndicatorAnimation.elastic,
                  unselectedLabelColor: Colors.black,
                  labelStyle: TextStyle(color: Colors.amber.shade900),
                  indicatorColor: Colors.amber.shade900,
                  tabs: [
                    Tab(
                      icon: Image.asset("assets/images/icons/manpower.png"),
                      text: "ManPower",
                    ),
                    Tab(
                      icon: Image.asset("assets/images/icons/marketing.png"),
                      text: "Marketing",
                    ),
                    Tab(
                      icon: Image.asset("assets/images/icons/services.png"),
                      text: "Services",
                    ),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  children: [
                    SideTabBarExample(),
                    MarketingPlans3DScrollScreen(),
                    ServicesPart(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget Manpower() {
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.grey.shade200,
          Colors.white,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0001, 1.0],
      ),
    ),
  );
}


Widget Services() {
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.grey.shade200,
          Colors.white,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0001, 1.0],
      ),
    ),
  );
}
