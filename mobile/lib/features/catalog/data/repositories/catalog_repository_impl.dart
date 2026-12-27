import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/domain/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final CatalogRemoteDataSource remote;
  final CatalogLocalDataSource local;

  @override
  Stream<CatalogListResult> watchList({
    String? category,
    String? difficulty,
    String? cursor,
  }) async* {
    try {
      // Next pages skip cache so loadMore appends remote rows only.
      final yieldedCache = cursor == null && await local.hasAny();
      if (yieldedCache) {
        final cachedRows = await local.list(
          category: category,
          difficulty: difficulty,
        );
        yield CatalogListResult(
          items: [for (final row in cachedRows) _fromRow(row)],
          fromCache: true,
        );
      }

      try {
        final json = await remote.list(
          category: category,
          difficulty: difficulty,
          cursor: cursor,
        );
        final items = _mapsFrom(json['data']);
        for (final item in items) {
          await local.upsert(item);
        }
        yield CatalogListResult(
          items: [for (final item in items) Destination.fromJson(item)],
          fromCache: false,
          nextCursor: _nextCursor(json['meta']),
        );
      } on Failure catch (failure) {
        if (yieldedCache && _keepCachedOn(failure)) return;
        rethrow;
      }
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('CatalogRepositoryImpl.watchList: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load destinations',
      );
    }
  }

  @override
  Stream<CatalogDetailResult> watchDetail(String id) async* {
    try {
      final cached = await local.getById(id);
      if (cached != null) {
        yield CatalogDetailResult(
          destination: _fromRow(cached),
          fromCache: true,
        );
      }

      try {
        final json = await remote.show(id);
        final data = json['data'];
        if (data is! Map) {
          throw const Failure(
            code: 'server_error',
            message: 'Invalid destination response',
          );
        }
        final map = Map<String, dynamic>.from(data);
        await local.upsert(map);
        yield CatalogDetailResult(
          destination: Destination.fromJson(map),
          fromCache: false,
        );
      } on Failure catch (failure) {
        if (failure.code == 'not_found') {
          await local.deleteById(id);
          rethrow;
        }
        if (cached != null && _keepCachedOn(failure)) return;
        rethrow;
      }
    } on Failure {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('CatalogRepositoryImpl.watchDetail: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load destination',
      );
    }
  }

  Destination _fromRow(CachedDestination row) {
    final decoded = jsonDecode(row.payload);
    if (decoded is Map) {
      return Destination.fromJson(Map<String, dynamic>.from(decoded));
    }
    return Destination.fromJson({
      'id': row.id,
      'name': row.name,
      'category': row.category,
      'difficulty': row.difficulty,
      'region': row.region,
      'latitude': row.latitude,
      'longitude': row.longitude,
      'elevation_m': row.elevationM,
      'claim_radius_m': row.claimRadiusM,
      'access_status': row.accessStatus,
      'access_status_checked_at': row.accessStatusCheckedAt,
    });
  }

  List<Map<String, dynamic>> _mapsFrom(Object? raw) {
    if (raw is! List) {
      throw const Failure(
        code: 'server_error',
        message: 'Invalid destinations response',
      );
    }
    return [
      for (final item in raw)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  String? _nextCursor(Object? meta) {
    if (meta is! Map) return null;
    final cursor = meta['next_cursor'];
    return cursor is String ? cursor : null;
  }

  bool _keepCachedOn(Failure failure) =>
      failure.code == 'offline' || failure.code == 'timeout';
}
