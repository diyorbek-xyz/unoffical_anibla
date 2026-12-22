import 'package:application/core/config/theme/app_theme.dart';
import 'package:application/features/player/data/model/player_props.dart';
import 'package:application/features/polished/presentation/controller/media_controller.dart';
import 'package:application/features/polished/view_models/media/chapter_view.dart';
import 'package:application/injection_container.dart';
import 'package:application/shared/utils/extensions.dart';
import 'package:application/shared/widgets/error.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:rxdart/rxdart.dart';
import 'package:signals_flutter/signals_flutter.dart';

class PlayerControlsV2 extends StatefulWidget {
  final VideoController controller;
  final MediaStream media;
  const PlayerControlsV2({super.key, required this.media, required this.controller});

  @override
  State<PlayerControlsV2> createState() => _PlayerControlsV2State();
}

class _PlayerControlsV2State extends State<PlayerControlsV2> {
  Player get player => widget.controller.player;
  PlayerStream get stream => player.stream;
  PlayerState get state => player.state;
  MediaStream get media => widget.media;

  void openMedia(String file) {
    player.open(Media(file));
  }

  @override
  Widget build(BuildContext context) {
    print("object");
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Builder(
        builder: (context) => PlayerLayout(
          title: widget.media.animeTitle,
          slider: builder<(Duration, Duration, Duration)>(
            stream: Rx.combineLatest3(
              player.stream.position,
              player.stream.buffer,
              player.stream.duration,
              (a, b, c) => (a, b, c),
            ),
            initial: (Duration.zero, Duration.zero, Duration.zero),
            builder: (val) => PlayerSlider(time: val.$1, buffer: val.$2, duration: val.$3, seek: (time) => player.seek(time)),
          ),
          videoControls: [
            builder(
              stream: player.stream.playing,
              initial: false,
              builder: (val) =>
                  IconButton.filled(onPressed: () => player.playOrPause(), icon: Icon(val ? Icons.pause : Icons.play_arrow)),
            ),
            IconButton.filled(onPressed: () {}, icon: Icon(Icons.skip_previous)),
            IconButton.filled(onPressed: () {}, icon: Icon(Icons.skip_next)),
          ],
          extraControls: [
            IconButton.filled(
              onPressed: () => Scaffold.of(
                context,
              ).showBottomSheet((context) => EpisodesSheet.create(openMedia), enableDrag: true, showDragHandle: true),
              icon: Icon(Icons.menu),
            ),
            IconButton.filled(onPressed: () {}, icon: Icon(Icons.settings)),
            IconButton.filled(onPressed: () {}, icon: Icon(Icons.fullscreen)),
          ],
        ),
      ),
    );
  }

  Widget builder<T>({required Stream<T> stream, required Widget Function(T val) builder, required T initial}) =>
      StreamBuilder(stream: stream, initialData: initial, builder: (context, snapshot) => builder(snapshot.data ?? initial));
}

class PlayerLayout extends StatelessWidget {
  final String title;
  final List<Widget> videoControls;
  final List<Widget> extraControls;
  final Widget? overlay;
  final Widget? slider;
  const PlayerLayout({
    super.key,
    this.overlay,
    this.slider,
    this.title = "",
    this.extraControls = const [],
    this.videoControls = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 8),
      child: Column(
        children: [
          SizedBox(
            height: 80,
            child: Align(
              alignment: .centerStart,
              child: Text(title, style: context.textTheme.headlineLarge),
            ),
          ),
          Expanded(child: overlay ?? SizedBox.shrink()),
          SizedBox(height: 30, child: slider),
          SizedBox(
            height: 80,
            child: Row(
              mainAxisAlignment: .spaceBetween,
              crossAxisAlignment: .center,
              spacing: 10,
              children: [
                Row(children: videoControls),
                Row(children: extraControls),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PlayerSlider extends StatefulWidget {
  final Duration duration;
  final Duration time;
  final Duration buffer;
  final void Function(Duration time) seek;
  const PlayerSlider({super.key, required this.duration, required this.time, required this.buffer, required this.seek});

  @override
  State<PlayerSlider> createState() => _PlayerSliderState();
}

class _PlayerSliderState extends State<PlayerSlider> {
  int get totalSeconds => widget.duration.inSeconds.clamp(1, double.infinity).toInt();

  double value = 0.0;

  @override
  void initState() {
    super.initState();
    onChange(widget.time.inSeconds / totalSeconds);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    onChange(widget.time.inSeconds / totalSeconds);
  }

  void onChange(double val) => setState(() => value = val);

  void onChangeEnd(double val) => widget.seek(widget.duration * val);

  @override
  Widget build(BuildContext context) => Slider(
    padding: .symmetric(horizontal: 8, vertical: 0),
    onChangeEnd: onChangeEnd,
    onChanged: onChange,
    value: value.clamp(0, 1),
    secondaryTrackValue: widget.buffer.inSeconds / totalSeconds,
    year2023: false,
  );
}

class EpisodesSheet extends StatefulWidget {
  final List<ChapterView> chapters;
  final void Function(String key) openChapter;
  const EpisodesSheet({super.key, required this.chapters, required this.openChapter});

  static SignalBuilder create(void Function(String url) play) {
    final controller = sl<MediaController>();
    final signal = controller.chapters;
    return SignalBuilder(
      builder: (context) {
        final state = signal.value;
        if (state.hasError) return ErrorBuilder(message: state.error ?? "", refresh: controller.refreshChapters);
        if (state.isLoading) return Center(child: CircularProgressIndicator());
        return EpisodesSheet(
          chapters: state.value,
          openChapter: (key) => controller.getVideo(key).then((value) => value == null ? null : play(value.file)),
        );
      },
    );
  }

  @override
  State<EpisodesSheet> createState() => _EpisodesSheetState();
}

class _EpisodesSheetState extends State<EpisodesSheet> {
  List<ChapterView> get episodes => widget.chapters;

  void openChapter(String key) {}

  @override
  Widget build(BuildContext context) {
    final rows = (context.screen.width / 200).ceil().clamp(1, 4);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SearchBar(hintText: "${episodes.length}ta qismlardan qidirish"),
        ),
        Expanded(
          child: Material(
            type: .transparency,
            clipBehavior: .antiAliasWithSaveLayer,
            borderRadius: .circular(24),
            child: GridView.builder(
              controller: PrimaryScrollController.of(context),
              padding: .all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: rows,
                mainAxisExtent: 100,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              addRepaintBoundaries: true,
              itemCount: episodes.length,
              itemBuilder: (context, index) {
                final chapter = episodes[index];
                return Card.filled(
                  borderOnForeground: true,
                  semanticContainer: true,
                  margin: .zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: M3EBorderRadius.fromGrid(
                      rows: rows,
                      inner: .circular(6),
                      outer: .circular(18),
                      offset: index + 1,
                      total: episodes.length,
                    ),
                  ),
                  child: Center(child: Text(chapter.title)),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
