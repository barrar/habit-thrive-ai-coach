import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.child});

  final Widget child;

  int _indexForLocation(String location) {
    if (location.startsWith('/reminders')) return 1;
    if (location.startsWith('/memory')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexForLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (newIndex) {
          switch (newIndex) {
            case 0:
              context.go('/chat');
              break;
            case 1:
              context.go('/reminders');
              break;
            case 2:
              context.go('/memory');
              break;
            case 3:
              context.go('/profile');
              break;
            default:
              context.go('/chat');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.alarm),
            label: 'Plans',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Memory',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
