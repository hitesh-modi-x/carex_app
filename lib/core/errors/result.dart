sealed class Result<T> {
  const Result();

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    final result = this;
    if (result is Success<T>) {
      return onSuccess(result.data);
    }
    return onFailure((result as ResultFailure<T>).failure);
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.failure);

  final AppFailure failure;
}

final class AppFailure {
  const AppFailure({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppFailure($statusCode): $message';
}
