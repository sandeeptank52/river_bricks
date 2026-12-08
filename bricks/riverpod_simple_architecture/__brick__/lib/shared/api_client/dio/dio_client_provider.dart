import 'package:dio/dio.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:{{project_name.snakeCase()}}/bootstrap.dart';
import 'package:{{project_name.snakeCase()}}/const/app_env.dart';
import 'package:{{project_name.snakeCase()}}/shared/api_client/dio/default_api_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/shared/api_client/dio/default_time_response_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/shared/api_client/dio/form_data_interceptor.dart';

/// A flavor-scoped HTTP client using platform certificate validation.
///
/// Retry policy is owned by the backend/auth integration goal — do not add
/// ad-hoc retries here.
final dioProvider = Provider.autoDispose<Dio>(
  (ref) {
    final env = ref.watch(appEnvPod);
    // Fail fast on misconfiguration: an empty base URL means the backend for
    // this flavor hasn't been wired — silently defaulting would send requests
    // to the wrong host.
    if (env.apiBaseUrl.isEmpty) {
      throw StateError(
        'AppEnv.apiBaseUrl is not configured for ${env.flavor.name}; '
        'no API calls are possible until the backend is wired.',
      );
    }
    final dio = Dio();
    dio.options.baseUrl = env.apiBaseUrl;
    if (kDebugMode) {
      dio.interceptors.add(TimeResponseInterceptor());
      dio.interceptors.add(FormDataInterceptor());
      dio.interceptors.add(
        TalkerDioLogger(
          talker: talker,
          settings: const TalkerDioLoggerSettings(
            printRequestHeaders: false,
            printResponseHeaders: false,
            printRequestData: false,
            printResponseData: false,
          ),
        ),
      );
    }

    dio.interceptors.addAll([DefaultAPIInterceptor(dio: dio)]);
    ref.onDispose(() => dio.close());
    return dio;
  },
  name: 'dioProvider',
);
