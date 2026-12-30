import 'dart:convert';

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
    final fields = <String, String>{
      'name': draft.name.trim(),
      'category': draft.category,
      'region': draft.region,
      'latitude': draft.latitude.trim(),
      'longitude': draft.longitude.trim(),
      if (draft.elevation.trim().isNotEmpty)
        'elevation_m': draft.elevation.trim(),
      if (draft.notes.trim().isNotEmpty) 'notes': draft.notes.trim(),
      if (draft.difficulty != null) 'difficulty': draft.difficulty!,
      if (draft.accessStatus != null) 'access_status': draft.accessStatus!,
    };
    if (draft.gpxContent != null && draft.gpxFileName != null) {
      return _api.postMultipart(
        '/api/v1/submissions',
        fields: fields,
        fileField: 'gpx',
        fileName: draft.gpxFileName,
        fileBytes: utf8.encode(draft.gpxContent!),
      );
    }
    return _api.post(
      '/api/v1/submissions',
      body: {
        'name': draft.name.trim(),
        'category': draft.category,
        'region': draft.region,
        'latitude': double.parse(draft.latitude.trim()),
        'longitude': double.parse(draft.longitude.trim()),
        if (draft.elevation.trim().isNotEmpty)
          'elevation_m': int.tryParse(draft.elevation.trim()),
        if (draft.notes.trim().isNotEmpty) 'notes': draft.notes.trim(),
        if (draft.difficulty != null) 'difficulty': draft.difficulty,
        if (draft.accessStatus != null) 'access_status': draft.accessStatus,
      },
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
