
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'ai_helper.dart';
import 'firebase_options.dart';
import 'safety_page.dart';
import 'trip_planner_page.dart';

// Optional runtime overrides passed via --dart-define (never hardcode secrets).
const String _appCheckDebugToken = String.fromEnvironment(
  'APP_CHECK_DEBUG_TOKEN',
);
const String _recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Use debug providers only in debug mode. In local Chrome debugging without
  // APP_CHECK_DEBUG_TOKEN, the Firebase JS SDK prints an auto-generated UUID
  // in the DevTools Console that must be registered in Firebase Console ->
  // App Check -> Apps -> Web app -> Manage debug tokens.
  final WebProvider? webProvider = kDebugMode
      ? WebDebugProvider(
          debugToken:
              _appCheckDebugToken.isEmpty ? null : _appCheckDebugToken,
        )
      : (_recaptchaSiteKey.isNotEmpty
          ? ReCaptchaV3Provider(_recaptchaSiteKey)
          : null);

  await FirebaseAppCheck.instance.activate(
    providerWeb: webProvider,
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestWithDeviceCheckFallbackProvider(),
  );

  runApp(const TelanganaExplorerApp());
}
// APP COLORS

const Color gold = Color(0xFFD6AD60);
const Color lightGold = Color(0xFFFFD98A);
const Color darkGold = Color(0xFF8D682C);
const Color background = Color(0xFF090B10);
const Color surface = Color(0xFF151922);
const Color muted = Color(0xFF9297A3);

// MAIN APP

class TelanganaExplorerApp extends StatelessWidget {
  const TelanganaExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Telangana Explorer',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: lightGold,
          surface: surface,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// AUTH GATE

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: gold),
            ),
          );
        }

        if (snapshot.hasData) {
          return const MainScreen();
        }

        return const LoginPage();
      },
    );
  }
}

