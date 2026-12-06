import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import 'models/models.dart';
import 'services/demo_data_service.dart';
import 'services/matching_service.dart';
import 'services/auth_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }
  runApp(PhoenixApp(firebaseReady: firebaseReady));
}

class AppState extends ChangeNotifier {
  bool demoMode;
  bool loggedIn = false;
  String userType = 'Waste Generator';
  String name = 'Aarav Sharma';
  String email = 'demo@phoenix.local';
  final AuthService auth = AuthService();
  final savedListings = <String>{};
  final userListings = <WasteListing>[];

  AppState(this.demoMode);

  void login({required String type, required String name}) {
    loggedIn = true;
    userType = type;
    this.name = name;
    notifyListeners();
  }

  Future<void> logout() async {
    await auth.signOut();
    loggedIn = false;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    final result = await auth.signIn(email, password);
    if (result?.user != null) {
      this.email = result!.user!.email ?? email;
      final profile = await auth.loadProfile(result.user!.uid);
      name =
          (profile?['name'] as String?) ??
          result.user!.displayName ??
          email.split('@').first;
      userType = (profile?['role'] as String?) ?? 'Waste Generator';
      loggedIn = true;
    } else {
      this.email = email;
      login(type: 'Waste Generator', name: email.split('@').first);
    }
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
    required String organization,
    required String location,
  }) async {
    final result = await auth.register(
      name: name,
      email: email,
      password: password,
      role: role,
      organization: organization,
      location: location,
    );
    this.name = name;
    this.email = result?.user?.email ?? email;
    userType = role;
    loggedIn = true;
    notifyListeners();
  }

  void updateName(String value) {
    name = value;
    notifyListeners();
  }

  void toggleSaved(String id) {
    savedListings.contains(id)
        ? savedListings.remove(id)
        : savedListings.add(id);
    notifyListeners();
  }

  void addListing(WasteListing listing) {
    userListings.insert(0, listing);
    notifyListeners();
  }
}

