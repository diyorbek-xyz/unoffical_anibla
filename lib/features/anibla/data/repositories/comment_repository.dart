import 'package:application/features/anibla/data/middle_models/request/comment_request.dart';
import 'package:application/features/anibla/data/middle_models/response/comment_response.dart';
import 'package:application/features/anibla/data/source/network/comment_api.dart';
import 'package:application/core/network/errors/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class CommentRepository {
  final CommentApi _apiService;
  CommentRepository(this._apiService);

  Future<Either<Failure, CommentResponse>> getAnimeComments(GetCommentRequest req) async {
    try {
      final httpResponse = await _apiService.getAnimeComments(req.type.jsonValue, req.id, req.query);
      return Right(httpResponse.data.data);
    } on DioException catch (e) {
      return Left(ExceptionMapper.mapDioToFailure(e));
    }
  }

  Future<Either<Failure, CommentResponse>> getReplies(String id) async {
    try {
      final httpResponse = await _apiService.getReplyComments(id);
      return Right(httpResponse.data.data);
    } on DioException catch (e) {
      return Left(ExceptionMapper.mapDioToFailure(e));
    }
  }
}
