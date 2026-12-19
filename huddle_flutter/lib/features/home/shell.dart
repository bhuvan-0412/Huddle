import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/material.dart';
import '../../core/theme.dart';
import '../../providers/party.dart';
import '../profile/profile_hub_screen.dart';
import '../rides/rides_screen.dart';
import 'home_screen.dart';

/// Home, Rides and Profile, always one tap apart.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => PopScope(
    // The phone's back button goes to Home before it closes the app.
    canPop: _tab == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _tab = 0);
    },
    child: Scaffold(
      // Kept alive, so a half-filled search survives a look at Profile.
      body: IndexedStack(
        index: _tab,
        children: const [HomeScreen(), RidesScreen(), ProfileHubScreen()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: HuddleColors.line)),
        ),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: ref.watch(partyProvider).value != null,
                    child: const Icon(Icons.receipt_long_outlined),
                  ),
                  selectedIcon: const Icon(Icons.receipt_long),
                  label: 'Rides',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
