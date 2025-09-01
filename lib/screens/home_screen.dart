import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/habits_provider.dart';
import '../providers/quotes_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/habit_card.dart';
import '../widgets/quote_carousel.dart';
import 'auth/login_screen.dart';
import 'favorites_quotes_screen.dart';
import 'habit_detail_screen.dart';
import 'habit_form_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Use post-frame callback to avoid calling refresh during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final qp = context.read<QuotesProvider>();
      qp.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<HabitsProvider>();
    final quotes = context.watch<QuotesProvider>();
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.track_changes, size: 28),
            const SizedBox(width: 12),
            const Flexible(
              child: Text(
                'Habit Tracker',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesQuotesScreen()),
            ),
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Favorites',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 12),
                    const Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
            onSelected: (v) async {
              if (v == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              } else if (v == 'logout') {
                await auth.logout();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return ClipRect(
              child: RefreshIndicator(
                onRefresh: () async {
                  await quotes.refresh();
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // Welcome Section
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).primaryColor.withOpacity(0.1),
                            Theme.of(context).primaryColor.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back!',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Track your habits and build a better tomorrow',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color
                                  ?.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Quotes Carousel
                    if (quotes.quotes.isNotEmpty) ...[
                      Text(
                        'Daily Motivation',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRect(
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: QuoteCarousel(quotes: quotes),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Category filter chips
                    Text(
                      'Filter by Category',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRect(
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.start,
                          children: [
                            FilterChip(
                              label: const Text('All'),
                              selected: habits.categoryFilter == null,
                              onSelected: (_) => habits.setCategoryFilter(null),
                              selectedColor: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.2),
                              checkmarkColor: Theme.of(context).primaryColor,
                            ),
                            ...[
                              'Health',
                              'Study',
                              'Fitness',
                              'Productivity',
                              'Mental Health',
                              'Others'
                            ].map(
                                  (c) => FilterChip(
                                label: Text(c),
                                selected: habits.categoryFilter == c,
                                onSelected: (_) =>
                                    habits.setCategoryFilter(c),
                                selectedColor: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.2),
                                checkmarkColor:
                                Theme.of(context).primaryColor,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Today's Habits Section
                    ClipRect(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Today\'s Habits',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${habits.todaysHabits.where((h) => h.isCompleted).length}/${habits.todaysHabits.length}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (habits.todaysHabits.isEmpty)
                      ClipRect(
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.add_task,
                                size: 64,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.color
                                    ?.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No habits for today',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withOpacity(0.5),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap the + button to create your first habit',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withOpacity(0.5),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...habits.todaysHabits.map(
                            (h) => ClipRect(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: HabitCard(
                                  habit: h,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => HabitDetailScreen(habit: h),
                                    ),
                                  ),
                                  onToggleComplete: () => habits.toggleComplete(h),
                                  onDelete: () => habits.deleteHabit(h),
                                ),
                              ),
                            ),
                          ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            );
          }, // ✅ fixed: closing builder function
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HabitFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Habit'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        heroTag: 'new_habit_fab',
      ),
    );
  }
}
