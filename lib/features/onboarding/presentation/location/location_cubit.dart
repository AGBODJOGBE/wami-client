import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/onboarding_entities.dart';
import '../../domain/repositories/onboarding_repositories.dart';

class LocationState extends Equatable {
  const LocationState({this.busy = false, this.city, this.error});
  final bool busy;
  final City? city;
  final String? error;

  @override
  List<Object?> get props => [busy, city, error];
}

class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._location, this._profile) : super(const LocationState());
  final LocationRepository _location;
  final ProfileRepository _profile;

  List<City> get cities => _profile.cities();

  Future<void> locate() async {
    emit(const LocationState(busy: true));
    final r = await _location.locateCity();
    await r.fold(
      (f) async => emit(LocationState(error: f.message)),
      (city) => choose(city),
    );
  }

  Future<void> choose(City city) async {
    emit(const LocationState(busy: true));
    final r = await _profile.saveCity(city);
    r.fold((f) => emit(LocationState(error: f.message)), (_) => emit(LocationState(city: city)));
  }
}
