import 'package:application/shared/constants/tabs.dart';
import 'package:application/shared/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class MainPage extends StatelessWidget {
  final StatefulNavigationShell shell;
  const MainPage({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (context) {
          if (context.isMobile) {
            return Column(
              children: [
                Expanded(child: shell),
                _bar,
              ],
            );
          } else {
            return Row(
              children: [
                _rail,
                Expanded(child: clipper(shell)),
              ],
            );
          }
        },
      ),
    );
  }

  Widget get _bar => NavigationBar(
    maintainBottomViewPadding: true,
    labelBehavior: .alwaysShow,
    selectedIndex: shell.currentIndex,
    onDestinationSelected: (value) => shell.goBranch(value),
    destinations: [
      NavigationDestination(label: "Home", icon: Icon(Icons.home)),
      NavigationDestination(label: "Page", icon: Icon(Icons.abc)),
    ],
  );

  Widget get _rail => NavigationRail(
    labelType: .selected,
    groupAlignment: 1,
    destinations: desktopTabs
        .map(
          (e) => NavigationRailDestination(
            icon: Icon(e.icon),
            label: Text(e.label, textAlign: .center),
            selectedIcon: Icon(e.activeIcon),
          ),
        )
        .toList(),
    selectedIndex: shell.currentIndex,
    onDestinationSelected: (value) => shell.goBranch(value),
  );

  Widget clipper(Widget child) => Container(
    clipBehavior: .antiAlias,
    margin: .symmetric(horizontal: 5, vertical: 5),
    decoration: BoxDecoration(borderRadius: .circular(16)),
    child: child,
  );
}
