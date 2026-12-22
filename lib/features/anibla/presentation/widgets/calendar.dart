import 'package:application/core/config/theme/app_colors.dart';
import 'package:application/core/config/theme/app_theme.dart';
import 'package:application/features/anibla/presentation/controllers/timer_controller.dart';
import 'package:application/shared/utils/extensions.dart';
import 'package:application/features/anibla/presentation/widgets/media_card.dart';
import 'package:application/features/anibla/data/models/misc/premieres.dart';
import 'package:application/injection_container.dart';
import 'package:application/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

class Calendar extends StatefulWidget {
  const Calendar({super.key});

  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  late final _weeklyPremieres = sl<TimerController>().fullWeek();

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final states = _weeklyPremieres.map((e) => e.value);
        final outerRadius = Radius.circular(20);
        final innerRadius = Radius.circular(5);
        return Padding(
          padding: .only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                leading: Icon(Icons.calendar_month),
                trailing: IconButton(onPressed: () {}, icon: Icon(Icons.refresh)),
                minTileHeight: 80,
                title: Text(
                  "Yangi qismlar ro'yxati",
                  style: context.isMobile ? context.textTheme.headlineSmall : context.textTheme.headlineLarge,
                ),
              ),

              SizedBox(
                height: context.isMobile ? 300 : 350,
                child: CustomScrollView(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  slivers: [
                    const SliverToBoxAdapter(child: SizedBox(width: 5)),
                    ...states.map((e) {
                      return Skeletonizer.sliver(
                        enabled: e.isLoading,
                        child: SliverPadding(
                          padding: const EdgeInsets.only(right: 5, left: 5),
                          sliver: SliverCrossAxisGroup(
                            slivers: [
                              SliverConstrainedCrossAxis(
                                maxExtent: 31,
                                sliver: PinnedHeaderSliver(child: weekTitle(context, innerRadius, outerRadius, e.value)),
                              ),
                              SliverConstrainedCrossAxis(maxExtent: 5, sliver: const SliverToBoxAdapter(child: SizedBox())),
                              SliverCrossAxisExpanded(
                                flex: 1,
                                sliver: SliverToBoxAdapter(child: timers(context, innerRadius, outerRadius, e.value)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget weekTitle(BuildContext context, Radius innerRadius, Radius outerRadius, Premieres? e) => Container(
    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: BorderRadius.only(
        bottomLeft: innerRadius,
        bottomRight: outerRadius,
        topLeft: outerRadius,
        topRight: outerRadius,
      ),
    ),
    child: Skeleton.ignore(
      ignore: true,
      child: Text(
        "${toBeginningOfSentenceCase(DateTime.tryParse(e?.date ?? "")?.formatDynamicWeeks())}${e?.premieres != null ? " ${e?.premieres.length}ta" : ""}",
        style: TextStyle(color: context.colors.onPrimary),
      ),
    ),
  );

  Widget timers(BuildContext context, Radius innerRadius, Radius outerRadius, Premieres? calendar) {
    final isMobile = MediaQuery.of(context).size.width < MOBILE_WIDTH;
    final double width = isMobile ? 150 : 180;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: context.colors.primaryContainer),
        borderRadius: BorderRadius.only(
          topLeft: innerRadius,
          bottomLeft: outerRadius,
          bottomRight: outerRadius,
          topRight: outerRadius,
        ),
      ),
      padding: EdgeInsets.all(5),
      child: (calendar != null && calendar.premieres.isNotEmpty)
          ? Row(
              spacing: 10,
              children: calendar.premieres.where((e) => e.anime.slug != "bir-soatli-qizcha-5").toList().asMap().entries.map((e) {
                final timer = e.value;
                final episode = timer.totalEpisodes;
                final hasEpisode = episode != 0;
                final date = DateTime.tryParse(calendar.date) ?? DateTime.now();
                return FocusTraversalOrder(
                  order: NumericFocusOrder(date.year * 100 + date.month * 10 + date.day + (e.key * 0.1)),
                  child: MediaCard.fromAnime(
                    timer.anime,
                    borderRadius: BorderRadius.all(outerRadius),
                    expand: false,
                    badges: ["${timer.time.formatTime()}${hasEpisode ? "\t/\t$episode-qism" : ""}"],
                  ),
                );
              }).toList(),
            )
          : SizedBox(
              width: width,
              child: AspectRatio(
                aspectRatio: 9 / 15,
                child: Center(child: Text("Hozircha bu kunda hech qanday anime rejalashtirilmagan", textAlign: TextAlign.center)),
              ),
            ),
    );
  }
}
