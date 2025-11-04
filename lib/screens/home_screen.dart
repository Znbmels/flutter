import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'notifications_screen.dart';
import 'create_post_screen.dart';
import 'discover_screen.dart';
import 'analytics_screen.dart';
import 'edit_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const DiscoverScreen(),
    const CreatePostScreen(),
    const AnalyticsScreen(),
    const ProfileTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1B2E),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF1A1B2E),
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.purple,
          unselectedItemColor: Colors.white,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              label: 'Create',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// Вкладка Профиль
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1B2E),
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFF1A1B2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.purple.withOpacity(0.3),
                  child: const Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Пользователь',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'user@example.com',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Divider(color: Colors.grey[700]),
          _buildListTile(
            context,
            Icons.edit,
            'Редактировать профиль',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),
          _buildListTile(
            context,
            Icons.add_circle,
            'Создать Reels',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreatePostScreen(),
                ),
              );
            },
          ),
          _buildListTile(
            context,
            Icons.notifications,
            'Уведомления',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
          _buildListTile(
            context,
            Icons.history,
            'История',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('История')),
              );
            },
          ),
          _buildListTile(
            context,
            Icons.favorite,
            'Избранное',
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Избранное')),
              );
            },
          ),
          _buildListTile(
            context,
            Icons.settings,
            'Настройки',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsTab(),
                ),
              );
            },
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.purple),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white),
      onTap: onTap,
    );
  }
}

// Вкладка Настройки
class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;

  void _toggleTheme(bool value) {
    setState(() {
      _isDarkMode = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value ? 'Темная тема включена' : 'Темная тема выключена',
        ),
        backgroundColor: value ? const Color(0xFF1A1B2E) : Colors.blue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark || _isDarkMode;
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF1A1B2E) : Colors.white,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: isDarkMode ? const Color(0xFF1A1B2E) : Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Настройки',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text(
              'Уведомления',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              'Включить push-уведомления',
              style: TextStyle(color: Colors.grey[400]),
            ),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value ? 'Уведомления включены' : 'Уведомления выключены',
                  ),
                ),
              );
            },
            secondary: const Icon(Icons.notifications, color: Colors.purple),
            activeTrackColor: Colors.purple,
            activeThumbColor: Colors.white,
          ),
          Divider(color: Colors.grey[700]),
          SwitchListTile(
            title: const Text(
              'Темная тема',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              'Переключить темный режим',
              style: TextStyle(color: Colors.grey[400]),
            ),
            value: isDarkMode,
            onChanged: _toggleTheme,
            secondary: const Icon(Icons.dark_mode, color: Colors.purple),
            activeTrackColor: Colors.purple,
            activeThumbColor: Colors.white,
          ),
          Divider(color: Colors.grey[700]),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.purple),
            title: const Text(
              'Язык',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              'Русский',
              style: TextStyle(color: Colors.grey[400]),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Выбор языка')),
              );
            },
          ),
          Divider(color: Colors.grey[700]),
          ListTile(
            leading: const Icon(Icons.help_outline, color: Colors.purple),
            title: const Text(
              'Помощь',
              style: TextStyle(color: Colors.white),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Раздел помощи')),
              );
            },
          ),
          Divider(color: Colors.grey[700]),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.purple),
            title: const Text(
              'О приложении',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              'Версия 1.0.0',
              style: TextStyle(color: Colors.grey[400]),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white),
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    backgroundColor: isDarkMode ? const Color(0xFF252641) : Colors.white,
                    title: Text(
                      'О приложении',
                      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87),
                    ),
                    content: Text(
                      'VIRAL.AI v1.0.0\nПрототип приложения',
                      style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.black87),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'OK',
                          style: TextStyle(color: Colors.purple),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

