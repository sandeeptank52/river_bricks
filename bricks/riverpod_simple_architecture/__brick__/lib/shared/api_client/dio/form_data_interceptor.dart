import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/bootstrap.dart';

// coverage:ignore-file

/// Logs multipart field and file counts in debug builds.
class FormDataInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final data = options.data;

    if (data is FormData) {
      talker.log('Multipart request: ${data.fields.length} fields, '
          '${data.files.length} files');
    }
    super.onRequest(options, handler);
  }
}
