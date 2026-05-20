import 'package:flutter_bloc/flutter_bloc.dart';
import 'address_event.dart';
import 'address_state.dart';
import '../../domain/repositories/address_repository.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository repository;

  AddressBloc(this.repository) : super(AddressInitial()) {
    on<LoadAddresses>((event, emit) async {
      emit(AddressLoading());
      final result = await repository.getAddresses();
      result.fold(
        (failure) => emit(AddressError(failure.message)),
        (addresses) => emit(AddressesLoaded(addresses)),
      );
    });

    on<CreateAddress>((event, emit) async {
      emit(AddressLoading());
      final result = await repository.createAddress(event.address);
      result.fold(
        (failure) => emit(AddressError(failure.message)),
        (_) => add(LoadAddresses()),
      );
    });

    on<UpdateAddress>((event, emit) async {
      emit(AddressLoading());
      final result = await repository.updateAddress(event.address);
      result.fold(
        (failure) => emit(AddressError(failure.message)),
        (_) => add(LoadAddresses()),
      );
    });

    on<DeleteAddress>((event, emit) async {
      emit(AddressLoading());
      final result = await repository.deleteAddress(event.id);
      result.fold(
        (failure) => emit(AddressError(failure.message)),
        (_) => add(LoadAddresses()),
      );
    });

    on<SetDefaultAddress>((event, emit) async {
      emit(AddressLoading());
      final result = await repository.setDefault(event.id);
      result.fold(
        (failure) => emit(AddressError(failure.message)),
        (_) => add(LoadAddresses()),
      );
    });
  }
}
