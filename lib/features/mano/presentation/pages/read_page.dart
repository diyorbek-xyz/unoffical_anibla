import 'dart:math';

import 'package:application/core/config/theme/app_colors.dart';
import 'package:application/core/config/theme/app_theme.dart';
import 'package:application/features/anibla/data/middle_models/props/media_props.dart';
import 'package:application/features/mano/data/models/data/mano_chapter.dart';
import 'package:application/features/mano/presentation/controllers/book_controller.dart';
import 'package:application/injection_container.dart';
import 'package:application/shared/utils/extensions.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_slider/m3e_slider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'package:turnable_page/turnable_page.dart';

class ReadPage extends StatefulWidget {
  final MediaProps props;
  const ReadPage(this.props, {super.key});

  @override
  State<ReadPage> createState() => _ReadPageState();
}

class _ReadPageState extends State<ReadPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final _booksController = sl<BookController>();
  late double width = context.screen.width - (context.isMobile ? 0 : 70);
  double saturation = 0;
  double brightness = 0;
  double hue = 0;

  void resize(double size) {
    setState(() => width = size.clamp(100, context.screen.width - (context.isMobile ? 0 : 70)));
  }

  @override
  void initState() {
    super.initState();
    if (widget.props.chapterKey == null) return;
    _booksController.getChapterPages(widget.props.chapterKey!);
  }

  @override
  Widget build(BuildContext context) => SignalBuilder(
    builder: (context) {
      final chaptersState = _booksController.chapters.value;
      final chapterState = _booksController.chapter.value;
      if (chaptersState.hasError || chapterState.hasError) return Text(chapterState.error ?? chaptersState.error ?? "Xatolik");
      if (chaptersState.isLoading || chapterState.isLoading)
        return Center(child: SizedBox.square(dimension: 100, child: CircularProgressIndicator(year2023: false)));

      final chapters = chaptersState.value ?? _booksController.fakeChapters;
      final chapter = chapterState.value ?? _booksController.fakeChapter;
      final pages = chapter.pages;
      return Scaffold(
        key: _scaffoldKey,
        endDrawer: _drawer(chapters),
        extendBodyBehindAppBar: true,
        extendBody: true,
        persistentFooterButtons: _buttons(chapter),
        persistentFooterDecoration: BoxDecoration(),
        body: LayoutBuilder(
          builder: (context, size) => TurnablePage(
            pageCount: pages.length,
            pageCacheExtent: 10,
            aspectRatio: size.maxWidth / size.maxHeight,
            autoResponseSize: true,
            settings: FlipSettings(
              enableZoom: true,
              enableDoubleTapZoom: false,
              cornerTriggerAreaSize: 200,
              keyboardNavigation: true,
              pageViewMode: .auto,
              peekOnOpen: true,
              showCover: true,
              cornerHoverSize: 20,
              pageBackgroundColor: context.colors.surface,
              centerShadowColor: context.colors.surfaceBright,
              flipOnTap: true,
              hardCover: true,
            ),
            builder: (context, pageIndex, size) {
              final page = pages[pageIndex];
              return CachedNetworkImage(height: page.height.toDouble(), width: page.width.toDouble(), imageUrl: page.imageUrl);
            },
          ),
        ),
      );
    },
  );

  List<Widget> _buttons(ManoChapter chapter) => [
    IconButton.filled(onPressed: context.pop, icon: Icon(Icons.close)),
    IconButton.filled(
      onPressed: () {},
      icon: Text(chapter.chapterNumber.toString(), style: TextStyle(color: context.colors.onPrimaryFixed)),
    ),
    IconButton.filled(onPressed: _scaffoldKey.currentState?.openEndDrawer, icon: Icon(Icons.menu)),
    IconButton.filled(
      onPressed: () => _scaffoldKey.currentState?.showBottomSheet(
        _bottomSheet,
        enableDrag: true,
        showDragHandle: true,
        constraints: BoxConstraints.tightFor(height: context.screen.height / 1.6, width: 720),
      ),
      icon: Icon(Icons.settings),
    ),
  ];

  Widget _drawer(List<ManoChapter> chapters) => Drawer(
    child: ListView.builder(
      itemCount: chapters.length,
      itemBuilder: (context, index) {
        final chapter = chapters[index];
        return ListTile(
          onTap: () => _booksController.getChapterPages(chapter.id),
          title: Text("${chapter.chapterNumber} Bob"),
          leading: Icon(chapter.isFree ? Icons.check : Icons.lock),
        );
      },
    ),
  );

  Widget _bottomSheet(BuildContext context) {
    final dec = M3ESliderDecoration(trackHeight: 30, trackCornerRadius: 8);
    return Padding(
      padding: const .symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 5,
        children: [
          Text("Saturation", style: context.textTheme.titleMedium),
          M3ESlider(
            value: saturation,
            decoration: dec,
            min: -50,
            max: 50,
            onChanged: (value) => setState(() => saturation = value),
          ),
          Text("Brightness", style: context.textTheme.titleMedium),
          M3ESlider(
            value: brightness,
            decoration: dec,
            min: 0,
            max: 100,
            onChanged: (value) => setState(() => brightness = value),
          ),
          Text("hue", style: context.textTheme.titleMedium),
          M3ESlider(value: hue, decoration: dec, min: 0, max: 100, onChanged: (value) => setState(() => hue = value)),
        ],
      ),
    );
  }
}

