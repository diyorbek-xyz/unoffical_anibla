import 'package:application/features/anibla/presentation/widgets/bottom_bar.dart';
import 'package:application/shared/constants/tabs.dart';
import 'package:application/shared/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class MainPage extends StatefulWidget {
  final StatefulNavigationShell shell;
  const MainPage({super.key, required this.shell});

  @override
  State<MainPage> createState() => _MainPageState();
}

final rootScaffold = GlobalKey<ScaffoldState>();

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: body(),
      key: rootScaffold,
      bottomNavigationBar: context.isMobile ? BottomBar(shell: widget.shell) : null,
    );
  }

  PreferredSize appBar() => PreferredSize(
    preferredSize: Size.fromHeight(64.0),
    child: Padding(
      padding: const .symmetric(vertical: 8, horizontal: 8),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        spacing: 5,
        children: [
          if (!context.isMobile) ...[Image.asset("assets/images/logo.png", height: 30, fit: .fitHeight), Spacer()],
          Expanded(
            flex: 3,
            child: SearchAnchor.bar(
              suggestionsBuilder: (context, controller) => [],
              constraints: BoxConstraints(maxWidth: 700, maxHeight: 70, minHeight: 70),
              viewConstraints: context.isMobile ? BoxConstraints.expand() : null,
              viewShape: context.isMobile ? RoundedRectangleBorder() : null,
              viewTrailing: [IconButton.filledTonal(onPressed: () {}, icon: Icon(Icons.filter_alt_sharp))],
            ),
          ),
          IconButton.filledTonal(
            onPressed: () {},
            icon: Icon(Icons.image_search_sharp),
            style: ButtonStyle(sizeVariant: .medium, padding: .all(.zero), alignment: .center),
          ),
          if (!context.isMobile) ...[
            Spacer(),
            IconButton.filled(
              onPressed: () {},
              icon: Icon(Icons.person),
              style: ButtonStyle(sizeVariant: .medium, padding: .all(.zero), alignment: .center),
            ),
          ],
        ],
      ),
    ),
  );

  Widget body() => context.isMobile
      ? clipper(widget.shell)
      : Row(
          children: [
            sideBar(),
            Expanded(child: clipper(widget.shell)),
          ],
        );

  Widget clipper(Widget child) => context.isMobile
      ? child
      : Container(
          clipBehavior: .antiAlias,
          margin: .symmetric(horizontal: 5, vertical: 5),
          decoration: BoxDecoration(borderRadius: .circular(16)),
          child: child,
        );

  Widget sideBar() => NavigationRail(
    minWidth: 70,
    selectedIndex: widget.shell.currentIndex,
    onDestinationSelected: (index) => widget.shell.goBranch(index, initialLocation: index == widget.shell.currentIndex),
    destinations: desktopTabs
        .map(
          (e) => NavigationRailDestination(
            icon: Icon(e.icon),
            label: Text(e.label, textAlign: .center),
            selectedIcon: Icon(e.activeIcon),
          ),
        )
        .toList(),
  );
}