class TransformationsPage extends StatelessWidget {
  const TransformationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final transformations = [
      (
        'Coir Fibre',
        'Mechanical extraction produces durable natural fibre.',
        ['Coir manufacturers', 'Mattress makers'],
        ['Fibre extraction', 'Cleaning', 'Drying'],
        'Strong established application',
      ),
      (
        'Growing Media',
        'Processed coco fibre can support soil-free cultivation.',
        ['Nurseries', 'Greenhouse growers'],
        ['Composting', 'Sieving', 'Buffering'],
        'Suitability varies with salt and dust levels',
      ),
      (
        'Fibre Products',
        'Coconut fibre can be formed into mats, brushes and composites.',
        ['Product manufacturers', 'Composite processors'],
        ['Carding', 'Forming', 'Binding'],
        'Potential application; process trial needed',
      ),
      (
        'Other Possible Uses',
        'Husks may be evaluated for activated carbon or bioenergy.',
        ['Bioenergy plants', 'Carbon processors'],
        ['Size reduction', 'Drying', 'Thermal processing'],
        'Requires feedstock and process validation',
      ),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DISCOVER WHAT YOUR WASTE CAN BECOME',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Coconut Husk · Potential opportunities, not guaranteed commercial suitability',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth < 700
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 32) / 3;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final item in transformations)
                    SizedBox(
                      width: cardWidth,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5EE),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome,
                                  color: AppTheme.emerald,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                item.$1,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.$2,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Potential industries',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              for (final industry in item.$3)
                                Text(
                                  '• $industry',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              const SizedBox(height: 10),
                              const Text(
                                'Processing',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              for (final process in item.$4)
                                Text(
                                  '• $process',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              const SizedBox(height: 12),
                              Text(
                                item.$5,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.emerald,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () => context.go('/matching'),
                                child: const Text('Explore industries'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class MatchingPage extends StatelessWidget {
  const MatchingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final matches = MatchingService().match(DemoDataService.listings.first);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Matches for Coconut Husk',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const Text(
            '500 kg · Thrissur, Kerala · Clean and dry',
            style: TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 16),
          for (final match in matches)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _matchChildren(context, match),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _matchChildren(BuildContext context, MatchResult match) => [
    Row(
      children: [
        CircleAvatar(child: Text(match.buyer.companyName.substring(0, 1))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                match.buyer.companyName,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                '${match.buyer.requiredMaterial} · ${match.buyer.requiredQuantity.toStringAsFixed(0)} kg',
                style: const TextStyle(color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ],
    ),
    const SizedBox(height: 10),
    Text(match.buyer.location, style: const TextStyle(fontSize: 13)),
    const SizedBox(height: 8),
    Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final reason in match.reasons)
          Chip(label: Text(reason, style: const TextStyle(fontSize: 11))),
      ],
    ),
    const SizedBox(height: 8),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${match.score}/100 compatibility',
          style: const TextStyle(
            color: AppTheme.emerald,
            fontWeight: FontWeight.w800,
          ),
        ),
        ElevatedButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Material request prepared for ${match.buyer.companyName}',
              ),
            ),
          ),
          child: const Text('Request Material'),
        ),
      ],
    ),
  ];
}

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key});
  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  String query = '';
  String category = 'All';
  String location = 'All';
  @override
  Widget build(BuildContext context) {
    var listings = DemoDataService.listings
        .where(
          (l) => l.materialName.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    if (category != 'All') {
      listings = listings.where((l) => l.category == category).toList();
    }
    if (location != 'All') {
      listings = listings.where((l) => l.location.contains(location)).toList();
    }
    final categories = [
      'All',
      ...DemoDataService.listings.map((l) => l.category).toSet(),
    ];
    final locations = [
      'All',
      ...DemoDataService.listings
          .map((l) => l.location.split(',').last.trim())
          .toSet(),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search waste materials',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in categories)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => category = v!),
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  initialValue: location,
                  decoration: const InputDecoration(labelText: 'Location'),
                  items: [
                    for (final l in locations)
                      DropdownMenuItem(value: l, child: Text(l)),
                  ],
                  onChanged: (v) => setState(() => location = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (_, c) {
              final columns = c.maxWidth < 650
                  ? 1
                  : c.maxWidth < 1050
                  ? 2
                  : 3;
              final cardWidth = (c.maxWidth - (columns - 1) * 16) / columns;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final listing in listings)
                    SizedBox(
                      width: cardWidth,
                      child: _WasteCard(listing: listing),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WasteCard extends StatelessWidget {
  final WasteListing listing;
  const _WasteCard({required this.listing});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final saved = state.savedListings.contains(listing.listingId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE8F5EE),
                  child: Icon(Icons.eco_outlined, color: AppTheme.emerald),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => state.toggleSaved(listing.listingId),
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_outline,
                    color: AppTheme.emerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              listing.materialName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              listing.category,
              style: const TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text(
              '${listing.quantity.toStringAsFixed(0)} ${listing.unit}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              listing.location,
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Request prepared for ${listing.materialName}',
                        ),
                      ),
                    ),
                    child: const Text('Request'),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    listing.condition,
                    style: const TextStyle(fontSize: 10),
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

class PhoenixApp extends StatelessWidget {
  final bool firebaseReady;
  const PhoenixApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    final appState = AppState(!firebaseReady);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const LandingPage()),
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
        GoRoute(
          path: '/dashboard',
          builder: (_, state) => AppShell(initialPage: 'Dashboard'),
        ),
        GoRoute(
          path: '/scanner',
          builder: (_, _) => AppShell(initialPage: 'AI Waste Scanner'),
        ),
        GoRoute(
          path: '/transformations',
          builder: (_, _) => AppShell(initialPage: 'Transformations'),
        ),
        GoRoute(
          path: '/matching',
          builder: (_, _) => AppShell(initialPage: 'Smart Matching'),
        ),
        GoRoute(
          path: '/marketplace',
          builder: (_, _) => AppShell(initialPage: 'Marketplace'),
        ),
        GoRoute(
          path: '/listings',
          builder: (_, _) => AppShell(initialPage: 'My Listings'),
        ),
        GoRoute(
          path: '/transactions',
          builder: (_, _) => AppShell(initialPage: 'Transactions'),
        ),
        GoRoute(
          path: '/logistics',
          builder: (_, _) => AppShell(initialPage: 'Smart Logistics'),
        ),
        GoRoute(
          path: '/impact',
          builder: (_, _) => AppShell(initialPage: 'Environmental Impact'),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, _) => AppShell(initialPage: 'Profile'),
        ),
        GoRoute(
          path: '/rural',
          builder: (_, _) => AppShell(initialPage: 'Rural Opportunities'),
        ),
      ],
    );

    return ChangeNotifierProvider.value(
      value: appState,
      child: MaterialApp.router(
        title: 'PHOENIX',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        routerConfig: router,
      ),
    );
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 1000;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: narrow ? 20 : 70,
                vertical: 18,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const PhoenixLogo(),
                      const Spacer(),
                      if (!narrow) ...[
                        TextButton(
                          onPressed: () {},
                          child: const Text('The Problem'),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('How it Works'),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('Impact'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => context.go('/login'),
                          child: const Text('Sign in'),
                        ),
                      ],
                      ElevatedButton(
                        onPressed: () => context.go('/register'),
                        child: const Text('Get Started'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 70),
                  _Hero(narrow: narrow),
                  const SizedBox(height: 70),
                  const _ProblemSolution(),
                  const SizedBox(height: 60),
                  const _HowItWorks(),
                  const SizedBox(height: 60),
                  const _ImpactSection(),
                  const SizedBox(height: 60),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.forest, Color(0xFF1A593A)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Turn waste into opportunity.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.go('/register'),
                          child: const Text('Build a circular future'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PhoenixLogo extends StatelessWidget {
  final bool compact;
  const PhoenixLogo({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppTheme.emerald,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.local_fire_department_outlined,
            color: Colors.white,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          const Text(
            'PHOENIX',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
          ),
        ],
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  final bool narrow;
  const _Hero({required this.narrow});
  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFE9F6EE),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'AI-POWERED CIRCULAR ECONOMY',
            style: TextStyle(
              color: AppTheme.emerald,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'One Industry\'s Waste.',
          style: TextStyle(
            fontSize: 54,
            height: 1.05,
            fontWeight: FontWeight.w800,
            color: AppTheme.forest,
          ),
        ),
        const Text(
          'Another Industry\'s Treasure.',
          style: TextStyle(
            fontSize: 54,
            height: 1.08,
            fontWeight: FontWeight.w800,
            color: AppTheme.emerald,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Discover the hidden value in industrial waste through artificial intelligence. Connect resources, industries and opportunities to create a sustainable future.',
          style: TextStyle(fontSize: 17, color: AppTheme.muted, height: 1.7),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: () => context.go('/register'),
              child: const Text('Get Started'),
            ),
            OutlinedButton(
              onPressed: () => context.go('/marketplace'),
              child: const Text('Explore Marketplace'),
            ),
            TextButton(
              onPressed: () => context.go('/dashboard'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_circle_outline),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Discover How It Works',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
    final visual = Container(
      height: narrow ? 280 : 410,
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          colors: [Color(0xFFDDF4E5), AppTheme.background],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: const Center(child: _WasteFlowVisual()),
    );
    return narrow
        ? Column(children: [text, const SizedBox(height: 30), visual])
        : Row(
            children: [
              Expanded(flex: 6, child: text),
              const SizedBox(width: 50),
              Expanded(flex: 5, child: visual),
            ],
          );
  }
}

class _WasteFlowVisual extends StatelessWidget {
  const _WasteFlowVisual();
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.emerald, width: 2),
          ),
        ),
        Container(
          width: 220,
          height: 220,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFE5F5EC),
          ),
        ),
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.recycling, size: 72, color: AppTheme.emerald),
            SizedBox(height: 8),
            Text(
              'Waste Intelligence',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const Positioned(
          top: 30,
          left: 35,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.agriculture, color: AppTheme.emerald),
          ),
        ),
        const Positioned(
          bottom: 35,
          right: 30,
          child: CircleAvatar(
            backgroundColor: AppTheme.forest,
            child: Icon(Icons.factory, color: Colors.white),
          ),
        ),
        const Positioned(
          top: 55,
          right: 25,
          child: CircleAvatar(
            backgroundColor: AppTheme.lime,
            child: Icon(Icons.science, color: AppTheme.forest),
          ),
        ),
      ],
    );
  }
}

