import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'data/telangana_data.dart';
import 'screens/photo_preview_page.dart';
import 'screens/safety_page.dart';
import 'screens/sign_in_screen.dart';
import 'screens/trip_planner_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const TelanganaExplorerApp());
}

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
      home: const Scaffold(
        body: SignInScreen(
          child: MainScreen(),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedTab = 0;
  String _selectedExploreCategory = 'All';

  Set<String> _favourites = {};
  String _displayName = 'Explorer';
  String? _syncError;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final results = await Future.wait([
        client.explorer.getProfile(),
        client.explorer.listFavourites(),
      ]);
      if (!mounted) return;
      final profile = results[0] as dynamic;
      final favList = results[1] as List<dynamic>;
      setState(() {
        _displayName = (profile.displayName as String?)?.isNotEmpty == true
            ? profile.displayName as String
            : 'Explorer';
        _favourites =
            favList.map((f) => f.placeName as String).toSet();
        _syncError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _syncError = 'Unable to sync data: $e');
    }
  }

  Future<bool> _toggleFavourite(String name, bool currentlyFavourite) async {
    try {
      if (currentlyFavourite) {
        await client.explorer.removeFavourite(name);
        if (mounted) {
          setState(() => _favourites = {..._favourites}..remove(name));
        }
        return false;
      } else {
        await client.explorer.addFavourite(name);
        if (mounted) {
          setState(() => _favourites = {..._favourites, name});
        }
        return true;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to update favourite: $e'),
            backgroundColor: surface,
          ),
        );
      }
      return currentlyFavourite;
    }
  }

  Future<void> _updateDisplayName(String newName) async {
    try {
      final updated = await client.explorer.updateDisplayName(newName);
      if (!mounted) return;
      setState(() => _displayName = updated.displayName);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile name updated successfully!'),
          backgroundColor: surface,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update name: $e'),
          backgroundColor: surface,
        ),
      );
    }
  }

  Future<void> _logout() async {
    try {
      await client.auth.signOutDevice();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: surface,
        ),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 78,
        maxWidth: 1024,
      );
      if (image == null || !mounted) return;

      final Uint8List bytes = await image.readAsBytes();
      if (!mounted) return;

      final rawMime = image.mimeType;
      final mimeType =
          (rawMime != null && rawMime.isNotEmpty) ? rawMime : 'image/jpeg';

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PhotoPreviewPage(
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
          backgroundColor: surface,
        ),
      );
    }
  }

  void _showImageOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: gold),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: gold),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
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
          body: SafetyPage(displayName: _displayName),
        ),
      ),
    );
  }

  void _openTripPlanner({String? initialDistrict}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TripPlannerPage(initialDistrict: initialDistrict),
      ),
    );
  }

  void _openPlace(ExplorerPlace place) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaceDetailsPage(
          place: place,
          isFavourite: _favourites.contains(place.name),
          onFavourite: (current) => _toggleFavourite(place.name, current),
          onOpenSafety: _openSafetyPage,
          onOpenTripPlanner: () =>
              _openTripPlanner(initialDistrict: place.district),
        ),
      ),
    );
  }

  void _openExploreCategory(String category) {
    setState(() {
      _selectedExploreCategory = category;
      _selectedTab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onExplore: () => _openExploreCategory('All'),
        onSelectCategory: _openExploreCategory,
        onOpenPlace: _openPlace,
        onTakePhoto: _showImageOptions,
        onOpenSafety: _openSafetyPage,
        onOpenTripPlanner: () => _openTripPlanner(),
        onLogout: _logout,
      ),
      ExplorePage(
        selectedCategory: _selectedExploreCategory,
        onCategoryChanged: (c) =>
            setState(() => _selectedExploreCategory = c),
        onOpenPlace: _openPlace,
      ),
      DistrictsPage(
        onOpenPlace: _openPlace,
        onOpenTripPlanner: (district) =>
            _openTripPlanner(initialDistrict: district),
      ),
      FavouritesPage(
        favourites: _favourites,
        onOpenPlace: _openPlace,
      ),
      ProfilePage(
        displayName: _displayName,
        favouritesCount: _favourites.length,
        onUpdateDisplayName: _updateDisplayName,
        onOpenSafety: _openSafetyPage,
        onLogout: _logout,
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          if (_syncError != null)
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
                          _syncError!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: _loadUserData,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(index: _selectedTab, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: const Color(0xFF10131A),
        indicatorColor: gold.withValues(alpha: 0.17),
        selectedIndex: _selectedTab,
        onDestinationSelected: (i) => setState(() => _selectedTab = i),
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
  }
}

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
                    tooltip: 'Search Destinations',
                    onPressed: onExplore,
                    icon: const Icon(Icons.search, color: gold),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.account_circle, color: gold),
                    color: surface,
                    onSelected: (value) {
                      if (value == 'logout') onLogout();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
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
                height: 370,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF292116),
                      Color(0xFF10131A),
                      background,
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
                      top: 18,
                      left: 0,
                      right: 0,
                      bottom: 120,
                      child: Center(
                        child: GestureDetector(
                          onTap: onTakePhoto,
                          child: Container(
                            height: 190,
                            width: 190,
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                              border: Border.all(color: gold, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 105,
                              color: gold,
                            ),
                          ),
                        ),
                      ),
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
                            'Explore 33 districts, heritage, safety & AI guides.',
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
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 10),
            sliver: SliverToBoxAdapter(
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
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(title: 'Popular Discoveries'),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => PlaceTile(
                  place: places[index],
                  onTap: () => onOpenPlace(places[index]),
                ),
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
  String _search = '';
  static const _categories = [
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
          place.name.toLowerCase().contains(_search.toLowerCase()) ||
          place.district.toLowerCase().contains(_search.toLowerCase());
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
              onChanged: (v) => setState(() => _search = v),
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
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _categories[index];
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
                    itemBuilder: (context, index) => PlaceTile(
                      place: filtered[index],
                      onTap: () => widget.onOpenPlace(filtered[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class DistrictsPage extends StatefulWidget {
  final ValueChanged<ExplorerPlace> onOpenPlace;
  final ValueChanged<String> onOpenTripPlanner;

  const DistrictsPage({
    super.key,
    required this.onOpenPlace,
    required this.onOpenTripPlanner,
  });

  @override
  State<DistrictsPage> createState() => _DistrictsPageState();
}

class _DistrictsPageState extends State<DistrictsPage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = districts
        .where((d) => d.toLowerCase().contains(_search.toLowerCase()))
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
              onChanged: (v) => setState(() => _search = v),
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
                            builder: (_) => DistrictDetailsPage(
                              district: district,
                              onOpenPlace: widget.onOpenPlace,
                              onOpenTripPlanner: () =>
                                  widget.onOpenTripPlanner(district),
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

class DistrictDetailsPage extends StatelessWidget {
  final String district;
  final ValueChanged<ExplorerPlace> onOpenPlace;
  final VoidCallback onOpenTripPlanner;

  const DistrictDetailsPage({
    super.key,
    required this.district,
    required this.onOpenPlace,
    required this.onOpenTripPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final districtPlaces =
        places.where((p) => p.district == district).toList();

    return Scaffold(
      appBar: AppBar(title: Text(district), backgroundColor: background),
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
              onPressed: onOpenTripPlanner,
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
    final saved = places.where((p) => favourites.contains(p.name)).toList();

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
                        Icon(Icons.favorite_border, color: gold, size: 55),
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
                    itemBuilder: (context, index) => PlaceTile(
                      place: saved[index],
                      onTap: () => onOpenPlace(saved[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class PlaceDetailsPage extends StatefulWidget {
  final ExplorerPlace place;
  final bool isFavourite;
  final Future<bool> Function(bool currentValue) onFavourite;
  final VoidCallback onOpenSafety;
  final VoidCallback onOpenTripPlanner;

  const PlaceDetailsPage({
    super.key,
    required this.place,
    required this.isFavourite,
    required this.onFavourite,
    required this.onOpenSafety,
    required this.onOpenTripPlanner,
  });

  @override
  State<PlaceDetailsPage> createState() => _PlaceDetailsPageState();
}

class _PlaceDetailsPageState extends State<PlaceDetailsPage> {
  late bool _isFavourite;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _isFavourite = widget.isFavourite;
  }

  Future<void> _toggleFavourite() async {
    if (_saving) return;
    final previous = _isFavourite;
    setState(() => _saving = true);

    final updated = await widget.onFavourite(previous);
    if (!mounted) return;
    setState(() {
      _isFavourite = updated;
      _saving = false;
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
            onPressed: _toggleFavourite,
            tooltip: 'Toggle favourite',
            icon: Icon(
              _isFavourite ? Icons.favorite : Icons.favorite_border,
              color: _isFavourite ? Colors.redAccent : gold,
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
                  colors: [Color(0xFF493719), Color(0xFF171923)],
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
                Text(place.district, style: const TextStyle(color: muted)),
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
                onPressed: () => launchExternalUri(
                  context,
                  Uri.https('www.google.com', '/maps/search/', {
                    'api': '1',
                    'query': '${place.name}, ${place.district}, Telangana',
                  }),
                  fallbackLabel: 'Google Maps',
                ),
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
                    onPressed: () => launchExternalUri(
                      context,
                      Uri.https('www.google.com', '/maps/search/', {
                        'api': '1',
                        'query':
                            'police station near ${place.name}, ${place.district}, Telangana',
                      }),
                      fallbackLabel: 'Google Maps',
                    ),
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
                    onPressed: () => launchExternalUri(
                      context,
                      Uri.https('www.google.com', '/maps/search/', {
                        'api': '1',
                        'query':
                            'hospital near ${place.name}, ${place.district}, Telangana',
                      }),
                      fallbackLabel: 'Google Maps',
                    ),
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
                    onPressed: widget.onOpenTripPlanner,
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
                    onPressed: widget.onOpenSafety,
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

class ProfilePage extends StatelessWidget {
  final String displayName;
  final int favouritesCount;
  final Future<void> Function(String newName) onUpdateDisplayName;
  final VoidCallback onOpenSafety;
  final Future<void> Function() onLogout;

  const ProfilePage({
    super.key,
    required this.displayName,
    required this.favouritesCount,
    required this.onUpdateDisplayName,
    required this.onOpenSafety,
    required this.onLogout,
  });

  Future<void> _editName(BuildContext context) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: displayName),
    );
    if (newName == null || newName.isEmpty) return;
    await onUpdateDisplayName(newName);
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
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
          trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 15),
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';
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
                initial,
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
          const Center(
            child: Text(
              'Powered by Serverpod Auth & PostgreSQL',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 25),
          InfoPanel(
            icon: Icons.favorite,
            title: 'Saved Places',
            value: '$favouritesCount places',
          ),
          const SizedBox(height: 15),
          const SectionTitle(title: 'Account Settings'),
          const SizedBox(height: 12),
          _tile(
            icon: Icons.edit,
            title: 'Edit Profile Name',
            subtitle: 'Change your display name',
            onTap: () => _editName(context),
          ),
          _tile(
            icon: Icons.shield,
            title: 'Women Safety & SOS',
            subtitle: 'Trusted contacts, 112 / 181 & SHE Teams',
            onTap: onOpenSafety,
          ),
          _tile(
            icon: Icons.info_outline,
            title: 'About Telangana Explorer',
            subtitle: 'Serverpod + Flutter AI Tourism Guide',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Telangana Explorer',
              applicationVersion: '2.0.0',
              applicationIcon: const Icon(
                Icons.travel_explore,
                color: gold,
                size: 35,
              ),
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onLogout,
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
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initialName;
  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: surface,
      title: const Text('Edit Profile Name'),
      content: TextField(
        controller: _controller,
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
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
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

class PlaceTile extends StatelessWidget {
  final ExplorerPlace place;
  final VoidCallback onTap;

  const PlaceTile({super.key, required this.place, required this.onTap});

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
          trailing: const Icon(Icons.arrow_forward_ios, size: 15, color: gold),
          onTap: onTap,
        ),
      ),
    );
  }
}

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
                Text(title, style: const TextStyle(color: muted)),
                const SizedBox(height: 3),
                Text(value, style: const TextStyle(color: lightGold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
