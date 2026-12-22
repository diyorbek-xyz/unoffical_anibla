import 'package:application/shared/utils/extensions.dart';
import 'package:application/features/anibla/data/models/data/carousel_item.dart';
import 'package:application/features/anibla/domain/repositories/slider_repository.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:signals_flutter/signals_core.dart';

class SliderController {
  final SliderRepository _sliderRepository;
  SliderController(this._sliderRepository);

  final fakeSlider = List.generate(4, (index) => CarouselItem(anime: .new(uz: {"description": lorem(300)})));
  late final sliderSignal = futureSignal(() async {
    debugPrint("fetching carousel");
    final either = await _sliderRepository.getSlider();
    debugPrint("fetching carousel finished");
    return either.getData();
  });

  void refresh() => sliderSignal.refresh();
}