class _ProblemSolution extends StatelessWidget {
  const _ProblemSolution();
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth < 760
          ? const Column(
              children: [
                _InfoCard(
                  title: 'The Problem',
                  icon: Icons.warning_amber_rounded,
                  text:
                      'Industrial waste is often handled as a disposal cost rather than a recoverable resource.',
                ),
                SizedBox(height: 16),
                _InfoCard(
                  title: 'Our Solution',
                  icon: Icons.auto_awesome,
                  text:
                      'PHOENIX uses AI to identify materials, discover applications and match industries.',
                ),
              ],
            )
          : const Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    title: 'The Problem',
                    icon: Icons.warning_amber_rounded,
                    text:
                        'Industrial waste is often handled as a disposal cost rather than a recoverable resource.',
                  ),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: _InfoCard(
                    title: 'Our Solution',
                    icon: Icons.auto_awesome,
                    text:
                        'PHOENIX uses AI to identify materials, discover applications and match industries.',
                  ),
                ),
              ],
            ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String text;
  const _InfoCard({
    required this.title,
    required this.icon,
    required this.text,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.emerald, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(color: AppTheme.muted, height: 1.6),
          ),
        ],
      ),
    ),
  );
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();
  @override
  Widget build(BuildContext context) {
    final steps = [
      ('1', 'Scan', 'Upload waste imagery'),
      ('2', 'Discover', 'Explore transformations'),
      ('3', 'Match', 'Find compatible buyers'),
      ('4', 'Exchange', 'Coordinate and measure'),
    ];
    return Column(
      children: [
        const Text(
          'How PHOENIX Works',
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth < 700
                ? constraints.maxWidth
                : constraints.maxWidth / 4 - 16;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final step in steps)
                  SizedBox(
                    width: width,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(child: Text(step.$1)),
                            const SizedBox(height: 16),
                            Text(
                              step.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              step.$3,
                              style: const TextStyle(color: AppTheme.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ImpactSection extends StatelessWidget {
  const _ImpactSection();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Text(
        'Environmental impact that stays measurable',
        style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        children: const [
          _MetricTile('1,840 t', 'Waste diverted'),
          _MetricTile('1,210 t', 'Virgin material displaced'),
          _MetricTile('2,260 t', 'CO2e avoided'),
        ],
      ),
    ],
  );
}

class _MetricTile extends StatelessWidget {
  final String value;
  final String label;
  const _MetricTile(this.value, this.label);
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppTheme.emerald,
              ),
            ),
            Text(label, style: const TextStyle(color: AppTheme.muted)),
          ],
        ),
      ),
    ),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PhoenixLogo(),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome back',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sign in to your PHOENIX workspace.',
                        style: TextStyle(color: AppTheme.muted),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: password,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        validator: (v) => v == null || v.length < 6
                            ? 'Minimum 6 characters'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          child: const Text('Forgot password?'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Sign in'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => context.go('/register'),
                        child: const Text('New to PHOENIX? Create an account'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    try {
      await context.read<AppState>().signIn(
        email: email.text,
        password: password.text,
      );
      if (mounted) context.go('/dashboard');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Sign in failed: $error')));
    }
  }

  void _forgotPassword() {
    if (email.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter your email first')));
      return;
    }
    _sendReset();
  }

  Future<void> _sendReset() async {
    try {
      await context.read<AppState>().auth.sendPasswordReset(email.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent.')),
        );
      }
    } on StateError {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Demo mode: password reset is available after Firebase setup.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send reset email: $error')),
        );
      }
    }
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final company = TextEditingController();
  final location = TextEditingController();
  String userType = 'Waste Generator';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PhoenixLogo(),
                      const SizedBox(height: 20),
                      const Text(
                        'Create your account',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<String>(
                        initialValue: userType,
                        decoration: const InputDecoration(
                          labelText: 'User type',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Waste Generator',
                            child: Text('Waste Generator'),
                          ),
                          DropdownMenuItem(
                            value: 'Waste Buyer',
                            child: Text('Waste Buyer'),
                          ),
                          DropdownMenuItem(
                            value: 'Processor / Recycler',
                            child: Text('Processor / Recycler'),
                          ),
                        ],
                        onChanged: (v) => setState(() => userType = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                        validator: (v) => v == null || v.trim().length < 2
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: email,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Enter a valid email'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: password,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        validator: (v) => v == null || v.length < 6
                            ? 'Minimum 6 characters'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: company,
                        decoration: const InputDecoration(
                          labelText: 'Company name',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Enter a company name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: location,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Enter a location'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Create account'),
                      ),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('Already have an account? Sign in'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    try {
      await context.read<AppState>().register(
        name: name.text,
        email: email.text,
        password: password.text,
        role: userType,
        organization: company.text,
        location: location.text,
      );
      if (mounted) context.go('/dashboard');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account creation failed: $error')),
      );
    }
  }
}

