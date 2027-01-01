import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:oronbox/src/core/constants/oronbox_server.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/core/network/http_observability_interceptor.dart';
import 'package:oronbox/src/features/accounts/services/bandbbs_auth_service.dart';
import 'package:oronbox/src/features/accounts/services/oronbox_session_client.dart';

class OronBoxApiClient {
  OronBoxApiClient({required OronBoxSessionAccess sessions, Dio? dio})
    : _sessions = OronBoxSessionClient(sessions),
      _dio =
          dio ??
          createAppHttpTransport(
            options: BaseOptions(baseUrl: oronBoxServerBaseUrl),
          );

  final OronBoxSessionClient _sessions;
  final Dio _dio;

  Future<Object?> request(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    String stage = 'request',
  }) async {
    final response = await _requestResponse(
      method,
      path,
      data: data,
      query: query,
      stage: stage,
    );
    return response.data;
  }

  Future<Response<Object?>> _requestResponse(
    String method,
    String path, {
    Object? data,
    Map<String, Object?>? query,
    required String stage,
  }) async {
    final response = await _send(
      () => _sessions.send<Object?>(
        (authorization) => _dio.request<Object?>(
          path,
          data: data,
          queryParameters: query,
          options: authorization.copyWith(
            method: method,
            contentType: data is Uint8List
                ? 'application/octet-stream'
                : authorization.contentType,
          ),
        ),
      ),
      stage: stage,
    );
    return response;
  }

  Future<Response<T>> _send<T>(
    Future<Response<T>> Function() operation, {
    required String stage,
  }) async {
    try {
      return await operation();
    } on DioException catch (error) {
      throw OronBoxApiException.fromDio(error, stage: stage);
    }
  }
}

class OronBoxApiException implements ServerAuthoredError {
  const OronBoxApiException({
    required this.code,
    required this.message,
    required this.details,
    this.serverAuthored = false,
  });

  factory OronBoxApiException.fromDio(
    DioException error, {
    required String stage,
  }) {
    final status = error.response?.statusCode;
    final summary = safeHttpErrorSummary(error.response?.data);
    final serverMessage = summary['serverMessage']?.toString();
    final serverCode = summary['serverCode']?.toString();
    final message = serverMessage?.isNotEmpty == true
        ? serverMessage!
        : switch ((status, error.type)) {
            (413, _) => 'The selected file is too large',
            (400, _) => 'The server rejected the selected file',
            (_, DioExceptionType.connectionTimeout) ||
            (_, DioExceptionType.sendTimeout) ||
            (
              _,
              DioExceptionType.receiveTimeout,
            ) => 'The server did not respond in time',
            (_, DioExceptionType.connectionError) =>
              'Unable to connect to the OronBox server',
            _ =>
              status == null
                  ? 'The request to the OronBox server failed'
                  : 'The OronBox server returned HTTP $status',
          };
    return OronBoxApiException(
      code:
          serverCode ??
          (status != null
              ? 'http_$status'
              : const {
                  DioExceptionType.connectionTimeout,
                  DioExceptionType.sendTimeout,
                  DioExceptionType.receiveTimeout,
                }.contains(error.type)
              ? 'request_timeout'
              : 'network_error'),
      message: message,
      serverAuthored: serverMessage?.isNotEmpty == true,
      details: {
        'stage': stage,
        'endpoint': safeHttpEndpoint(error.requestOptions.uri),
        if (status != null) 'status': status,
        'errorType': error.type.name,
        if (httpRequestId(error.response) case final requestId?)
          'requestId': requestId,
      },
    );
  }

  @override
  final bool serverAuthored;
  @override
  final String code;
  @override
  final String message;
  @override
  final Map<String, Object?> details;

  @override
  String toString() => message;
}
