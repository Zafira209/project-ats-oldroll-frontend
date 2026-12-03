
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/api_service.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'order_screen.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState
    extends State<CustomerDashboardScreen> {
  static const cream = Color(0xFFF5EBDD);
  static const green = Color(0xFF203D30);
  static const sage = Color(0xFF849078);
  static const beige = Color(0xFFD9B98C);

  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: IndexedStack(
        index: selectedIndex,
        children: [
          const HomeScreen(),

          CartScreen(
            onExplore: () {
              setState(() {
                selectedIndex = 0;
              });
            },
          ),

          const OrderScreen(),

          profilePage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Color(0xFFE8DCCB),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: green,
          unselectedItemColor: sage,
          selectedLabelStyle: GoogleFonts.nunitoSans(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: GoogleFonts.nunitoSans(
            fontSize: 11,
          ),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // PROFILE PAGE
  Widget profilePage() {
    final nama = ApiService.nama ?? 'Customer';
    final email = ApiService.email ?? '-';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Profile',
              style: GoogleFonts.dancingScript(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Manage your Oldroll account',
              style: GoogleFonts.nunitoSans(
                fontSize: 13,
                color: sage,
              ),
            ),

            const SizedBox(height: 25),

            // PROFILE CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: beige,
                        width: 2,
                      ),
                    ),
                    child: const CircleAvatar(
                      radius: 43,
                      backgroundColor: cream,
                      child: Icon(
                        Icons.person,
                        color: green,
                        size: 48,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    nama,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunitoSans(
                      color: cream,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunitoSans(
                      color: beige,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.camera_alt_outlined,
                          color: beige,
                          size: 15,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'OLDROLL MEMBER',
                          style: GoogleFonts.nunitoSans(
                            color: beige,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ACCOUNT INFORMATION
            Text(
              'Account Information',
              style: GoogleFonts.nunitoSans(
                color: green,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _infoItem(
                    icon: Icons.person_outline,
                    title: 'Full Name',
                    value: nama,
                  ),

                  const Divider(
                    height: 25,
                    color: Color(0xFFEFE7DB),
                  ),

                  _infoItem(
                    icon: Icons.email_outlined,
                    title: 'Email Address',
                    value: email,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // MY ACCOUNT
            Text(
              'My Account',
              style: GoogleFonts.nunitoSans(
                color: green,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 13),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _menuItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'My Orders',
                    subtitle: 'View your order history',
                    onTap: () {
                      setState(() {
                        selectedIndex = 2;
                      });
                    },
                  ),

                  const Divider(
                    height: 1,
                    indent: 60,
                    endIndent: 15,
                    color: Color(0xFFEFE7DB),
                  ),

                  _menuItem(
                    icon: Icons.shopping_bag_outlined,
                    title: 'My Cart',
                    subtitle: 'Check your shopping cart',
                    onTap: () {
                      setState(() {
                        selectedIndex = 1;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // LOGOUT
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ApiService.logout();

                  if (!context.mounted) return;

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
                icon: const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                  size: 19,
                ),
                label: Text(
                  'Logout',
                  style: GoogleFonts.nunitoSans(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Color(0xFFE8CFCB),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            Center(
              child: Text(
                '© Oldroll Vintage Camera Store',
                style: GoogleFonts.nunitoSans(
                  color: sage,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACCOUNT INFORMATION ITEM
  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: green,
            size: 21,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.nunitoSans(
                  color: sage,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: GoogleFonts.nunitoSans(
                  color: green,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // MENU ITEM
  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        tileColor: Colors.white,
        splashColor: const Color(0xFFE8DCCB),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: green,
            size: 21,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.nunitoSans(
            color: green,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.nunitoSans(
            color: sage,
            fontSize: 11,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: sage,
        ),
        onTap: onTap,
      ),
    );
  }
}