// LOGIN PAGE

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool hidePassword = true;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: surface,
      ),
    );
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('Please enter email and password');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Login failed');
    } catch (e) {
      showMessage('Something went wrong: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.travel_explore,
                color: gold,
                size: 75,
              ),
              const SizedBox(height: 20),
              const Text(
                'TELANGANA EXPLORER',
                style: TextStyle(
                  color: gold,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 35),
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email, color: gold),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock, color: gold),
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: gold,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: Colors.black,
                  ),
                  child: loading
                      ? const CircularProgressIndicator(
                          color: Colors.black,
                        )
                      : const Text(
                          'LOGIN',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterPage(),
                    ),
                  );
                },
                child: const Text(
                  "Don't have an account? Register",
                  style: TextStyle(color: lightGold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// REGISTER PAGE

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool loading = false;
  bool hidePassword = true;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmController.text.isEmpty) {
      showMessage('Please fill all fields');
      return;
    }

    if (password != confirmController.text) {
      showMessage('Passwords do not match');
      return;
    }

    if (password.length < 6) {
      showMessage('Password must contain at least 6 characters');
      return;
    }

    setState(() => loading = true);

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user?.updateDisplayName(name);
      await credential.user?.reload();

      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Registration failed');
    } catch (e) {
      showMessage('Something went wrong: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const Icon(
              Icons.person_add_alt_1,
              color: gold,
              size: 65,
            ),
            const SizedBox(height: 25),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const Icon(Icons.person, color: gold),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email, color: gold),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock, color: gold),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: confirmController,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: const Icon(Icons.lock_outline, color: gold),
                suffixIcon: IconButton(
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: gold,
                  ),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.black,
                ),
                child: loading
                    ? const CircularProgressIndicator(
                        color: Colors.black,
                      )
                    : const Text(
                        'CREATE ACCOUNT',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PLACE MODEL

class ExplorerPlace {
  final String name;
  final String district;
  final String category;
  final String description;
  final String type;
  final IconData icon;

  const ExplorerPlace({
    required this.name,
    required this.district,
    required this.category,
    required this.description,
    required this.type,
    required this.icon,
  });
}

// DISTRICTS

const List<String> districts = [
  'Adilabad',
  'Bhadradri Kothagudem',
  'Hanumakonda',
  'Hyderabad',
  'Jagtial',
  'Jangaon',
  'Jayashankar Bhupalpally',
  'Jogulamba Gadwal',
  'Kamareddy',
  'Karimnagar',
  'Khammam',
  'Kumuram Bheem',
  'Mahabubabad',
  'Mahabubnagar',
  'Mancherial',
  'Medak',
  'Medchal-Malkajgiri',
  'Mulugu',
  'Nagarkurnool',
  'Nalgonda',
  'Narayanpet',
  'Nirmal',
  'Nizamabad',
  'Peddapalli',
  'Rajanna Sircilla',
  'Rangareddy',
  'Sangareddy',
  'Siddipet',
  'Suryapet',
  'Vikarabad',
  'Wanaparthy',
  'Warangal',
  'Yadadri Bhuvanagiri',
];

// PLACES DATA

const List<ExplorerPlace> places = [
  ExplorerPlace(
    name: 'Osmania University',
    district: 'Hyderabad',
    category: 'College',
    type: 'University',
    icon: Icons.school,
    description:
        'One of the historic universities in India, established in 1918. It is known for its academic heritage and iconic campus architecture.',
  ),
  ExplorerPlace(
    name: 'University of Hyderabad',
    district: 'Hyderabad',
    category: 'College',
    type: 'University',
    icon: Icons.school,
    description:
        'A major central university known for higher education, research and its scenic campus.',
  ),
  ExplorerPlace(
    name: 'Charminar',
    district: 'Hyderabad',
    category: 'Historical',
    type: 'Monument',
    icon: Icons.account_balance,
    description:
        'An iconic monument of Hyderabad and one of the most recognised landmarks of Telangana.',
  ),
  ExplorerPlace(
    name: 'Golconda Fort',
    district: 'Hyderabad',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A historic fort known for its impressive architecture, gateways and heritage.',
  ),
  ExplorerPlace(
    name: 'Salar Jung Museum',
    district: 'Hyderabad',
    category: 'Historical',
    type: 'Museum',
    icon: Icons.museum,
    description:
        'A famous museum housing art, sculptures, manuscripts and historical collections.',
  ),
  ExplorerPlace(
    name: 'Kakatiya University',
    district: 'Hanumakonda',
    category: 'College',
    type: 'University',
    icon: Icons.school,
    description:
        'A public university located in Hanumakonda, serving students through multiple academic disciplines.',
  ),
  ExplorerPlace(
    name: 'Thousand Pillar Temple',
    district: 'Hanumakonda',
    category: 'Historical',
    type: 'Temple',
    icon: Icons.temple_hindu,
    description:
        'A remarkable Kakatiya-era temple known for its intricate stone carvings and architecture.',
  ),
  ExplorerPlace(
    name: 'Warangal Fort',
    district: 'Warangal',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A major heritage site associated with the Kakatiya dynasty and its architectural legacy.',
  ),
  ExplorerPlace(
    name: 'Ramappa Temple',
    district: 'Mulugu',
    category: 'Historical',
    type: 'UNESCO Heritage',
    icon: Icons.temple_hindu,
    description:
        'A UNESCO World Heritage Site celebrated for its Kakatiya-era temple architecture.',
  ),
  ExplorerPlace(
    name: 'Medak Cathedral',
    district: 'Medak',
    category: 'Historical',
    type: 'Church',
    icon: Icons.account_balance,
    description:
        'A landmark church known for its impressive architecture and stained-glass windows.',
  ),
  ExplorerPlace(
    name: 'Bhadrachalam Temple',
    district: 'Bhadradri Kothagudem',
    category: 'Tourism',
    type: 'Temple',
    icon: Icons.temple_hindu,
    description:
        'A famous Sri Rama temple located on the banks of the Godavari River.',
  ),
  ExplorerPlace(
    name: 'Yadadri Temple',
    district: 'Yadadri Bhuvanagiri',
    category: 'Tourism',
    type: 'Temple',
    icon: Icons.temple_hindu,
    description:
        'A well-known Lakshmi Narasimha Swamy temple and an important pilgrimage destination.',
  ),
  ExplorerPlace(
    name: 'Bhongir Fort',
    district: 'Yadadri Bhuvanagiri',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A hilltop fort with a distinctive rocky landscape and historical significance.',
  ),
  ExplorerPlace(
    name: 'Alampur Temples',
    district: 'Jogulamba Gadwal',
    category: 'Historical',
    type: 'Temple Complex',
    icon: Icons.temple_hindu,
    description:
        'A group of historic temples associated with the Chalukya architectural tradition.',
  ),
  ExplorerPlace(
    name: 'Nagarjuna Sagar',
    district: 'Nalgonda',
    category: 'Tourism',
    type: 'Dam',
    icon: Icons.water,
    description:
        'A major dam and scenic destination on the Krishna River.',
  ),
  ExplorerPlace(
    name: 'Elgandal Fort',
    district: 'Karimnagar',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A historic fort near Karimnagar associated with different ruling dynasties.',
  ),
];

// MAIN SCREEN

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  String selectedExploreCategory = 'All';

  Stream<QuerySnapshot<Map<String, dynamic>>>? favouriteStream;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser!;

    favouriteStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favourites')
        .snapshots();
  }

  Future<bool> toggleFavourite(String name, bool currentlyFavourite) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return currentlyFavourite;

    final favouriteRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favourites')
        .doc(name);

    try {
      if (currentlyFavourite) {
        await favouriteRef.delete();
        return false;
      } else {
        await favouriteRef.set({
          'placeName': name,
          'savedAt': FieldValue.serverTimestamp(),
        });
        return true;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to update favourite: $e'),
          ),
        );
      }
      return currentlyFavourite;
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 90,
      );

      if (image == null || !mounted) return;

      final Uint8List bytes = await image.readAsBytes();

      if (!mounted) return;

      final rawMimeType = image.mimeType;
      final mimeType =
          (rawMimeType != null && rawMimeType.isNotEmpty)
              ? rawMimeType
              : 'image/jpeg';

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PhotoPreviewPage(
            imageBytes: bytes,
            mimeType: mimeType,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open image: $e'),
        ),
      );
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: gold),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo, color: gold),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void openPlace(ExplorerPlace place, Set<String> favourites) {
    final isFav = favourites.contains(place.name);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaceDetailsPage(
          place: place,
          isFavourite: isFav,
          onFavourite: (current) => toggleFavourite(place.name, current),
        ),
      ),
    );
  }

  void _openSafetyPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Safety & SOS'),
            backgroundColor: background,
          ),
          body: const SafetyPage(),
        ),
      ),
    );
  }

  void _openTripPlanner({String? initialDistrict}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TripPlannerPage(
          districts: districts,
          initialDistrict: initialDistrict,
        ),
      ),
    );
  }

  void _openExploreCategory(String category) {
    setState(() {
      selectedExploreCategory = category;
      selectedTab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: favouriteStream,
      builder: (context, snapshot) {
        final favourites = snapshot.data?.docs
                .map((doc) => doc.id)
                .toSet() ??
            <String>{};

        final pages = [
          HomePage(
            onExplore: () => _openExploreCategory('All'),
            onSelectCategory: _openExploreCategory,
            onOpenPlace: (place) => openPlace(place, favourites),
            onTakePhoto: _showImageOptions,
            onOpenSafety: _openSafetyPage,
            onOpenTripPlanner: () => _openTripPlanner(),
            onLogout: logout,
          ),
          ExplorePage(
            selectedCategory: selectedExploreCategory,
            onCategoryChanged: (category) {
              setState(() => selectedExploreCategory = category);
            },
            onOpenPlace: (place) => openPlace(place, favourites),
          ),
          DistrictsPage(
            onOpenPlace: (place) => openPlace(place, favourites),
          ),
          FavouritesPage(
            favourites: favourites,
            onOpenPlace: (place) => openPlace(place, favourites),
          ),
          ProfilePage(
            favouritesCount: favourites.length,
            onOpenSafety: _openSafetyPage,
            onLogout: logout,
          ),
        ];

        return Scaffold(
          body: Column(
            children: [
              if (snapshot.hasError)
                Material(
                  color: const Color(0xFF3B1E1E),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.amberAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Unable to sync saved places: ${snapshot.error}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: IndexedStack(
                  index: selectedTab,
                  children: pages,
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            height: 72,
            backgroundColor: const Color(0xFF10131A),
            indicatorColor: gold.withValues(alpha: 0.17),
            selectedIndex: selectedTab,
            onDestinationSelected: (index) {
              setState(() => selectedTab = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: gold),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore, color: gold),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map, color: gold),
                label: 'Districts',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite, color: gold),
                label: 'Saved',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: gold),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

// PROFILE PAGE

class ProfilePage extends StatefulWidget {
  final int favouritesCount;
  final VoidCallback onOpenSafety;
  final Future<void> Function() onLogout;

  const ProfilePage({
    super.key,
    required this.favouritesCount,
    required this.onOpenSafety,
    required this.onLogout,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool changingPassword = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: surface,
      ),
    );
  }

  Future<void> editName() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(
        initialName: currentUser?.displayName ?? '',
      ),
    );

    if (newName == null || newName.isEmpty) return;

    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
      await FirebaseAuth.instance.currentUser?.reload();

      if (!mounted) return;
      showMessage('Profile name updated successfully!');
    } on FirebaseAuthException catch (e) {
      if (mounted) showMessage(e.message ?? 'Unable to update name');
    } catch (e) {
      if (mounted) showMessage('Something went wrong: $e');
    }
  }

  Future<void> changePassword() async {
    final passwords = await showDialog<List<String>>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );

    if (passwords == null) return;

    final password = passwords[0];
    final confirm = passwords[1];

    if (password.isEmpty || confirm.isEmpty) {
      showMessage('Please fill both password fields');
      return;
    }

    if (password.length < 6) {
      showMessage('Password must contain at least 6 characters');
      return;
    }

    if (password != confirm) {
      showMessage('Passwords do not match');
      return;
    }

    setState(() => changingPassword = true);

    try {
      await FirebaseAuth.instance.currentUser?.updatePassword(password);

      if (!mounted) return;
      showMessage('Password updated successfully!');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'requires-recent-login') {
        showMessage(
          'Please logout and login again before changing your password.',
        );
      } else {
        showMessage(e.message ?? 'Unable to change password');
      }
    } catch (e) {
      if (mounted) showMessage('Something went wrong: $e');
    } finally {
      if (mounted) {
        setState(() => changingPassword = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, authSnapshot) {
        final currentUser = authSnapshot.data;
        final displayName =
            currentUser?.displayName?.isNotEmpty == true
                ? currentUser!.displayName!
                : 'Explorer';

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SectionTitle(title: 'My Profile'),
              const SizedBox(height: 25),
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFF302719),
                  child: Text(
                    displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: gold,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: lightGold,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Center(
                child: Text(
                  currentUser?.email ?? 'No email',
                  style: const TextStyle(color: muted),
                ),
              ),
              const SizedBox(height: 25),
              InfoPanel(
                icon: Icons.favorite,
                title: 'Saved Places',
                value: '${widget.favouritesCount} places',
              ),
              const SizedBox(height: 15),
              const SectionTitle(title: 'Account Settings'),
              const SizedBox(height: 12),
              _profileTile(
                icon: Icons.edit,
                title: 'Edit Profile Name',
                subtitle: 'Change your display name',
                onTap: editName,
              ),
              _profileTile(
                icon: Icons.lock,
                title: 'Change Password',
                subtitle: 'Update your account password',
                onTap: changingPassword ? null : changePassword,
              ),
              _profileTile(
                icon: Icons.shield,
                title: 'Women Safety & SOS',
                subtitle: 'Trusted contacts, 112 / 181 & SHE Teams',
                onTap: widget.onOpenSafety,
              ),
              _profileTile(
                icon: Icons.info_outline,
                title: 'About Telangana Explorer',
                subtitle: 'Discover Telangana with AI',
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Telangana Explorer',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(
                      Icons.travel_explore,
                      color: gold,
                      size: 35,
                    ),
                  );
                },
              ),
              const SizedBox(height: 25),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text('LOGOUT'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _profileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: gold.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: gold),
          title: Text(title),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: gold,
            size: 15,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: surface,
      title: const Text('Edit Profile Name'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Full Name',
          prefixIcon: Icon(Icons.person, color: gold),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: Colors.black,
          ),
          child: const Text('SAVE'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool hide = true;

  @override
  void dispose() {
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: surface,
      title: const Text('Change Password'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: passwordController,
            obscureText: hide,
            decoration: InputDecoration(
              labelText: 'New Password',
              prefixIcon: const Icon(Icons.lock, color: gold),
              suffixIcon: IconButton(
                icon: Icon(
                  hide ? Icons.visibility : Icons.visibility_off,
                  color: gold,
                ),
                onPressed: () => setState(() => hide = !hide),
              ),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: confirmController,
            obscureText: hide,
            decoration: const InputDecoration(
              labelText: 'Confirm New Password',
              prefixIcon: Icon(Icons.lock_outline, color: gold),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              [passwordController.text, confirmController.text],
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: Colors.black,
          ),
          child: const Text('UPDATE'),
        ),
      ],
    );
  }
}

// HOME PAGE

class HomePage extends StatelessWidget {
  final VoidCallback onExplore;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<ExplorerPlace> onOpenPlace;
  final VoidCallback onTakePhoto;
  final VoidCallback onOpenSafety;
  final VoidCallback onOpenTripPlanner;
  final VoidCallback onLogout;

  const HomePage({
    super.key,
    required this.onExplore,
    required this.onSelectCategory,
    required this.onOpenPlace,
    required this.onTakePhoto,
    required this.onOpenSafety,
    required this.onOpenTripPlanner,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  const Icon(Icons.travel_explore, color: gold, size: 29),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'TELANGANA EXPLORER',
                      style: TextStyle(
                        color: gold,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Women Safety & SOS',
                    onPressed: onOpenSafety,
                    icon: const Icon(Icons.shield, color: Colors.redAccent),
                  ),
                  IconButton(
                    tooltip: 'AI Photo Recognition',
                    onPressed: onTakePhoto,
                    icon: const Icon(Icons.camera_alt, color: gold),
                  ),
                  IconButton(
                    onPressed: onExplore,
                    icon: const Icon(Icons.search, color: gold),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.account_circle, color: gold),
                    color: surface,
                    onSelected: (value) {
                      if (value == 'logout') onLogout();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Text(
                          user?.email ?? 'User',
                          style: const TextStyle(color: lightGold),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            Icon(Icons.logout, color: gold),
                            SizedBox(width: 10),
                            Text('Logout'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverToBoxAdapter(
              child: Container(
                height: 390,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF292116),
                      Color(0xFF10131A),
                      Color(0xFF090B10),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: gold.withValues(alpha: 0.45)),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 15,
                      right: 15,
                      child: Icon(
                        Icons.auto_awesome,
                        color: gold.withValues(alpha: 0.5),
                        size: 35,
                      ),
                    ),
                    Positioned(
                      top: 15,
                      left: 0,
                      right: 0,
                      bottom: 110,
                      child: HumanoidGuide(onTap: onTakePhoto),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 22,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR AI EXPLORATION GUIDE',
                            style: TextStyle(
                              color: gold,
                              letterSpacing: 2,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Discover Telangana',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Explore colleges, heritage and hidden destinations.',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          const SizedBox(height: 15),
                          ElevatedButton.icon(
                            onPressed: onExplore,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: Colors.black,
                            ),
                            icon: const Icon(Icons.explore),
                            label: const Text('Start Exploring'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.shield,
                      iconColor: Colors.redAccent,
                      title: 'Safety & SOS',
                      subtitle: '112 • 181 • SHE Teams',
                      borderColor: Colors.redAccent.withValues(alpha: 0.45),
                      onTap: onOpenSafety,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.route,
                      iconColor: gold,
                      title: 'AI Trip Planner',
                      subtitle: 'Plan any district',
                      borderColor: gold.withValues(alpha: 0.35),
                      onTap: onOpenTripPlanner,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
            sliver: const SliverToBoxAdapter(
              child: SectionTitle(title: 'Explore Categories'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                CategoryTile(
                  title: 'Colleges',
                  subtitle: 'Universities & Institutes',
                  icon: Icons.school,
                  onTap: () => onSelectCategory('College'),
                ),
                CategoryTile(
                  title: 'Historical',
                  subtitle: 'Forts & Monuments',
                  icon: Icons.castle,
                  onTap: () => onSelectCategory('Historical'),
                ),
                CategoryTile(
                  title: 'Temples',
                  subtitle: 'Sacred destinations',
                  icon: Icons.temple_hindu,
                  onTap: () => onSelectCategory('Temples'),
                ),
                CategoryTile(
                  title: 'Tourism',
                  subtitle: 'Nature & attractions',
                  icon: Icons.landscape,
                  onTap: () => onSelectCategory('Tourism'),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: const SliverToBoxAdapter(
              child: SectionTitle(title: 'Popular Discoveries'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final place = places[index];

                  return PlaceTile(
                    place: place,
                    onTap: () => onOpenPlace(place),
                  );
                },
                childCount: 5,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 25)),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color borderColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: lightGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(color: muted, fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// HUMANOID GUIDE

class HumanoidGuide extends StatelessWidget {
  final VoidCallback onTap;

  const HumanoidGuide({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 220,
          width: 220,
          decoration: BoxDecoration(
            color: gold.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: gold, width: 2),
          ),
          child: const Icon(
            Icons.camera_alt_rounded,
            size: 130,
            color: gold,
          ),
        ),
      ),
    );
  }
}

// PHOTO PREVIEW PAGE WITH GEMINI AI

class PhotoPreviewPage extends StatefulWidget {
  final Uint8List imageBytes;
  final String mimeType;

  const PhotoPreviewPage({
    super.key,
    required this.imageBytes,
    this.mimeType = 'image/jpeg',
  });

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage> {
  bool isLoading = false;
  String statusMessage = 'Gemini AI is analyzing your image...';
  String? modelUsed;
  String? aiResult;
  Map<String, String> parsedSections = {};
  String? errorMessage;

  Map<String, String> _parseAiResponse(String text) {
    const keys = [
      'PLACE NAME',
      'DISTRICT',
      'CATEGORY',
      'CONFIDENCE',
      'VISUAL CLUES',
      'DESCRIPTION',
      'HISTORICAL IMPORTANCE',
      'TOURISM INFORMATION',
    ];

    final sections = <String, String>{};
    String? currentKey;
    final buffer = StringBuffer();

    void flush() {
      if (currentKey != null) {
        final value = buffer.toString().trim();
        if (value.isNotEmpty) {
          sections[currentKey] = value;
        }
      }
      buffer.clear();
    }

    for (final rawLine in text.split('\n')) {
      final line = rawLine.trim();
      final normalized = line.replaceAll('**', '');
      String? matchedKey;

      for (final key in keys) {
        if (normalized.toUpperCase().startsWith('$key:')) {
          matchedKey = key;
          break;
        }
      }

      if (matchedKey != null) {
        flush();
        currentKey = matchedKey;
        final colonIndex = normalized.indexOf(':');
        final remainder = normalized.substring(colonIndex + 1).trim();
        if (remainder.isNotEmpty) {
          buffer.writeln(remainder);
        }
      } else if (currentKey != null && line.isNotEmpty) {
        buffer.writeln(line);
      }
    }

    flush();
    return sections;
  }

  Future<void> identifyPlace() async {
    setState(() {
      isLoading = true;
      statusMessage = 'Analyzing with ${GeminiAiHelper.primaryModel}...';
      modelUsed = null;
      aiResult = null;
      parsedSections = {};
      errorMessage = null;
    });

    try {
      const prompt = '''
You are an AI tourism assistant specializing in Telangana, India.

Analyze the uploaded photograph carefully.

Try to identify the landmark, monument, temple, college,
fort, tourist destination or other place shown in the image.

Give your response using these exact section labels:

PLACE NAME:
DISTRICT:
CATEGORY:
CONFIDENCE:
VISUAL CLUES:
DESCRIPTION:
HISTORICAL IMPORTANCE:
TOURISM INFORMATION:

Guidelines:
- For CONFIDENCE, state High, Medium, or Low with a brief reason (and approximate percentage if reasonable).
- For VISUAL CLUES, list the specific architectural, natural, or signage features visible in the photo that support your identification.
- Do not invent a place name.
- Do not claim a location with certainty if you are unsure.
- If the image does not show a recognizable landmark, clearly say that the place could not be identified.
- If it may be outside Telangana, mention that.
- Give the response in simple English.
''';

      final safeMimeType =
          widget.mimeType.isNotEmpty ? widget.mimeType : 'image/jpeg';
      final imagePart = InlineDataPart(
        safeMimeType,
        widget.imageBytes,
      );

      final response = await GeminiAiHelper.generateWithFallback(
        [
          Content.multi([
            TextPart(prompt),
            imagePart,
          ]),
        ],
        onStatus: (status) {
          if (mounted) setState(() => statusMessage = status);
        },
      );

      if (!mounted) return;

      final text = response.text;
      setState(() {
        modelUsed = response.modelUsed;
        aiResult = text;
        parsedSections = _parseAiResponse(text);
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'AI analysis failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildResultSection(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gold.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: lightGold,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Place Recognition'),
        backgroundColor: background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(
                widget.imageBytes,
                height: 260,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Discover this Place',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gold,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Let AI analyze your photo and identify the destination.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 14),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : identifyPlace,
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  isLoading
                      ? 'Analyzing Image...'
                      : 'IDENTIFY PLACE WITH AI',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 22),
            if (isLoading)
              Column(
                children: [
                  const CircularProgressIndicator(color: gold),
                  const SizedBox(height: 12),
                  Text(
                    statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted),
                  ),
                ],
              ),
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            if (aiResult != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: gold.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: gold),
                        SizedBox(width: 10),
                        Text(
                          'AI Analysis Result',
                          style: TextStyle(
                            color: gold,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (modelUsed != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Analyzed with $modelUsed',
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                    const SizedBox(height: 15),
                    if (parsedSections.isNotEmpty) ...[
                      if (parsedSections['PLACE NAME'] != null)
                        _buildResultSection(
                          'PLACE NAME',
                          parsedSections['PLACE NAME']!,
                          Icons.place,
                        ),
                      if (parsedSections['DISTRICT'] != null)
                        _buildResultSection(
                          'DISTRICT',
                          parsedSections['DISTRICT']!,
                          Icons.location_city,
                        ),
                      if (parsedSections['CATEGORY'] != null)
                        _buildResultSection(
                          'CATEGORY',
                          parsedSections['CATEGORY']!,
                          Icons.category,
                        ),
                      if (parsedSections['CONFIDENCE'] != null)
                        _buildResultSection(
                          'CONFIDENCE',
                          parsedSections['CONFIDENCE']!,
                          Icons.verified_outlined,
                        ),
                      if (parsedSections['VISUAL CLUES'] != null)
                        _buildResultSection(
                          'VISUAL CLUES',
                          parsedSections['VISUAL CLUES']!,
                          Icons.visibility_outlined,
                        ),
                      if (parsedSections['DESCRIPTION'] != null)
                        _buildResultSection(
                          'DESCRIPTION',
                          parsedSections['DESCRIPTION']!,
                          Icons.description_outlined,
                        ),
                      if (parsedSections['HISTORICAL IMPORTANCE'] != null)
                        _buildResultSection(
                          'HISTORICAL IMPORTANCE',
                          parsedSections['HISTORICAL IMPORTANCE']!,
                          Icons.history_edu,
                        ),
                      if (parsedSections['TOURISM INFORMATION'] != null)
                        _buildResultSection(
                          'TOURISM INFORMATION',
                          parsedSections['TOURISM INFORMATION']!,
                          Icons.travel_explore,
                        ),
                    ] else
                      SelectableText(
                        aiResult!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.7,
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// EXPLORE PAGE

class ExplorePage extends StatefulWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<ExplorerPlace> onOpenPlace;

  const ExplorePage({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onOpenPlace,
  });

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String search = '';

  final categories = [
    'All',
    'College',
    'Historical',
    'Temples',
    'Tourism',
  ];

  @override
  Widget build(BuildContext context) {
    final category = widget.selectedCategory;
    final filtered = places.where((place) {
      final matchesSearch =
          place.name.toLowerCase().contains(search.toLowerCase()) ||
          place.district.toLowerCase().contains(search.toLowerCase());

      final matchesCategory = switch (category) {
        'All' => true,
        'Temples' => place.type.toLowerCase().contains('temple'),
        _ => place.category == category,
      };

      return matchesSearch && matchesCategory;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: SectionTitle(title: 'Explore Telangana'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: InputDecoration(
                hintText: 'Search colleges, forts, places...',
                prefixIcon: const Icon(Icons.search, color: gold),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 45,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = categories[index];
                final selected = category == item;

                return ChoiceChip(
                  label: Text(item),
                  selected: selected,
                  onSelected: (_) => widget.onCategoryChanged(item),
                  selectedColor: gold,
                  backgroundColor: surface,
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : lightGold,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No destinations found.',
                      style: TextStyle(color: muted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final place = filtered[index];

                      return PlaceTile(
                        place: place,
                        onTap: () => widget.onOpenPlace(place),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// DISTRICTS PAGE

class DistrictsPage extends StatefulWidget {
  final ValueChanged<ExplorerPlace> onOpenPlace;

  const DistrictsPage({super.key, required this.onOpenPlace});

  @override
  State<DistrictsPage> createState() => _DistrictsPageState();
}

class _DistrictsPageState extends State<DistrictsPage> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = districts
        .where((district) =>
            district.toLowerCase().contains(search.toLowerCase()))
        .toList();

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: SectionTitle(title: '33 Districts of Telangana'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: InputDecoration(
                hintText: 'Find your district...',
                prefixIcon: const Icon(Icons.search, color: gold),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final district = filtered[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: gold.withValues(alpha: 0.2)),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: const Icon(Icons.location_on, color: gold),
                      title: Text(district),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 15,
                        color: gold,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DistrictDetailsPage(
                              district: district,
                              onOpenPlace: widget.onOpenPlace,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// DISTRICT DETAILS PAGE

class DistrictDetailsPage extends StatelessWidget {
  final String district;
  final ValueChanged<ExplorerPlace> onOpenPlace;

  const DistrictDetailsPage({
    super.key,
    required this.district,
    required this.onOpenPlace,
  });

  @override
  Widget build(BuildContext context) {
    final districtPlaces =
        places.where((place) => place.district == district).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(district),
        backgroundColor: background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            district,
            style: const TextStyle(
              fontSize: 27,
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover colleges and heritage destinations.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TripPlannerPage(
                      districts: districts,
                      initialDistrict: district,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: Text('Plan $district Trip with AI'),
            ),
          ),
          const SizedBox(height: 20),
          if (districtPlaces.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'More destinations for this district will be added soon.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted),
                ),
              ),
            )
          else
            ...districtPlaces.map(
              (place) => PlaceTile(
                place: place,
                onTap: () => onOpenPlace(place),
              ),
            ),
        ],
      ),
    );
  }
}

// FAVOURITES PAGE

class FavouritesPage extends StatelessWidget {
  final Set<String> favourites;
  final ValueChanged<ExplorerPlace> onOpenPlace;

  const FavouritesPage({
    super.key,
    required this.favourites,
    required this.onOpenPlace,
  });

  @override
  Widget build(BuildContext context) {
    final saved = places
        .where((place) => favourites.contains(place.name))
        .toList();

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: SectionTitle(title: 'Your Saved Places'),
          ),
          Expanded(
            child: saved.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          color: gold,
                          size: 55,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No saved places yet',
                          style: TextStyle(color: muted),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Open a destination and tap the heart icon.',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: saved.length,
                    itemBuilder: (context, index) {
                      final place = saved[index];

                      return PlaceTile(
                        place: place,
                        onTap: () => onOpenPlace(place),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// PLACE DETAILS PAGE

class PlaceDetailsPage extends StatefulWidget {
  final ExplorerPlace place;
  final bool isFavourite;
  final Future<bool> Function(bool currentValue) onFavourite;

  const PlaceDetailsPage({
    super.key,
    required this.place,
    required this.isFavourite,
    required this.onFavourite,
  });

  @override
  State<PlaceDetailsPage> createState() => _PlaceDetailsPageState();
}

class _PlaceDetailsPageState extends State<PlaceDetailsPage> {
  late bool isFavourite;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    isFavourite = widget.isFavourite;
  }

  Future<void> toggleFavourite() async {
    if (saving) return;

    final previous = isFavourite;
    setState(() => saving = true);

    final updated = await widget.onFavourite(previous);
    if (!mounted) return;

    setState(() {
      isFavourite = updated;
      saving = false;
    });

    if (updated != previous) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated
                ? 'Added to your saved places!'
                : 'Removed from saved places!',
          ),
          duration: const Duration(seconds: 1),
          backgroundColor: surface,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Destination Details'),
        backgroundColor: background,
        actions: [
          IconButton(
            onPressed: toggleFavourite,
            tooltip: 'Add to favourites',
            icon: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              color: isFavourite ? Colors.redAccent : gold,
              size: 27,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF493719),
                    Color(0xFF171923),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: gold.withValues(alpha: 0.4)),
              ),
              child: Icon(place.icon, color: gold, size: 90),
            ),
            const SizedBox(height: 25),
            Text(
              place.category.toUpperCase(),
              style: const TextStyle(
                color: gold,
                letterSpacing: 2,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              place.name,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, color: gold, size: 18),
                const SizedBox(width: 6),
                Text(
                  place.district,
                  style: const TextStyle(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const SectionTitle(title: 'About this destination'),
            const SizedBox(height: 10),
            Text(
              place.description,
              style: const TextStyle(
                color: Color(0xFFC4C6CC),
                fontSize: 15,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 22),
            InfoPanel(
              icon: place.icon,
              title: 'Category',
              value: place.type,
            ),
            InfoPanel(
              icon: Icons.location_city,
              title: 'District',
              value: place.district,
            ),
            const SizedBox(height: 15),
            const SectionTitle(title: 'Directions & Essentials'),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  launchExternalUri(
                    context,
                    Uri.https('www.google.com', '/maps/search/', {
                      'api': '1',
                      'query': '${place.name}, ${place.district}, Telangana',
                    }),
                    fallbackLabel: 'Google Maps',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: const Icon(Icons.directions),
                label: const Text(
                  'Open in Google Maps',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      launchExternalUri(
                        context,
                        Uri.https('www.google.com', '/maps/search/', {
                          'api': '1',
                          'query':
                              'police station near ${place.name}, ${place.district}, Telangana',
                        }),
                        fallbackLabel: 'Google Maps',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: lightGold,
                      side: BorderSide(color: gold.withValues(alpha: 0.4)),
                    ),
                    icon: const Icon(Icons.local_police, size: 18),
                    label: const Text('Police'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      launchExternalUri(
                        context,
                        Uri.https('www.google.com', '/maps/search/', {
                          'api': '1',
                          'query':
                              'hospital near ${place.name}, ${place.district}, Telangana',
                        }),
                        fallbackLabel: 'Google Maps',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: lightGold,
                      side: BorderSide(color: gold.withValues(alpha: 0.4)),
                    ),
                    icon: const Icon(Icons.local_hospital, size: 18),
                    label: const Text('Hospitals'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TripPlannerPage(
                            districts: districts,
                            initialDistrict: place.district,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: lightGold,
                      side: BorderSide(color: gold.withValues(alpha: 0.4)),
                    ),
                    icon: const Icon(Icons.route, size: 18),
                    label: const Text('AI Plan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                              title: const Text('Safety & SOS'),
                              backgroundColor: background,
                            ),
                            body: const SafetyPage(),
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                    ),
                    icon: const Icon(Icons.shield, size: 18),
                    label: const Text('SOS Help'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// SECTION TITLE

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: lightGold,
        fontSize: 21,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// CATEGORY TILE

class CategoryTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const CategoryTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: gold, size: 29),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: lightGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// PLACE TILE

class PlaceTile extends StatelessWidget {
  final ExplorerPlace place;
  final VoidCallback onTap;

  const PlaceTile({
    super.key,
    required this.place,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.all(10),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF302719),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(place.icon, color: gold),
          ),
          title: Text(
            place.name,
            style: const TextStyle(
              color: lightGold,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            '${place.district} • ${place.type}',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 15,
            color: gold,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}

// INFORMATION PANEL

class InfoPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const InfoPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, color: gold),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: muted),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(color: lightGold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