class AppShell extends StatefulWidget {
  final String initialPage;
  const AppShell({super.key, required this.initialPage});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late String page;
  @override
  void initState() {
    super.initState();
    page = widget.initialPage;
  }

  final routes = const {
    'Dashboard': '/dashboard',
    'AI Waste Scanner': '/scanner',
    'Transformations': '/transformations',
    'Smart Matching': '/matching',
    'Marketplace': '/marketplace',
    'My Listings': '/listings',
    'Transactions': '/transactions',
    'Smart Logistics': '/logistics',
    'Environmental Impact': '/impact',
    'Rural Opportunities': '/rural',
    'Profile': '/profile',
  };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final body = DashboardPageContent(page: page);
    final state = context.watch<AppState>();
    final drawer = Drawer(
      backgroundColor: AppTheme.forest,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  PhoenixLogo(),
                  SizedBox(width: 8),
                  Text(
                    'PHOENIX',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (final item in routes.keys)
                    _NavItem(
                      title: item,
                      icon: _navIcon(item),
                      selected: page == item,
                      onTap: () {
                        setState(() => page = item);
                        context.go(routes[item]!);
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.white70),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  state.logout();
                  context.go('/');
                },
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      drawer: wide ? null : drawer,
      body: Row(
        children: [
          if (wide) SizedBox(width: 250, child: drawer),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE8EEE9)),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (!wide)
                        Builder(
                          builder: (context) => IconButton(
                            onPressed: () => Scaffold.of(context).openDrawer(),
                            icon: const Icon(Icons.menu),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          page,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7D8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'DEMO MODE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF8A6910),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        child: Text(
                          state.name.isEmpty ? 'U' : state.name.substring(0, 1),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _navIcon(String title) => switch (title) {
    'Dashboard' => Icons.grid_view_rounded,
    'AI Waste Scanner' => Icons.document_scanner_outlined,
    'Transformations' => Icons.auto_awesome_outlined,
    'Smart Matching' => Icons.hub_outlined,
    'Marketplace' => Icons.storefront_outlined,
    'My Listings' => Icons.inventory_2_outlined,
    'Transactions' => Icons.swap_horiz,
    'Smart Logistics' => Icons.local_shipping_outlined,
    'Environmental Impact' => Icons.eco_outlined,
    'Rural Opportunities' => Icons.agriculture_outlined,
    _ => Icons.person_outline,
  };
}

class _NavItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 3),
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: selected ? const Color(0xFF163B2A) : null,
      leading: Icon(
        icon,
        color: selected ? AppTheme.lime : Colors.white70,
        size: 21,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? Colors.white : Colors.white70,
          fontSize: 13,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      onTap: onTap,
    ),
  );
}

class DashboardPageContent extends StatelessWidget {
  final String page;
  const DashboardPageContent({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return switch (page) {
      'AI Waste Scanner' => const ScannerPage(),
      'Transformations' => const TransformationsPage(),
      'Smart Matching' => const MatchingPage(),
      'Marketplace' => const MarketplacePage(),
      'My Listings' => const ListingsPage(),
      'Transactions' => const TransactionsPage(),
      'Smart Logistics' => const LogisticsPage(),
      'Environmental Impact' => const ImpactPage(),
      'Rural Opportunities' => const RuralOpportunityPage(),
      'Profile' => const ProfilePage(),
      _ => const DashboardPage(),
    };
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                title: 'Waste Listed',
                value: '10',
                icon: Icons.inventory_2_outlined,
                trend: '+3 demo listings',
              ),
              _StatCard(
                title: 'Waste Recovered',
                value: '2,250 kg',
                icon: Icons.recycling,
                trend: 'Completed transactions',
              ),
              _StatCard(
                title: 'Potential Buyers',
                value: '8',
                icon: Icons.people_outline,
                trend: 'Across 8 industries',
              ),
              _StatCard(
                title: 'Connections',
                value: '2',
                icon: Icons.link,
                trend: 'Completed demo matches',
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Quick actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _QuickAction(
                'Scan Waste',
                Icons.document_scanner_outlined,
                '/scanner',
              ),
              _QuickAction(
                'Discover Transformations',
                Icons.auto_awesome_outlined,
                '/transformations',
              ),
              _QuickAction('Find Buyers', Icons.hub_outlined, '/matching'),
              _QuickAction(
                'Explore Marketplace',
                Icons.storefront_outlined,
                '/marketplace',
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth > 1000;
              final recent = Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent listings',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final listing in DemoDataService.listings.take(5))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            child: Icon(Icons.eco_outlined),
                          ),
                          title: Text(listing.materialName),
                          subtitle: Text(
                            '${listing.quantity.toStringAsFixed(0)} ${listing.unit} · ${listing.location}',
                          ),
                          trailing: const Chip(label: Text('Active')),
                        ),
                    ],
                  ),
                ),
              );
              final chart = Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Waste categories',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 220,
                        child: BarChart(
                          BarChartData(
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) => Text(
                                    [
                                      'Agri',
                                      'Paper',
                                      'Plastic',
                                      'Other',
                                    ][value.toInt() % 4],
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            barGroups: [
                              for (var i = 0; i < 4; i++)
                                BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: [4, 3, 2, 2][i].toDouble(),
                                      color: i == 0
                                          ? AppTheme.emerald
                                          : AppTheme.secondary,
                                      width: 28,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
              return wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: recent),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: chart),
                      ],
                    )
                  : Column(
                      children: [recent, const SizedBox(height: 16), chart],
                    );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value, trend;
  final IconData icon;
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.trend,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: AppTheme.muted)),
                Icon(icon, color: AppTheme.emerald),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              trend,
              style: const TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
          ],
        ),
      ),
    ),
  );
}

