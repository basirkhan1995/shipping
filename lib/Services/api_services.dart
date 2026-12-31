import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_exception.dart';
import 'localization_services.dart';

class ApiServices {
  // ── Singleton ────────────────────────────────────────────────────
  static final ApiServices _instance = ApiServices._internal();
  factory ApiServices() => _instance;
  ApiServices._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: defaultBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Cache-Control": "no-cache",
        },
        validateStatus: (s) => s != null && s < 500,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = _authToken;
          if (t != null && t.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $t';
          }
          if (kDebugMode) {
            debugPrint(
              '🔐 auth → ${options.method} ${options.uri} '
                  'token=${t == null ? "null" : "…${t.substring(t.length - 8)}"}',
            );
          }
          handler.next(options);
        },
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (o) => debugPrint('🌐 $o'),
      ));
    }
  }

  // ── Auth token ───────────────────────────────────────────────────
  static String? _authToken;
  static void setAuthToken(String? token) {
    _authToken = token;
    debugPrint(
      '🔐 setAuthToken=${token == null ? "null" : "…${token.substring(token.length - 8)}"}',
    );
  }

  // ── URLs ─────────────────────────────────────────────────────────
  static const String defaultBaseUrl = "http://127.0.0.1/rapi";
  static const String defaultImageUrl =
      "http://127.0.0.1/images/personal/";

  String? _savedIP;
  String? _savedPort;
  bool _isLocalhost = true;

  bool get isLocalhost => _isLocalhost;
  String? get savedIP => _savedIP;
  String? get savedPort => _savedPort;

  /// Base URL used by Dio.
  String get baseUrl {
    if (_isLocalhost) return defaultBaseUrl;
    return 'http://$_savedIP:${_savedPort ?? '80'}/rapi';
  }

  /// Image base URL (with trailing slash).
  String get imageUrl {
    if (_isLocalhost) return defaultImageUrl;
    return 'http://$_savedIP:${_savedPort ?? '80'}/images/personal/';
  }

  String getImageUrl(String imagePath) {
    final cleanPath =
    imagePath.startsWith('/') ? imagePath.substring(1) : imagePath;
    return '$imageUrl$cleanPath';
  }

  late final Dio _dio;
  Dio get client => _dio;

  // ── Init: restore saved IP on app start ──────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _savedIP = prefs.getString('server_ip');
    _savedPort = prefs.getString('server_port');

    if (_savedIP != null && _savedIP!.isNotEmpty) {
      _isLocalhost = _savedIP == 'localhost' ||
          _savedIP == '127.0.0.1' ||
          _savedIP == '::1';
    } else {
      _isLocalhost = true;
    }
    _dio.options.baseUrl = baseUrl;
    debugPrint('📡 ApiServices.init — baseUrl=${_dio.options.baseUrl}');
  }

  // ── Change server IP ─────────────────────────────────────────────
  Future<void> setServerIP(String ip, {String port = '80'}) async {
    final isLocal = ip == 'localhost' || ip == '127.0.0.1' || ip == '::1';
    _savedIP = isLocal ? null : ip;
    _savedPort = isLocal ? null : port;
    _isLocalhost = isLocal;
    _dio.options.baseUrl = baseUrl;
    debugPrint('📡 setServerIP → baseUrl=${_dio.options.baseUrl}');

    final prefs = await SharedPreferences.getInstance();
    if (isLocal) {
      await prefs.remove('server_ip');
      await prefs.remove('server_port');
    } else {
      await prefs.setString('server_ip', ip);
      await prefs.setString('server_port', port);
    }
  }

  Future<String?> getSavedServerIP() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('server_ip');
  }

  Future<String?> getSavedServerPort() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('server_port');
  }

  // ── Server-device check (for Laragon host) ───────────────────────
  Future<bool> isServerDevice() async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 2),
        receiveTimeout: const Duration(seconds: 2),
        validateStatus: (s) => s != null && s < 500,
      ));
      for (final host in ['127.0.0.1', 'localhost']) {
        try {
          final r = await dio.get('http://$host/rapi/get_ip.php');
          if (r.statusCode == 200 &&
              r.data is Map &&
              r.data['success'] == true) {
            return true;
          }
        } catch (_) {
          continue;
        }
      }
    } catch (_) {}
    return false;
  }

  /* -------------------------------------------------------------------------- */
  /*                              Error Handling                                */
  /* -------------------------------------------------------------------------- */

  ApiException _handleError(DioException e) {
    final tr = localizationService.loc;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ApiException(tr.timeOutMessage,
            statusCode: e.response?.statusCode);
      case DioExceptionType.cancel:
        return ApiException(tr.requestCancelMessage,
            statusCode: e.response?.statusCode);
      case DioExceptionType.connectionError:
        return ApiException(tr.noInternet,
            statusCode: e.response?.statusCode);
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;

        String? code;
        if (data is Map && data['code'] is String) {
          code = data['code'] as String;
        }

        String? serverMessage;
        if (data is Map) {
          final raw = data['error'] ?? data['message'] ?? data['msg'];
          if (raw is String && raw.isNotEmpty) serverMessage = raw;
        } else if (data is String && data.isNotEmpty) {
          serverMessage = data;
        }

        String message;
        switch (status) {
          case 400:
            message = serverMessage ?? tr.badRequest;
            break;
          case 401:
            message = serverMessage ?? tr.unAuthorized;
            break;
          case 403:
            message = serverMessage ?? tr.forbidden;
            break;
          case 404:
            message = serverMessage ?? tr.url404;
            break;
          case 405:
            message = serverMessage ?? tr.notAllowedError;
            break;
          case 500:
            message = serverMessage ?? tr.internalServerError;
            break;
          case 503:
            message = serverMessage ?? tr.serviceUnavailable;
            break;
          default:
            message = serverMessage ?? "${tr.serverError}: $status";
        }
        return ApiException(message, statusCode: status, code: code);

      case DioExceptionType.unknown:
        final raw = e.response?.data;
        final statusCode = e.response?.statusCode;
        if (raw is String) {
          final preview =
          raw.length > 200 ? '${raw.substring(0, 200)}…' : raw;
          return ApiException(
            'Server returned invalid JSON (HTTP $statusCode): $preview',
            statusCode: statusCode,
          );
        }
        if (raw is Map) {
          final serverMessage =
          (raw['error'] ?? raw['message'] ?? raw['msg'])?.toString();
          if (serverMessage != null && serverMessage.isNotEmpty) {
            return ApiException(serverMessage, statusCode: statusCode);
          }
        }
        return ApiException(
          'Unexpected server response: ${e.message ?? e.error ?? ''}',
          statusCode: statusCode,
        );

      default:
        return ApiException(
          e.message?.isNotEmpty == true ? e.message! : tr.networkError,
          statusCode: e.response?.statusCode,
        );
    }
  }

  /* -------------------------------------------------------------------------- */
  /*   HTTP methods (all identical to your original online version)             */
  /* -------------------------------------------------------------------------- */

  Future<Response> get({
    required String endpoint,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get(
        endpoint,
        queryParameters: queryParams,
        cancelToken: cancelToken,
        options: headers == null ? null : Options(headers: headers),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Response> post({
    required String endpoint,
    required dynamic data,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post(
        endpoint,
        data: data,
        cancelToken: cancelToken,
        options: headers == null ? null : Options(headers: headers),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Response> put({
    required String endpoint,
    required dynamic data,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put(
        endpoint,
        data: data,
        cancelToken: cancelToken,
        options: headers == null ? null : Options(headers: headers),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Response> delete({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParams,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.json,
          headers: headers ?? const {},
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Response> uploadFile({
    required String endpoint,
    required FormData data,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      return await _dio.post(
        endpoint,
        data: data,
        cancelToken: cancelToken,
        options: headers == null ? null : Options(headers: headers,    connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),),
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Response> uploadFileWithMethod({
    required String endpoint,
    required FormData data,
    String method = 'POST',
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      return await _dio.request(
        endpoint,
        data: data,
        cancelToken: cancelToken,
        options: Options(method: method, headers: headers,    connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),),
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Response> downloadFile({
    required String endpoint,
    required String savePath,
    Map<String, dynamic>? queryParams,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.download(
        endpoint,
        savePath,
        queryParameters: queryParams,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}

// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import 'api_exception.dart';
// import 'localization_services.dart';
//
// class ApiServices {
//   static String? _authToken;
//
//   /// Call from AuthBloc on login success, on session restore, and
//   /// pass null on logout. All future requests inherit the token.
//   static void setAuthToken(String? token) {
//     _authToken = token;
//     debugPrint(
//       '🔐 setAuthToken=${token == null ? "null" : "…${token.substring(token.length - 8)}"}',
//     );
//   }
//
//   static const String baseUrl = "https://www.ferdawsbelalnabizada.com/rapi";
//   static const String imageUrl = "https://www.ferdawsbelalnabizada.com/images/personal/";
//
//   late final Dio _dio;
//
//   Dio get client => _dio;
//
//   ApiServices() {
//     _dio = Dio(
//       BaseOptions(
//         baseUrl: baseUrl,
//         connectTimeout: const Duration(seconds: 15),
//         receiveTimeout: const Duration(seconds: 15),
//         headers: {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//           "Cache-Control": "no-cache",
//         },
//       ),
//     );
//
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) {
//           final t = _authToken;
//           if (t != null && t.isNotEmpty) {
//             options.headers['Authorization'] = 'Bearer $t';
//           }
//           if (kDebugMode) {
//             debugPrint(
//               '🔐 auth → ${options.method} ${options.uri} '
//                   'token=${t == null ? "null" : "…${t.substring(t.length - 8)}"}',
//             );
//           }
//           handler.next(options);
//         },
//       ),
//     );
//
//     // ── 2. Log interceptor: DEBUG ONLY ──
//     if (kDebugMode) {
//       _dio.interceptors.add(
//         LogInterceptor(
//           request: true,
//           requestHeader: true,
//           requestBody: true,
//           responseHeader: false,
//           responseBody: true,
//           error: true,
//           logPrint: (o) => debugPrint('🌐 $o'),
//         ),
//       );
//     }
//   }
//
//   /* -------------------------------------------------------------------------- */
//   /*                              Error Handling                                */
//   /* -------------------------------------------------------------------------- */
//
//   ApiException _handleError(DioException e) {
//     final tr = localizationService.loc;
//
//     switch (e.type) {
//       case DioExceptionType.connectionTimeout:
//       case DioExceptionType.receiveTimeout:
//       case DioExceptionType.sendTimeout:
//         return ApiException(tr.timeOutMessage,
//             statusCode: e.response?.statusCode);
//
//       case DioExceptionType.cancel:
//         return ApiException(tr.requestCancelMessage,
//             statusCode: e.response?.statusCode);
//
//       case DioExceptionType.connectionError:
//         return ApiException(tr.noInternet,
//             statusCode: e.response?.statusCode);
//
//       case DioExceptionType.badResponse:
//         final status = e.response?.statusCode;
//         final data = e.response?.data;
//
//         String? code;
//         if (data is Map && data['code'] is String) {
//           code = data['code'] as String;
//         }
//
//         String? serverMessage;
//         if (data is Map) {
//           final raw = data['error'] ?? data['message'] ?? data['msg'];
//           if (raw is String && raw.isNotEmpty) serverMessage = raw;
//         } else if (data is String && data.isNotEmpty) {
//           serverMessage = data;
//         }
//
//         String message;
//         switch (status) {
//           case 400:
//             message = serverMessage ?? tr.badRequest;
//             break;
//           case 401:
//             message = serverMessage ?? tr.unAuthorized;
//             break;
//           case 403:
//             message = serverMessage ?? tr.forbidden;
//             break;
//           case 404:
//             message = serverMessage ?? tr.url404;
//             break;
//           case 405:
//             message = serverMessage ?? tr.notAllowedError;
//             break;
//           case 500:
//             message = serverMessage ?? tr.internalServerError;
//             break;
//           case 503:
//             message = serverMessage ?? tr.serviceUnavailable;
//             break;
//           default:
//             message = serverMessage ?? "${tr.serverError}: $status";
//         }
//         return ApiException(message, statusCode: status, code: code);
//
//       case DioExceptionType.unknown:
//         final raw = e.response?.data;
//         final statusCode = e.response?.statusCode;
//
//         if (raw is String) {
//           final preview = raw.length > 200 ? '${raw.substring(0, 200)}…' : raw;
//           return ApiException(
//             'Server returned invalid JSON (HTTP $statusCode): $preview',
//             statusCode: statusCode,
//           );
//         }
//         if (raw is Map) {
//           final serverMessage =
//           (raw['error'] ?? raw['message'] ?? raw['msg'])?.toString();
//           if (serverMessage != null && serverMessage.isNotEmpty) {
//             return ApiException(serverMessage, statusCode: statusCode);
//           }
//         }
//         return ApiException(
//           'Unexpected server response: ${e.message ?? e.error ?? ''}',
//           statusCode: statusCode,
//         );
//
//       default:
//         return ApiException(
//           e.message?.isNotEmpty == true ? e.message! : tr.networkError,
//           statusCode: e.response?.statusCode,
//         );
//     }
//   }
//
//   // ═════════════════════════════════════════════════════════════════
//   // GET
//   // ═════════════════════════════════════════════════════════════════
//   Future<Response> get({
//     required String endpoint,
//     Map<String, dynamic>? queryParams,
//     Map<String, dynamic>? headers,
//     CancelToken? cancelToken,
//   }) async {
//     try {
//       return await _dio.get(
//         endpoint,
//         queryParameters: queryParams,
//         cancelToken: cancelToken,
//         options: headers == null ? null : Options(headers: headers),
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
//
//   /* -------------------------------------------------------------------------- */
//   /*                                   POST                                     */
//   /* -------------------------------------------------------------------------- */
//
//   Future<Response> post({
//     required String endpoint,
//     required dynamic data,
//     Map<String, dynamic>? headers,
//     CancelToken? cancelToken,
//   }) async {
//     try {
//       return await _dio.post(
//         endpoint,
//         data: data,
//         cancelToken: cancelToken,
//         options: headers == null ? null : Options(headers: headers),
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
//
//   Future<Response> uploadFileWithMethod({
//     required String endpoint,
//     required FormData data,
//     String method = 'POST',
//     CancelToken? cancelToken,
//     Map<String, dynamic>? headers,
//     ProgressCallback? onSendProgress,
//   }) async {
//     try {
//       return await _dio.request(
//         endpoint,
//         data: data,
//         cancelToken: cancelToken,
//         options: Options(
//           method: method,
//           headers: headers,
//         ),
//         onSendProgress: onSendProgress,
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
//
//   /* -------------------------------------------------------------------------- */
//   /*                                   PUT                                      */
//   /* -------------------------------------------------------------------------- */
//   Future<Response> put({
//     required String endpoint,
//     required dynamic data,
//     Map<String, dynamic>? headers,
//     CancelToken? cancelToken,
//   }) async {
//     try {
//       return await _dio.put(
//         endpoint,
//         data: data,
//         cancelToken: cancelToken,
//         options: headers == null ? null : Options(headers: headers),
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
//
//   /* -------------------------------------------------------------------------- */
//   /*                                  DELETE                                    */
//   /* -------------------------------------------------------------------------- */
//
//   // Future<Response> delete({
//   //   required String endpoint,
//   //   dynamic data,
//   //   Map<String, dynamic>? queryParams,
//   //   Map<String, dynamic>? headers,
//   //   CancelToken? cancelToken,
//   // }) async {
//   //   try {
//   //     return await _dio.delete(
//   //       endpoint,
//   //       data: data,
//   //       queryParameters: queryParams,
//   //       cancelToken: cancelToken,
//   //       options: headers == null ? null : Options(headers: headers),
//   //     );
//   //   } on DioException catch (e) {
//   //     throw _handleError(e);
//   //   } catch (e) {
//   //     throw ApiException(e.toString());
//   //   }
//   // }
//
//   Future<Response> delete({
//     required String endpoint,
//     dynamic data,
//     Map<String, dynamic>? queryParams,
//     Map<String, dynamic>? headers,
//     CancelToken? cancelToken,
//   }) async {
//     try {
//       return await _dio.delete(
//         endpoint,
//         data: data,
//         queryParameters: queryParams,
//         cancelToken: cancelToken,
//         options: Options(
//           responseType: ResponseType.json,
//           headers: headers ?? const {},
//         ),
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
//
//   /* -------------------------------------------------------------------------- */
//   /*                               FILE UPLOAD                                  */
//   /* -------------------------------------------------------------------------- */
//
//   Future<Response> uploadFile({
//     required String endpoint,
//     required FormData data,
//     CancelToken? cancelToken,
//     Map<String, dynamic>? headers,
//     ProgressCallback? onSendProgress,
//   }) async {
//     try {
//       return await _dio.post(
//         endpoint,
//         data: data,
//         cancelToken: cancelToken,
//         options: headers == null ? null : Options(headers: headers),
//         onSendProgress: onSendProgress,
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
//
//   /* -------------------------------------------------------------------------- */
//   /*                              FILE DOWNLOAD                                 */
//   /* -------------------------------------------------------------------------- */
//
//   Future<Response> downloadFile({
//     required String endpoint,
//     required String savePath,
//     Map<String, dynamic>? queryParams, // <-- ADD THIS
//     CancelToken? cancelToken,
//     ProgressCallback? onReceiveProgress,
//   }) async {
//     try {
//       return await _dio.download(
//         endpoint,
//         savePath,
//         queryParameters: queryParams, // <-- ADD THIS
//         cancelToken: cancelToken,
//         onReceiveProgress: onReceiveProgress,
//       );
//     } on DioException catch (e) {
//       throw _handleError(e);
//     } catch (e) {
//       throw ApiException(e.toString());
//     }
//   }
// }