import 'package:application/core/network/errors/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:retrofit/retrofit.dart';

mixin SafeCall {
  Future<Either<Failure, T>> safeHttpCall<T>(Future<HttpResponse<T>> Function() call) async {
    try {
      return Right((await call()).data);
    } catch (e, s) {
      return failure(e, s);
    }
  }

  Future<Either<Failure, T>> safeCall<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (e, s) {
      return failure(e, s);
    }
  }

  Left<Failure, T> failure<T>(Object e, [StackTrace? s]) {
    debugPrint('$e\n$s');
    if (e is DioException) return Left(ExceptionMapper.mapDioToFailure(e));
    if (e is Response) return Left(ExceptionMapper.mapDioToFailure(ExceptionMapper.mapResponseToDio(e)));
    return Left(UnknownFailure(e.toString()));
  }
}