class _QuickAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final String route;
  const _QuickAction(this.title, this.icon, this.route);
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    child: OutlinedButton.icon(
      onPressed: () => context.go(route),
      icon: Icon(icon),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(title),
      ),
    ),
  );
}

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  Uint8List? imageBytes;
  String? fileName;
  Map<String, dynamic>? analysis;
  bool analyzing = false;
  final quantity = TextEditingController(text: '500');
  String unit = 'kg';
  String location = 'Thrissur, Kerala';
  String condition = 'Clean and dry';

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final mime = file.mimeType ?? '';
    if (!mime.startsWith('image/') &&
        !file.name.toLowerCase().contains(RegExp(r'\.(jpg|jpeg|png|webp)$'))) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only JPG, PNG or WebP images are allowed'),
        ),
      );
      return;
    }
    if (bytes.lengthInBytes > 10 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image exceeds the 10 MB limit')),
      );
      return;
    }
    setState(() {
      imageBytes = bytes;
      fileName = file.name;
      analysis = null;
    });
  }

  Future<void> analyze() async {
    if (imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload an image before analysis')),
      );
      return;
    }
    setState(() => analyzing = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      analysis = {
        'material': 'Coconut Husk',
        'category': 'Agricultural Waste',
        'description':
            'Fibrous outer covering of coconut with established coir and growing-media applications.',
        'applications': ['Coir Fibre', 'Growing Media', 'Fibre Products'],
        'processing': ['Fibre Extraction', 'Cleaning', 'Drying'],
        'notes':
            'Demo image analysis; confirmed visual suitability and commercial acceptance must be verified.',
      };
      analyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth > 950;
          final inputs = Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Waste details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      height: 260,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F6F2),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFDDE8E1)),
                      ),
                      child: imageBytes == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 44,
                                  color: AppTheme.emerald,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Upload waste image',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'JPG, PNG or WebP · Maximum 10 MB',
                                  style: TextStyle(
                                    color: AppTheme.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.memory(
                                imageBytes!,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ),
                  if (imageBytes != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fileName ?? 'Image',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            imageBytes = null;
                            analysis = null;
                          }),
                          child: const Text('Remove'),
                        ),
                        TextButton(
                          onPressed: pickImage,
                          child: const Text('Replace'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: quantity,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantity',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 100,
                        child: DropdownButtonFormField<String>(
                          initialValue: unit,
                          decoration: const InputDecoration(labelText: 'Unit'),
                          items: const [
                            DropdownMenuItem(value: 'kg', child: Text('kg')),
                            DropdownMenuItem(
                              value: 'tonnes',
                              child: Text('tonnes'),
                            ),
                          ],
                          onChanged: (v) => setState(() => unit = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => location = v,
                    controller: TextEditingController(text: location),
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: condition,
                    decoration: const InputDecoration(
                      labelText: 'Material condition',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Clean and dry',
                        child: Text('Clean and dry'),
                      ),
                      DropdownMenuItem(value: 'Fresh', child: Text('Fresh')),
                      DropdownMenuItem(value: 'Sorted', child: Text('Sorted')),
                      DropdownMenuItem(value: 'Mixed', child: Text('Mixed')),
                    ],
                    onChanged: (v) => setState(() => condition = v!),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: analyzing ? null : analyze,
                    icon: analyzing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(analyzing ? 'Analyzing...' : 'Analyse with AI'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Demo mode: no external AI result is fabricated. Connect Firebase AI Logic for live image analysis.',
                    style: TextStyle(fontSize: 11, color: AppTheme.muted),
                  ),
                ],
              ),
            ),
          );
          final result = analysis == null
              ? Card(
                  child: SizedBox(
                    height: 480,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.biotech_outlined,
                            size: 54,
                            color: AppTheme.secondary,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Your AI analysis will appear here',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Upload a waste image to begin',
                            style: TextStyle(color: AppTheme.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Analysis complete',
                          style: TextStyle(
                            color: AppTheme.emerald,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          analysis!['material'] as String,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Chip(label: Text(analysis!['category'] as String)),
                        const SizedBox(height: 12),
                        Text(
                          analysis!['description'] as String,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Potential applications',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        for (final item
                            in analysis!['applications'] as List<String>)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.check_circle_outline,
                              color: AppTheme.emerald,
                            ),
                            title: Text(item),
                          ),
                        const Text(
                          'Processing requirements',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final process
                                in analysis!['processing'] as List<String>)
                              Chip(label: Text(process)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7D8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: Color(0xFF8A6910),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(analysis!['notes'] as String),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _saveAsListing(context),
                          child: const Text('Save as waste listing'),
                        ),
                      ],
                    ),
                  ),
                );
          return wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: inputs),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: result),
                  ],
                )
              : Column(children: [inputs, const SizedBox(height: 16), result]);
        },
      ),
    );
  }

  void _saveAsListing(BuildContext context) {
    final amount = double.tryParse(quantity.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid quantity before saving.')),
      );
      return;
    }
    final material = analysis?['material'] as String?;
    if (material == null) return;
    context.read<AppState>().addListing(
      WasteListing(
        listingId: 'demo-${DateTime.now().microsecondsSinceEpoch}',
        ownerId: 'demo',
        materialName: material,
        category: analysis?['category'] as String? ?? 'Agricultural Waste',
        quantity: unit == 'tonnes' ? amount * 1000 : amount,
        unit: 'kg',
        condition: condition,
        location: location,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing added to your demo marketplace.')),
    );
    context.go('/listings');
  }
}

