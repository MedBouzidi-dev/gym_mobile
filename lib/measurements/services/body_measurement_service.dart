import '../data/body_measurement_repository.dart';
import '../models/body_measurement.dart';

class BodyMeasurementService {
  BodyMeasurementService({BodyMeasurementRepository? repository})
    : _repository = repository ?? BodyMeasurementRepository();

  final BodyMeasurementRepository _repository;

  Future<List<BodyMeasurement>> getHistory() => _repository.getHistory();

  Future<BodyMeasurement?> getLatest() => _repository.getLatest();

  Future<BodyMeasurement> save(BodyMeasurement measurement) =>
      _repository.save(measurement);

  Future<void> delete(int id) => _repository.delete(id);
}
