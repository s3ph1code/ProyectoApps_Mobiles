import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/activity_draft.dart';
import '../models/activity_category_model.dart';
import '../models/activity_model.dart';
import '../models/activity_session_model.dart';

abstract class ActivitiesRemoteDataSource {
  Future<List<ActivityCategoryModel>> fetchCategories();

  Future<List<ActivityModel>> fetchActivities({String? categoryId});

  /// Lanza [NotFoundException] si la actividad no existe o no está publicada.
  Future<ActivityModel> fetchActivityById(String activityId);

  Future<ActivitySessionModel> insertSession({
    required String userId,
    required String activityId,
  });

  Future<ActivitySessionModel> updateSessionStatus({
    required String sessionId,
    required String status,
    required int elapsedSeconds,
    DateTime? completedAt,
  });

  Future<List<ActivityModel>> fetchSavedActivities({required String userId});

  Future<void> insertSavedActivity({
    required String userId,
    required String activityId,
  });

  Future<void> deleteSavedActivity({
    required String userId,
    required String activityId,
  });

  /// Todas las actividades, publicadas o no. Para quien no es personal la
  /// RLS devuelve solo las publicadas.
  Future<List<ActivityModel>> fetchAllActivities();

  Future<ActivityModel> insertActivity(ActivityDraft draft);

  /// Actualiza las columnas de [values]. Lanza [NotFoundException] si la RLS
  /// no deja tocar la fila o si ya no existe.
  Future<ActivityModel> updateActivity({
    required String activityId,
    required Map<String, dynamic> values,
  });
}

class ActivitiesRemoteDataSourceImpl implements ActivitiesRemoteDataSource {
  final supabase.SupabaseClient client;

  ActivitiesRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ActivityCategoryModel>> fetchCategories() {
    return _guard(() async {
      final rows = await client
          .from('activity_categories')
          .select()
          .eq('is_active', true)
          .order('name', ascending: true);

      return rows.map(ActivityCategoryModel.fromJson).toList();
    });
  }

  /// Filtra `is_published` de forma explícita y no solo por RLS: moderadoras y
  /// administradoras sí pueden ver borradores, y en esta lista no deben salir.
  @override
  Future<List<ActivityModel>> fetchActivities({String? categoryId}) {
    return _guard(() async {
      var query = client.from('activities').select().eq('is_published', true);

      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      final rows = await query.order('title', ascending: true);

      return rows.map(ActivityModel.fromJson).toList();
    });
  }

  /// Filtra también por `is_published`: una actividad en borrador no debe
  /// abrirse ni siquiera con el enlace directo.
  @override
  Future<ActivityModel> fetchActivityById(String activityId) {
    return _guard(() async {
      final rows = await client
          .from('activities')
          .select()
          .eq('id', activityId)
          .eq('is_published', true)
          .limit(1);

      if (rows.isEmpty) throw const NotFoundException();

      return ActivityModel.fromJson(rows.first);
    });
  }

  @override
  Future<ActivitySessionModel> insertSession({
    required String userId,
    required String activityId,
  }) {
    return _guard(() async {
      final json = await client
          .from('activity_sessions')
          .insert({
            'user_id': userId,
            'activity_id': activityId,
            'status': 'in_progress',
          })
          .select()
          .single();

      return ActivitySessionModel.fromJson(json);
    });
  }

  @override
  Future<ActivitySessionModel> updateSessionStatus({
    required String sessionId,
    required String status,
    required int elapsedSeconds,
    DateTime? completedAt,
  }) {
    return _guard(() async {
      final data = <String, dynamic>{
        'status': status,
        'elapsed_seconds': elapsedSeconds,
      };
      if (completedAt != null) {
        data['completed_at'] = completedAt.toIso8601String();
      }

      final json = await client
          .from('activity_sessions')
          .update(data)
          .eq('id', sessionId)
          .select()
          .single();

      return ActivitySessionModel.fromJson(json);
    });
  }

  @override
  Future<List<ActivityModel>> fetchSavedActivities({required String userId}) {
    return _guard(() async {
      final rows = await client
          .from('saved_activities')
          .select('created_at, activities(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final List<ActivityModel> activities = [];
      for (final row in rows) {
        final activityData = row['activities'];
        if (activityData is Map<String, dynamic>) {
          if (activityData['is_published'] == true) {
            activities.add(ActivityModel.fromJson(activityData));
          }
        }
      }
      return activities;
    });
  }

  @override
  Future<void> insertSavedActivity({
    required String userId,
    required String activityId,
  }) {
    return _guard(() async {
      await client.from('saved_activities').upsert({
        'user_id': userId,
        'activity_id': activityId,
      });
    });
  }

  @override
  Future<void> deleteSavedActivity({
    required String userId,
    required String activityId,
  }) {
    return _guard(() async {
      await client
          .from('saved_activities')
          .delete()
          .eq('user_id', userId)
          .eq('activity_id', activityId);
    });
  }

  @override
  Future<List<ActivityModel>> fetchAllActivities() {
    return _guard(() async {
      final rows = await client
          .from('activities')
          .select()
          .order('title', ascending: true);

      return rows.map(ActivityModel.fromJson).toList();
    });
  }

  @override
  Future<ActivityModel> insertActivity(ActivityDraft draft) {
    return _guard(() async {
      final json = await client
          .from('activities')
          .insert(ActivityModel.draftToJson(draft))
          .select()
          .single();

      return ActivityModel.fromJson(json);
    });
  }

  @override
  Future<ActivityModel> updateActivity({
    required String activityId,
    required Map<String, dynamic> values,
  }) {
    return _guard(() async {
      // Sin `single()`: si la RLS filtra la fila, el update no afecta nada y
      // devuelve una lista vacía en lugar de un error de PostgREST.
      final rows = await client
          .from('activities')
          .update(values)
          .eq('id', activityId)
          .select();

      if (rows.isEmpty) throw const NotFoundException();

      return ActivityModel.fromJson(rows.first);
    });
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on supabase.AuthException catch (e) {
      throw AuthException(e.message, code: e.code ?? e.statusCode);
    } on supabase.PostgrestException catch (e) {
      throw ServerException(e.message);
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on TimeoutException {
      throw const NetworkException('Tiempo de espera agotado.');
    } on FormatException catch (e) {
      throw ServerException(e.message);
    }
  }
}