class ListingsPage extends StatefulWidget {
  const ListingsPage({super.key});
  @override
  State<ListingsPage> createState() => _ListingsPageState();
}

class _ListingsPageState extends State<ListingsPage> {
  late List<WasteListing> listings;
  @override
  void initState() {
    super.initState();
    listings = [
      ...DemoDataService.listings.take(5),
      ...context.read<AppState>().userListings,
    ];
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'My waste listings',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addListing,
              icon: const Icon(Icons.add),
              label: const Text('Create listing'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < listings.length; i++)
          Card(
            child: ListTile(
              title: Text(listings[i].materialName),
              subtitle: Text(
                '${listings[i].quantity.toStringAsFixed(0)} ${listings[i].unit} · ${listings[i].location}',
              ),
              trailing: Wrap(
                spacing: 8,
                children: [
                  IconButton(
                    onPressed: () => _editListing(i),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: () => setState(() => listings.removeAt(i)),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Future<void> _addListing() async {
    final listing = await _listingDialog();
    if (listing != null && mounted) setState(() => listings.insert(0, listing));
  }

  Future<void> _editListing(int i) async {
    final edited = await _listingDialog(current: listings[i]);
    if (edited != null && mounted) setState(() => listings[i] = edited);
  }

  Future<WasteListing?> _listingDialog({WasteListing? current}) async {
    final formKey = GlobalKey<FormState>();
    final material = TextEditingController(text: current?.materialName ?? '');
    final quantity = TextEditingController(
      text: current?.quantity.toStringAsFixed(0) ?? '',
    );
    final location = TextEditingController(text: current?.location ?? '');
    var category = current?.category ?? 'Agricultural Waste';
    var condition = current?.condition ?? 'Clean and dry';
    final result = await showDialog<WasteListing>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(current == null ? 'Create waste listing' : 'Edit listing'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: material,
                  decoration: const InputDecoration(labelText: 'Material'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a material' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: quantity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity (kg)'),
                  validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0
                      ? 'Enter a positive quantity'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: location,
                  decoration: const InputDecoration(labelText: 'Location'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a location' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items:
                      const [
                            'Agricultural Waste',
                            'Industrial Waste',
                            'Paper Waste',
                            'Plastic Waste',
                            'Textile Waste',
                          ]
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) category = v;
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: condition,
                  decoration: const InputDecoration(labelText: 'Condition'),
                  items: const ['Clean and dry', 'Fresh', 'Sorted', 'Mixed']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) condition = v;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                dialogContext,
                WasteListing(
                  listingId:
                      current?.listingId ??
                      'demo-${DateTime.now().microsecondsSinceEpoch}',
                  ownerId: 'demo',
                  materialName: material.text.trim(),
                  category: category,
                  quantity: double.parse(quantity.text),
                  unit: 'kg',
                  condition: condition,
                  location: location.text.trim(),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    material.dispose();
    quantity.dispose();
    location.dispose();
    return result;
  }
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late List<TransactionRecord> transactions;
  @override
  void initState() {
    super.initState();
    transactions = DemoDataService.transactions.toList();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Transactions',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sample records are clearly labelled and are not real business transactions.',
          style: TextStyle(color: AppTheme.muted),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < transactions.length; i++)
          Card(
            child: ListTile(
              title: Text(
                '${transactions[i].material} → ${transactions[i].buyer}',
              ),
              subtitle: Text(
                '${transactions[i].quantity.toStringAsFixed(0)} kg · ${transactions[i].status}',
              ),
              trailing: _transactionAction(i),
            ),
          ),
      ],
    ),
  );

  Widget _transactionAction(int index) {
    final transaction = transactions[index];
    final next = switch (transaction.status) {
      'Pending' => 'Accepted',
      'Accepted' => 'Processing',
      'Processing' => 'In Transit',
      'In Transit' => 'Completed',
      _ => null,
    };
    if (transaction.status == 'Pending') {
      return Wrap(
        children: [
          TextButton(
            onPressed: () => _setStatus(index, 'Rejected'),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () => _setStatus(index, 'Accepted'),
            child: const Text('Accept'),
          ),
        ],
      );
    }
    if (next != null) {
      return TextButton(
        onPressed: () => _setStatus(index, next),
        child: Text('Mark $next'),
      );
    }
    return Chip(label: Text(transaction.status));
  }

  void _setStatus(int index, String status) {
    final current = transactions[index];
    setState(
      () => transactions[index] = TransactionRecord(
        transactionId: current.transactionId,
        material: current.material,
        buyer: current.buyer,
        quantity: current.quantity,
        status: status,
      ),
    );
  }
}

class LogisticsPage extends StatefulWidget {
  const LogisticsPage({super.key});
  @override
  State<LogisticsPage> createState() => _LogisticsPageState();
}

class _LogisticsPageState extends State<LogisticsPage> {
  final quantity = TextEditingController(text: '500');
  final distance = TextEditingController(text: '40');
  final costPerKm = TextEditingController(text: '18');
  final loading = TextEditingController(text: '500');
  double? transportCost;
  double? costPerKg;
  double? totalCost;
  double? marketValuePerKg;

  void calculate() {
    final q = double.tryParse(quantity.text) ?? 0;
    final d = double.tryParse(distance.text) ?? 0;
    final rate = double.tryParse(costPerKm.text) ?? 0;
    final load = double.tryParse(loading.text) ?? 0;
    final value = marketValuePerKg ?? 0;
    if (q <= 0 || d < 0 || rate < 0) return;
    setState(() {
      transportCost = d * rate;
      costPerKg = (transportCost! + load) / q;
      totalCost = transportCost! + load;
      marketValuePerKg = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final practical =
        costPerKg != null && marketValuePerKg != null && marketValuePerKg! > 0
        ? costPerKg! < marketValuePerKg!
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (_, c) {
          final wide = c.maxWidth > 850;
          final form = Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Material quantity (kg)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: distance,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Distance (km)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: costPerKm,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Transport cost per km',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: loading,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Loading expenses (optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => marketValuePerKg = double.tryParse(v),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Optional material value per kg',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: calculate,
                    child: const Text('Calculate exchange cost'),
                  ),
                ],
              ),
            ),
          );
          final result = Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Transparent estimate',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Transport expense: ${transportCost == null ? '—' : '₹${transportCost!.toStringAsFixed(2)}'}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Transport cost per kg: ${costPerKg == null ? '—' : '₹${costPerKg!.toStringAsFixed(2)}'}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total exchange cost: ${totalCost == null ? '—' : '₹${totalCost!.toStringAsFixed(2)}'}',
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5EE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      practical == null
                          ? 'Enter an optional material value to assess practicality.'
                          : practical
                          ? 'Appears economically practical under the entered values.'
                          : 'Appears potentially uneconomical under the entered values.',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'This is an estimate only. It does not include live vehicle availability or tracking.',
                    style: TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                ],
              ),
            ),
          );
          return wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: form),
                    const SizedBox(width: 16),
                    Expanded(child: result),
                  ],
                )
              : Column(children: [form, const SizedBox(height: 16), result]);
        },
      ),
    );
  }
}

