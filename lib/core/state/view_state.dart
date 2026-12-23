import '../errors/app_exception.dart';

/// State of any screen that shows data (AR-07).
sealed class ViewState<T> {
  const ViewState();
}

class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();
}

class ViewEmpty<T> extends ViewState<T> {
  const ViewEmpty();
}

class ViewData<T> extends ViewState<T> {
  const ViewData(this.value);

  final T value;
}

class ViewError<T> extends ViewState<T> {
  const ViewError(this.error);

  final AppException error;
}
