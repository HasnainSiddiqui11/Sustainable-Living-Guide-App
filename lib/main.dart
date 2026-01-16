import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_app/firebase_options.dart';
import 'screens/Home.dart';
import 'screens/carbon_tracker_page.dart';
import 'screens/waste_tracker_page.dart';
import 'screens/about_us.dart';
import 'screens/image_gallery.dart';
import 'screens/contact_us_page.dart';
import 'screens/eco_lifestyle.dart';
import 'screens/support.dart';
import 'screens/sustainable_living_page.dart';
import 'screens/login_page.dart';
import 'screens/signup_page.dart';
import 'screens/login/admin_login_page.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/manage_users.dart';
import 'screens/admin/settings.dart';
import 'screens/admin/addproduct.dart';
import 'screens/admin/show_product.dart';
import 'screens/user/uhome.dart';
import 'screens/user/user_dashboard.dart';
import 'screens/user/uabout_us.dart';
import 'screens/user/image_gallery.dart';
import 'screens/user/ucontact_us_page.dart';
import 'screens/user/user_forum.dart';
import 'screens/user/user_carbon_tracker.dart';
import 'screens/user/user_sustainable_living_page.dart';
import 'screens/user/user_waste_tracker.dart';
import 'screens/user/usereco_lifestyle.dart';
import 'screens/admin/admin_forum_posts.dart';
import 'screens/admin/admin_carbon_tracker.dart';
import 'screens/admin/admin_waste_tracker.dart';
import 'screens/admin/manage_challenges.dart';
import 'screens/admin/admincontact.dart';

// 👆 Import other pages only if you use named routes for them

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // 👇 This ensures your Home screen still loads first
      initialRoute: '/',
      routes: {
        '/': (context) => const Home(),
        '/carbon_tracker_page': (context) => const CarbonTrackerPage(),
        '/waste_tracker_page': (context) => const WasteTrackerPage(),
        '/eco_lifestyle': (context) => const EcoLifestylePage(),
        '/sustainable_living_page': (context) => const SustainableLivingPage(),
        '/support': (context) => const CommunityForumPage(),
        '/about': (context) => const AboutUs(),
        '/gallery': (context) => const ImageGalleryPage(),
        '/contact': (context) => const ContactUsPage(),
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),

        // ➕ Add these for user panel
        '/uhome': (context) => const HomeUser(),
        // '/user_dashboard': (context) => const UserDashboard(),
        '/uabout': (context) => const UAboutUsPage(),
        '/ugallery': (context) => const UImageGalleryPage(),
        '/ucontact': (context) => const UContactUsPage(),
        '/user_forum': (context) => const UserCommunityForumPage(),
        '/user_carbon_tracker': (context) => const UserCarbonTrackerPage(),
        '/user_waste_tracker': (context) => const UserWasteTrackerPage(),
        '/user_sustainable_living_page':
            (context) => const UserSustainableLivingPage(),
        '/usereco_lifestyle': (context) => const UserEcoLifestylePage(),

        // 👇 Add these for the admin panel
        '/admin_login': (context) => const AdminLoginPage(),
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/manage_users': (context) => const ManageUsersPage(),
        '/addproduct': (context) => const AddProductPage(),
        '/show_products': (context) => const ShowProductsPage(),
        '/admin_forum_posts': (context) => const AdminForumPostsPage(),
        '/admin_carbon_tracker': (context) => const AdminCarbonTrackerPage(),
        '/admin_waste_tracker': (context) => const AdminWasteTrackerPage(),
        '/manage_challenges': (context) => const AdminSustainableLivingPage(),
        '/admincontact': (context) => const AdminContactMessagesPage(),


        // '/reports': (context) => const ReportsPage(),
        // '/settings': (context) => const SettingsPage(),
        // const SettingsPage(), // Reuse or separate file if needed
      },
    );
  }
}
