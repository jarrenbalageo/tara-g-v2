import 'package:tarag/core/error/exception_mapper.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';

class CommunitySiteRemoteDataSource {
  CommunitySiteRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> mine() =>
      _guard(() => _api.get('/api/v1/me/submissions'));

  Future<Map<String, dynamic>> nearby({
    required double latitude,
    required double longitude,
    required String category,
  }) => _guard(
    () => _api.get(
      '/api/v1/submissions/nearby',
      query: {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'category': category,
      },
    ),
  );

  Future<Map<String, dynamic>> submit(SubmissionDraft draft) => _guard(() {
    final elevation = int.tryParse(draft.elevation.trim());
    final notes = draft.notes.trim();
    final registrationNote = draft.registrationNote.trim();
    final fees = draft.fees.trim();
    final body = <String, dynamic>{
      'name': draft.name.trim(),
      'category': draft.category,
      'region': draft.region,
      'latitude': double.parse(draft.latitude.trim()),
      'longitude': double.parse(draft.longitude.trim()),
      'elevation_m': ?elevation,
      if (notes.isNotEmpty) 'notes': notes,
      'difficulty': ?draft.difficulty,
      'registration_required': ?draft.registrationRequired,
      if (draft.registrationRequired == true && registrationNote.isNotEmpty)
        'registration_note': registrationNote,
      'guide_required': ?draft.guideRequired,
      if (fees.isNotEmpty) 'fees_text': fees,
      'access_status': ?draft.accessStatus,
      'idempotency_key': ?draft.idempotencyKey,
    };
    final gpx = draft.gpx;
    if (gpx == null) return _api.post('/api/v1/submissions', body: body);
    return _api.postMultipart(
      '/api/v1/submissions',
      fields: {
        // Laravel's boolean rule rejects the strings "true" and "false".
        for (final MapEntry(:key, :value) in body.entries)
          key: value is bool ? (value ? '1' : '0') : '$value',
      },
      fileField: 'gpx',
      fileName: gpx.name,
      fileBytes: gpx.bytes,
    );
  });

  Future<Map<String, dynamic>> withdraw(String id) =>
      _guard(() => _api.post('/api/v1/submissions/$id/withdraw'));

  Future<Map<String, dynamic>> _guard(
    Future<Map<String, dynamic>> Function() call,
  ) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } catch (error) {
      throw mapException(error);
    }
  }
}
