import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/theme_provider.dart';
import '../widgets/banner_image.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // theme in a variable
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Dashboard', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 16),
          const BannerImage(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  theme: theme,
                  title: 'Sales Today',
                  value: 'KES 12,500',
                  icon: Icons.payments,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  theme: theme,
                  title: 'Orders',
                  value: '24',
                  icon: Icons.shopping_bag,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  theme: theme,
                  title: 'Products',
                  value: '120',
                  icon: Icons.inventory_2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  theme: theme,
                  title: 'Low Stock',
                  value: '5',
                  icon: Icons.warning_amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: SwitchListTile(
              title: const Text('Dark mode'),
              subtitle: Text(
                themeProvider.isDarkMode
                    ? 'Dark theme is on'
                    : 'Light theme is on',
              ),
              secondary: Icon(
                themeProvider.isDarkMode
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ),
              value: themeProvider.isDarkMode,
              onChanged: (value) =>
                  context.read<ThemeProvider>().toggleTheme(value),
            ),
          ),
        ],
      ),
    );
  }
}

// Receives the theme from the dashboard through its constructor
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.theme,
    required this.title,
    required this.value,
    required this.icon,
  });

  final ThemeData theme;
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.titleLarge),
            Text(title, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}