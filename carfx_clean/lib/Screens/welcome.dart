import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'AccountManagement.dart';
import 'about.dart';
import 'customize_page.dart';
import 'login.dart';
import 'saved_customizations_page.dart';
import 'settings.dart';
import 'view_designs_page.dart';
import '../theme/theme_provider.dart';

class WelcomePage extends StatefulWidget {
  final String username;
  final String email;

  const WelcomePage({required this.username, required this.email, Key? key})
      : super(key: key);

  @override
  _WelcomePageState createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  final List<String> adImages = [
    'assets/ad1.jpeg',
    'assets/ad2.jpeg',
    'assets/ad3.jpeg',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
      _pageController.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          _onTabSelected(0);
          return false;
        }
        return await _showExitDialog(context);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: _currentIndex == 0
            ? AppBar(
                backgroundColor: const Color(0xFF01152e),
                elevation: 0,
                iconTheme: const IconThemeData(color: Colors.white),
                title: Center(child: Image.asset('assets/Designer.png', height: 40)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.account_circle, color: Color(0xFFFF6D5E)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AccountManagementPage(
                            username: widget.username,
                            email: widget.email,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              )
            : null,
        drawer: _currentIndex == 0 ? _buildDrawer() : null,
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildHomeContent(),
            SavedCustomizationsPage(username: widget.username),
            SettingsPage(username: widget.username, email: widget.email),
          ],
        ),
        bottomNavigationBar: _buildCustomNavBar(),
      ),
    );
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    return (await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Exit App"),
            content: const Text("Are you sure you want to exit the app?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Exit")),
            ],
          ),
        )) ??
        false;
  }

  Widget _buildDrawer() {
    final theme = Theme.of(context);
    final drawerColor = theme.drawerTheme.backgroundColor ?? theme.scaffoldBackgroundColor;

    return Drawer(
      backgroundColor: drawerColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color:Color(0xFF01152e)),
            currentAccountPicture: const CircleAvatar(
              backgroundImage: AssetImage("assets/Designer.jpeg"),
            ),
            accountName: Text(widget.username,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Sharetech')),
            accountEmail: Text(widget.email, style: const TextStyle(color: Colors.white70)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            child: Text('',
                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
          ),
          _buildDrawerItem(
            icon: Icons.settings,
            label: 'Settings',
            onTap: () => _onTabSelected(2),
          ),
          _buildDrawerItem(
            icon: Icons.info_outline,
            label: 'About',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage()));
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
          ),
          _buildDrawerItem(
            icon: Icons.logout,
            label: 'Logout',
            iconColor: Colors.redAccent,
            textColor: Colors.redAccent,
            onTap: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    Color? iconColor,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF012a4a),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? const Color(0xFFFF6D5E)),
        title: Text(
          label,
          style: TextStyle(
            color: textColor ?? Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCard(child: _buildCarouselSlider()),
          const SizedBox(height: 20),
          _buildCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildMainActionButton(),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildActionBox(
                      icon: Icons.save,
                      label: 'Saved',
                      onTap: () => _onTabSelected(1),
                    ),
                    _buildActionBox(
                      icon: Icons.design_services,
                      label: 'Designs',
                      onTap: () {
                        Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const ViewDesignsPage()));
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(12)}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildMainActionButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CustomizeCarPage(username: widget.username)));
      },
      child: Container(
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF555e64), Color(0xFF2f3941)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: ListTile(
            leading: const Icon(Icons.car_repair, size: 50, color: Color(0xFFFF6D5E)),
            title: const Text(
              'Customize Car',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionBox({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.38,
        height: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF555e64), Color(0xFF2f3941)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: const Color(0xFFFF6D5E)),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2f3941),
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage())),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.info_outline, color: Color(0xFFFF6D5E)),
            SizedBox(width: 10),
            Text('About Us',
                style: TextStyle(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(width: 5),
            Icon(Icons.arrow_forward, color: Color(0xFFFF6D5E)),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselSlider() {
    return CarouselSlider(
      options: CarouselOptions(
        height: 160,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.85,
      ),
      items: adImages.map((imagePath) {
        return Builder(
          builder: (_) => ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCustomNavBar() {
    List<IconData> icons = [Icons.home, Icons.save, Icons.settings];
    List<String> labels = ['Home', 'Saved', 'Settings'];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2f3941),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(3, (index) {
          final selected = _currentIndex == index;
          return GestureDetector(
            onTap: () => _onTabSelected(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icons[index],
                    color: selected ? const Color(0xFFFF6D5E) : Colors.white70),
                const SizedBox(height: 4),
                Text(
                  labels[index],
                  style: TextStyle(
                    color: selected ? const Color(0xFFFF6D5E) : Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
