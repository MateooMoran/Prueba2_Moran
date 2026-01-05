import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/shelter_location.dart';
import '../../domain/repositories/shelters_repository.dart';
import '../datasources/shelters_remote_data_source.dart';

class SheltersRepositoryImpl implements SheltersRepository {
  SheltersRepositoryImpl()
      : _dataSource = SheltersRemoteDataSource(Supabase.instance.client);

  final SheltersRemoteDataSource _dataSource;

  @override
  Future<List<ShelterLocation>> getShelters() {
    return _dataSource.getShelters();
  }
}
