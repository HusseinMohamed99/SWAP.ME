import 'package:swap_me/core/logs/app_logs.dart';

/// Classification of a failed call, for display decisions.
enum AppErrorKind { network, server, unknown }

/// A user-presentable error value. Above the data layer, errors are
/// values ([ApiResult.failure]), never thrown exceptions.
class AppError {
  const AppError(this.kind, this.message);

  final AppErrorKind kind;
  final String message;

  @override
  String toString() => message;
}

/// Sealed success/failure union for data calls.
///
/// Consume with [when] (exhaustive) or the [isSuccess]/[dataOrNull]
/// shortcuts. Used by SwapCubit's Firestore reads so a failed query
/// becomes an error state instead of an unhandled exception.
sealed class ApiResult<T> {
  const ApiResult();

  const factory ApiResult.success(T data) = ApiSuccess<T>;
  const factory ApiResult.failure(AppError error) = ApiFailure<T>;

  bool get isSuccess => this is ApiSuccess<T>;

  T? get dataOrNull => switch (this) {
        ApiSuccess<T>(:final data) => data,
        ApiFailure<T>() => null,
      };

  R when<R>({
    required R Function(T data) success,
    required R Function(AppError error) failure,
  }) =>
      switch (this) {
        ApiSuccess<T>(:final data) => success(data),
        ApiFailure<T>(:final error) => failure(error),
      };
}

final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);
  final T data;
}

final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.error);
  final AppError error;
}

/// Runs [run] and converts any throw into [ApiResult.failure].
///
/// The error is logged through [AppLogs] (redacted) and classified
/// coarsely by message; callers only ever handle values.
Future<ApiResult<T>> safeCall<T>(Future<T> Function() run) async {
  try {
    return ApiResult.success(await run());
  } catch (error) {
    AppLogs.error('safeCall failed', error);
    final text = error.toString().toLowerCase();
    final kind = text.contains('network') || text.contains('unavailable')
        ? AppErrorKind.network
        : text.contains('permission') || text.contains('firestore')
            ? AppErrorKind.server
            : AppErrorKind.unknown;
    return ApiResult.failure(AppError(kind, error.toString()));
  }
}
