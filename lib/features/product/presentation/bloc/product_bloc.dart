import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

part 'product_event.dart';
part 'product_state.dart';
part 'product_bloc.freezed.dart';

// ProductBloc
//
// _Load    → emits loading, then loaded or error
// _Refresh → keeps current list visible while re-fetching.
//            On failure emits refreshError (stale list + message for SnackBar)

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _repo;

  ProductBloc(this._repo) : super(const ProductState.initial()) {
    on<_Load>(_onLoad);
    on<_Refresh>(_onRefresh);
  }

  Future<void> _onLoad(_Load event, Emitter<ProductState> emit) async {
    emit(const ProductState.loading());
    try {
      final products = await _repo.fetchProducts();
      emit(ProductState.loaded(products));
    } catch (e) {
      emit(ProductState.error('Failed to load products. Please try again.'));
    }
  }

  Future<void> _onRefresh(_Refresh event, Emitter<ProductState> emit) async {
    final currentProducts = state.maybeWhen(
      loaded: (products) => products,
      orElse: () => null,
    );

    if (currentProducts == null) {
      add(const ProductEvent.load());
      return;
    }
    try {
      final products = await _repo.fetchProducts();
      emit(ProductState.loaded(products));
    } catch (e) {
      emit(ProductState.refreshError(
        products: currentProducts,
        message: 'Refresh failed. Showing cached data.',
      ));
    }
  }
}