class ImpactPage extends StatelessWidget {
  const ImpactPage({super.key});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Environmental Impact',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sample impact dashboard · metrics use visible assumptions',
          style: TextStyle(color: AppTheme.muted),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            _StatCard(
              title: 'Waste diverted',
              value: '2,250 kg',
              icon: Icons.recycling,
              trend: 'Sum of 3 completed demo records',
            ),
            _StatCard(
              title: 'Virgin material displaced',
              value: 'Unavailable',
              icon: Icons.grass_outlined,
              trend: 'No verified substitution factor configured',
            ),
            _StatCard(
              title: 'CO2e avoided',
              value: 'Unavailable',
              icon: Icons.cloud_outlined,
              trend: 'Material-specific factors are not configured',
            ),
            _StatCard(
              title: 'Business connections',
              value: '3',
              icon: Icons.handshake_outlined,
              trend: 'Completed demo records',
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (_, c) {
            final chart = Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Impact history',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Monthly history is unavailable in demo mode. Completed demo transaction volume is shown above; no emissions or virgin material factors are assumed.',
                      style: TextStyle(color: AppTheme.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
            );
            final assumptions = const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calculation assumptions',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Waste diverted: completed transaction quantity only',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Virgin material displacement: unavailable without material-specific verified factors',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Carbon avoided: unavailable; no documented emission factors configured',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
            );
            return c.maxWidth > 900
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: assumptions),
                    ],
                  )
                : Column(
                    children: [chart, const SizedBox(height: 16), assumptions],
                  );
          },
        ),
      ],
    ),
  );
}

