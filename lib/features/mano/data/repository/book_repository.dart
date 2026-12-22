import 'package:application/core/network/errors/failure.dart';
import 'package:application/features/mano/data/models/data/mano_chapter.dart';
import 'package:application/features/mano/data/models/main/book.dart';
import 'package:application/features/mano/data/models/request/books_query.dart';
import 'package:application/features/mano/data/models/request/chapter_request.dart';
import 'package:application/features/mano/data/models/response/chapter_response.dart';
import 'package:application/features/mano/data/models/response/mano_response.dart';
import 'package:application/features/mano/data/source/local/books_local.dart';
import 'package:application/features/mano/data/source/network/books_api.dart';
import 'package:application/shared/mixins/safe_call.dart';
import 'package:dartz/dartz.dart';

class BookRepository with SafeCall {
  final BooksApi _booksApi;
  final BooksLocal _booksLocal;
  const BookRepository(this._booksApi, this._booksLocal);

  Future<Either<Failure, ManoResponse<List<Book>>>> getBooks(BooksQuery query) => safeHttpCall(() async {
    if (query.queryType == null) throw "Media type is not given";
    final httpResponse = await _booksApi.getBooks(query.queryType!, query);
    final mangas = httpResponse.data.data;
    await Future.wait(List.generate(mangas.length, (index) async => await _booksLocal.saveBook(mangas[index].id, mangas[index])));
    return httpResponse;
  });

  Future<Either<Failure, Book>> getBook(BooksQueryType type, String id) => safeCall(() async {
    final manga = _booksLocal.getBook(id);
    if (manga != null) return manga;
    final newManga = await _booksApi.getBook(type, id);
    return newManga.data;
  });

  Future<Either<Failure, ChapterResponse<List<ManoChapter>>>> getChapters({
    required String id,
    required ChapterRequest request,
  }) => safeHttpCall(() => _booksApi.getChapters(id, request));

  Future<Either<Failure, ManoChapter>> getChapterPages(String id) => safeHttpCall(() => _booksApi.getChapterPages(id));
}
