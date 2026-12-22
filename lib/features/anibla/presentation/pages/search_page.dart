import 'package:application/core/config/theme/app_colors.dart';
import 'package:application/features/anibla/data/models/main/anime.dart';
import 'package:application/features/anibla/presentation/widgets/media_card.dart';
import 'package:application/shared/utils/extensions.dart';
import 'package:flutter_space/flutter_space.dart';
import 'package:material_ui/material_ui.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

final scaffold = GlobalKey<ScaffoldState>();

class _SearchPageState extends State<SearchPage> {
  final filters = ["Kategoriyalar", "Janrlar", "Yillar", "Studiolar", "Tur"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffold,
      endDrawer: Drawer(
        child: Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .max,
          children: [
            ListTile(title: Text("Kategoryalar")),
            ConstrainedBox(
              constraints: .tightFor(height: 100),
              child: GridView.builder(
                scrollDirection: .horizontal,
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 100,
                  crossAxisSpacing: 3,
                  mainAxisExtent: 120,
                ),
                itemCount: 10,
                itemBuilder: (context, index) => Container(
                  decoration: BoxDecoration(
                    color: context.colors.error,
                    border: Border.all(color: Colors.black12),
                  ),
                  child: InputChip(materialTapTargetSize: .padded, label: Text("Category $index"), onSelected: (value) {}),
                ),
              ),
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _searchBar()),
          SliverSpace(5),
          SliverToBoxAdapter(child: _filters()),
          SliverSpace(20),
          SliverGrid.builder(
            itemCount: 20,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 9 / 15,
              mainAxisSpacing: 7,
              crossAxisSpacing: 7,
            ),
            itemBuilder: (context, index) => MediaCard.fromAnime(Anime()),
          ),
        ],
      ),
    );
  }

  Widget _filters() => Wrap(
    alignment: .start,
    spacing: 5,
    runSpacing: 5,
    children:
        List.generate(
          5,
          (index) =>
              FilterChip(label: Text("Filmlar $index"), deleteIcon: Icon(Icons.close), onDeleted: () {}, onSelected: (value) {}),
        )..insertAll(0, [
          FilterChip.elevated(
            avatar: Icon(Icons.filter_alt_sharp),
            label: Text("Saralash"),
            onSelected: (value) => scaffold.currentState?.openEndDrawer(),
          ),
          FilterChip.elevated(label: Text("Tozalash"), avatar: Icon(Icons.filter_alt_off_sharp), onSelected: (value) {}),
        ]),
  );
  Widget _searchBar() => Row(
    spacing: 5,
    crossAxisAlignment: .center,
    mainAxisAlignment: .center,
    children: [
      Expanded(
        child: SearchAnchor.bar(
          viewShape: context.isMobile ? RoundedRectangleBorder() : null,
          viewConstraints: context.isMobile ? BoxConstraints.expand() : null,
          barHintText: "Qidirish..",
          viewHintText: "Anime nomini qisqaroq va aniqroq yozing",
          barElevation: .all(6),
          suggestionsBuilder: (context, controller) =>
              List.generate(5, (index) => ListTile(onTap: () {}, leading: Icon(Icons.search), title: Text(controller.text))),
        ),
      ),

      IconButton.filledTonal(
        onPressed: () {},
        style: ButtonStyle(sizeVariant: .medium, iconButtonWidth: .wide, elevation: .all(6), shadowColor: .all(Colors.black54)),
        icon: Icon(Icons.image_search),
      ),
    ],
  );
}