class RuralOpportunityPage extends StatelessWidget {
  const RuralOpportunityPage({super.key});

  static const opportunities = <(String, String, String, IconData)>[
    (
      'Coconut husk → coir products',
      'Local collection and fibre extraction can connect growers with coir manufacturers.',
      'Modeled opportunity · validate demand and processing capacity locally',
      Icons.grass_outlined,
    ),
    (
      'Rice husk → bioenergy feedstock',
      'Aggregated, dry husk may serve nearby thermal or bioenergy users, subject to their specifications.',
      'Modeled opportunity · confirm quality, permits and buyer requirements',
      Icons.bolt_outlined,
    ),
    (
      'Banana stem → natural fibre',
      'Small-scale fibre extraction is a possible value-added pathway for agricultural communities.',
      'Modeled opportunity · requires trials, equipment and buyer validation',
      Icons.spa_outlined,
    ),
    (
      'Bagasse → paper and materials',
      'Sugarcane residues can be explored by pulp, paper and materials businesses.',
      'Modeled opportunity · seasonal supply and logistics matter',
      Icons.factory_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rural opportunity hub',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Explore local circular business ideas built around agricultural residues.',
          style: TextStyle(color: AppTheme.muted),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5EE),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.emerald),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'These are modeled pathways, not verified jobs, income, or guaranteed commercial outcomes. Validate local supply, demand, quality and economics.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final item in opportunities)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFFEAF5EE),
                    child: Icon(item.$4, color: AppTheme.emerald),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$1,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(item.$2),
                        const SizedBox(height: 10),
                        Text(
                          item.$3,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController name;
  late final TextEditingController company;
  late final TextEditingController location;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: 'Aarav Sharma');
    company = TextEditingController(text: 'GreenCycle Industries');
    location = TextEditingController(text: 'Thrissur, Kerala');
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 36,
                child: Icon(Icons.person, size: 36),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: company,
                decoration: const InputDecoration(labelText: 'Company name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: location,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: 'Waste Generator',
                items: const [
                  DropdownMenuItem(
                    value: 'Waste Generator',
                    child: Text('Waste Generator'),
                  ),
                  DropdownMenuItem(
                    value: 'Waste Buyer',
                    child: Text('Waste Buyer'),
                  ),
                ],
                onChanged: (_) {},
                decoration: const InputDecoration(labelText: 'User type'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<AppState>().updateName(name.text);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile updated in demo mode'),
                    ),
                  );
                },
                child: const Text('Save profile'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
