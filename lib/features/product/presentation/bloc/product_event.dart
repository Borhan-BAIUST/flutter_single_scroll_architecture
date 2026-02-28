part of 'product_bloc.dart';

@freezed
class ProductEvent with _$ProductEvent {
  const factory ProductEvent.load() = _Load;
  const factory ProductEvent.refresh() = _Refresh;
}
