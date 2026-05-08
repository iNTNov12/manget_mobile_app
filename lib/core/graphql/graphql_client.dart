import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GraphQLClient {
  late final Dio _dio;
  final SharedPreferences _prefs;

  GraphQLClient(this._prefs) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout:
            const Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout:
            const Duration(milliseconds: ApiConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Store': 'default',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = _prefs.getString(StorageKeys.authToken);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _prefs.remove(StorageKeys.authToken);
            await _prefs.remove(StorageKeys.isLoggedIn);
          }
          return handler.next(error);
        },
      ),
    );

    _dio.interceptors.add(_GraphQLDebugInterceptor());
  }

  Future<Map<String, dynamic>> query(String query,
      {Map<String, dynamic>? variables}) async {
    try {
      final response = await _dio.post(
        '/graphql',
        data: {
          'query': query,
          'variables': variables,
        },
      );

      if (response.data['errors'] != null) {
        throw GraphQLException(response.data['errors']);
      }

      return response.data['data'];
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> mutate(String mutation,
      {Map<String, dynamic>? variables}) async {
    try {
      final response = await _dio.post(
        '/graphql',
        data: {
          'query': mutation,
          'variables': variables,
        },
      );

      if (response.data['errors'] != null) {
        throw GraphQLException(response.data['errors']);
      }

      return response.data['data'];
    } catch (e) {
      rethrow;
    }
  }
}

class _GraphQLDebugInterceptor extends Interceptor {
  final _stopwatches = <String, Stopwatch>{};
  static const _sep = '│  ';

  String _operationName(dynamic body) {
    try {
      final q = (body as Map)['query'] as String? ?? '';
      final match = RegExp(r'(query|mutation)\s+(\w+)').firstMatch(q);
      final type = match?.group(1) ?? 'query';
      final name = match?.group(2) ?? 'anonymous';
      return '$type $name';
    } catch (_) {
      return 'unknown';
    }
  }

  /// Extracts the filter block from the raw query string for display.
  String? _extractFilter(dynamic body) {
    try {
      final q = (body as Map)['query'] as String? ?? '';
      final match = RegExp(r'filter\s*\{([^}]+)\}', dotAll: true).firstMatch(q);
      if (match == null) return null;
      // Collapse whitespace for compact display
      return match.group(1)!.trim().replaceAll(RegExp(r'\s+'), ' ');
    } catch (_) {
      return null;
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final op = _operationName(options.data);
    final vars = (options.data as Map?)?['variables'] as Map?;
    final filter = _extractFilter(options.data);
    final sw = Stopwatch()..start();
    _stopwatches[options.hashCode.toString()] = sw;

    print('');
    print('┌──── GraphQL Request ────────────────────────────');
    print('$_sep operation : $op');
    if (vars != null && vars.isNotEmpty) {
      vars.forEach((k, v) => print('$_sep $k : $v'));
    }
    if (filter != null) {
      print('$_sep filter    : $filter');
    }
    print('├─────────────────────────────────────────────────');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final key = response.requestOptions.hashCode.toString();
    final ms = _stopwatches.remove(key)?.elapsedMilliseconds ?? 0;
    final responseData = response.data;
    final errors = responseData is Map ? responseData['errors'] : null;
    final gqlData = responseData is Map ? responseData['data'] as Map? : null;

    if (errors != null) {
      print('$_sep status    : ✗ ERROR  (${ms}ms)');
      for (final e in (errors as List)) {
        print('$_sep error     : ${e['message']}');
      }
    } else if (gqlData != null) {
      print('$_sep status    : ✔ OK  (${ms}ms)');
      gqlData.forEach((rootField, value) {
        if (value is Map) {
          final itemCount = (value['items'] as List?)?.length;
          final total = value['total_count'];
          final aggCount = (value['aggregations'] as List?)?.length;
          if (itemCount != null) {
            print(
                '$_sep $rootField : $itemCount items  (total: ${total ?? '?'})');
          }
          if (aggCount != null) {
            print('$_sep aggregations: $aggCount filter groups available');
          }
          // For non-product queries (e.g. categoryList, customer)
          if (itemCount == null && total == null) {
            final preview = value.keys.take(4).join(', ');
            print('$_sep $rootField : {$preview ...}');
          }
        } else if (value is List) {
          print('$_sep $rootField : ${value.length} items');
        } else {
          print('$_sep $rootField : $value');
        }
      });
    }
    print('└──── GraphQL Response ───────────────────────────');
    print('');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final key = err.requestOptions.hashCode.toString();
    final ms = _stopwatches.remove(key)?.elapsedMilliseconds ?? 0;
    final body = err.response?.data;
    final serverMsg = body is Map
        ? (body['errors'] as List?)?.map((e) => e['message']).join(' | ')
        : null;
    print('$_sep status    : ✗ ${err.response?.statusCode}  (${ms}ms)');
    if (serverMsg != null) print('$_sep server    : $serverMsg');
    print('└──── GraphQL Response ───────────────────────────');
    print('');
    handler.next(err);
  }
}

class GraphQLException implements Exception {
  final List<dynamic> errors;

  GraphQLException(this.errors);

  @override
  String toString() {
    return errors
        .map((e) => e['message']?.toString() ?? 'Unknown error')
        .join(', ');
  }
}
