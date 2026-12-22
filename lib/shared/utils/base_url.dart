import 'package:application/core/network/paths/anibla_path.dart';

List<String> addBaseUrlAsList(List<dynamic>? list) {
  if (list == null) return [];
  return list.map((path) => addBaseUrl(path)).toList();
}

String addBaseUrl(String? path) {
  if (path == null) return "";
  if (path.contains('profile_not_found.png')) {
    return "https://i.pinimg.com/736x/15/0f/a8/150fa8800b0a0d5633abc1d1c4db3d87.jpg";
  }
  if (path.startsWith(AniblaPath.imageBaseUrl) || path.startsWith("https:")) {
    return path;
  } else if (path.startsWith("/")) {
    return AniblaPath.imageBaseUrl + path;
  } else {
    return "${AniblaPath.imageBaseUrl}/$path";
  }
}

bool hasBaseUrl(String? path) {
  return (path?.contains(AniblaPath.imageBaseUrl) ?? false) || (path?.startsWith("https:") ?? false);
}

bool isUsable(String? path) {
  return hasBaseUrl(path) && !(path?.endsWith(".avif") ?? true);
}

String getStreamId(String path) {
  if (path.isEmpty) return "";
  final url = Uri.parse(path);
  return url.pathSegments.last;
}
