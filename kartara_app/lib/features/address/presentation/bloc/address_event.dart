import 'package:equatable/equatable.dart';
import '../../domain/entities/address.dart';

abstract class AddressEvent extends Equatable {
  const AddressEvent();
  @override
  List<Object?> get props => [];
}

class LoadAddresses extends AddressEvent {}

class CreateAddress extends AddressEvent {
  final Address address;
  const CreateAddress(this.address);
  @override
  List<Object?> get props => [address];
}

class UpdateAddress extends AddressEvent {
  final Address address;
  const UpdateAddress(this.address);
  @override
  List<Object?> get props => [address];
}

class DeleteAddress extends AddressEvent {
  final String id;
  const DeleteAddress(this.id);
  @override
  List<Object?> get props => [id];
}

class SetDefaultAddress extends AddressEvent {
  final String id;
  const SetDefaultAddress(this.id);
  @override
  List<Object?> get props => [id];
}
