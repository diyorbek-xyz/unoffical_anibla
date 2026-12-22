import 'package:application/features/anibla/data/models/data/carousel_item.dart';
import 'package:application/features/anibla/data/source/local/slider_local.dart';
import 'package:application/features/anibla/data/source/network/slider_api.dart';
import 'package:application/core/network/errors/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class SliderRepository {
  final SliderApi _apiService;
  final SliderLocal _localService;
  const SliderRepository(this._apiService, this._localService);

  Future<Either<Failure, List<CarouselItem>>> getSlider() async {
    try {
      try {
        final httpResponse = await _apiService.getCarousel();
        await _localService.saveSlider(httpResponse.data.data);
        return Right(httpResponse.data.data.toList());
      } on DioException catch (e) {
        if (ExceptionMapper.mapDioToFailure(e) is! NetworkFailure) rethrow;
        final slider = await _localService.getSlider();
        if (slider == null) rethrow;
        return Right(slider.toList());
      }
    } on DioException catch (e) {
      return Left(ExceptionMapper.mapDioToFailure(e));
    }
  }
}
