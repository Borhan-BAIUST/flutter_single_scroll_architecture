part of 'product_bloc.dart';

// ProductState
//
// initial      → nothing fetched yet
// loading      → full-screen skeleton (first load or retry)
// loaded       → list populated
// error        → full-screen error, nothing to show
// refreshError → refresh failed; stale list stays visible + SnackBar
//                (separate from error because the user already has data)
@freezed
class ProductState with _$ProductState {
  const factory ProductState.initial() = _Initial;
  const factory ProductState.loading() = _Loading;
  const factory ProductState.loaded(List<Product> products) = _Loaded;
  const factory ProductState.error(String message) = _Error;
  const factory ProductState.refreshError({
    required List<Product> products,
    required String message,
  }) = _RefreshError;
}