class ColorFilterGenerator {
  static Widget imageFilter({double brightness = 0.0, double saturation = 0.0, double hue = 0.0, required Widget child}) {
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(ColorFilterGenerator.brightnessAdjustMatrix(value: brightness)),
      child: ColorFiltered(
        colorFilter: ColorFilter.matrix(ColorFilterGenerator.saturationAdjustMatrix(value: saturation)),
        child: ColorFiltered(
          colorFilter: ColorFilter.matrix(ColorFilterGenerator.hueAdjustMatrix(value: hue)),
          child: child,
        ),
      ),
    );
  }

  static List<double> hueAdjustMatrix({double value = 0.0}) {
    value = value * pi;

    if (value == 0) return [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0];

    double cosVal = cos(value);
    double sinVal = sin(value);
    double lumR = 0.213;
    double lumG = 0.715;
    double lumB = 0.072;

    return List<double>.from(<double>[
      (lumR + (cosVal * (1 - lumR))) + (sinVal * (-lumR)),
      (lumG + (cosVal * (-lumG))) + (sinVal * (-lumG)),
      (lumB + (cosVal * (-lumB))) + (sinVal * (1 - lumB)),
      0,
      0,
      (lumR + (cosVal * (-lumR))) + (sinVal * 0.143),
      (lumG + (cosVal * (1 - lumG))) + (sinVal * 0.14),
      (lumB + (cosVal * (-lumB))) + (sinVal * (-0.283)),
      0,
      0,
      (lumR + (cosVal * (-lumR))) + (sinVal * (-(1 - lumR))),
      (lumG + (cosVal * (-lumG))) + (sinVal * lumG),
      (lumB + (cosVal * (1 - lumB))) + (sinVal * lumB),
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]).map((i) => i.toDouble()).toList();
  }

  static List<double> brightnessAdjustMatrix({double value = 0.0}) {
    if (value <= 0) {
      value = value * 255;
    } else {
      value = value * 100;
    }

    if (value == 0) return [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0];

    return List<double>.from(<double>[
      1,
      0,
      0,
      0,
      value,
      0,
      1,
      0,
      0,
      value,
      0,
      0,
      1,
      0,
      value,
      0,
      0,
      0,
      1,
      0,
    ]).map((i) => i.toDouble()).toList();
  }

  static List<double> saturationAdjustMatrix({double value = 0.0}) {
    value = value * 100;

    if (value == 0) return [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0];

    double x = ((1 + ((value > 0) ? ((3 * value) / 100) : (value / 100)))).toDouble();
    double lumR = 0.3086;
    double lumG = 0.6094;
    double lumB = 0.082;

    return List<double>.from(<double>[
      (lumR * (1 - x)) + x,
      lumG * (1 - x),
      lumB * (1 - x),
      0,
      0,
      lumR * (1 - x),
      (lumG * (1 - x)) + x,
      lumB * (1 - x),
      0,
      0,
      lumR * (1 - x),
      lumG * (1 - x),
      (lumB * (1 - x)) + x,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]).map((i) => i.toDouble()).toList();
  }
}
