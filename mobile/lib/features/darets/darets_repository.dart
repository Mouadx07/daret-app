import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api_client.dart';
import 'models.dart';

typedef Json = Map<String, dynamic>;

class DaretsRepository {
  final Dio _dio;
  DaretsRepository(this._dio);

  List<T> _list<T>(Response res, T Function(Json) f) =>
      (res.data as List).map((e) => f(e as Json)).toList();

  PageData<T> _page<T>(Response res, T Function(Json) f) {
    final d = res.data as Json;
    final items = (d['content'] as List).map((e) => f(e as Json)).toList();
    return PageData(items, d['page'] as int, d['totalPages'] as int);
  }

  Future<Dashboard> dashboard() async =>
      Dashboard.fromJson((await _dio.get('/dashboard')).data as Json);

  Future<PageData<Daret>> listDarets({
    String q = '',
    String? statut,
    String? periodicite,
    int page = 0,
    int size = 10,
  }) async {
    final res = await _dio.get('/darets', queryParameters: {
      if (q.trim().isNotEmpty) 'q': q.trim(),
      if (statut != null && statut.isNotEmpty) 'statut': statut,
      if (periodicite != null && periodicite.isNotEmpty) 'periodicite': periodicite,
      'page': page,
      'size': size,
    });
    return _page(res, Daret.fromJson);
  }

  Future<Daret> getDaret(int id) async => Daret.fromJson((await _dio.get('/darets/$id')).data as Json);

  Future<Daret> createDaret({
    required String nom,
    required double montant,
    required String periodicite,
    required int nombreMembres,
    required DateTime dateDebut,
  }) async {
    final res = await _dio.post('/darets', data: {
      'nom': nom,
      'montant': montant,
      'periodicite': periodicite,
      'nombreMembres': nombreMembres,
      'dateDebut': DateFormat('yyyy-MM-dd').format(dateDebut),
    });
    return Daret.fromJson(res.data as Json);
  }

  Future<Daret> updateDaret(
    int id, {
    required String nom,
    required double montant,
    required String periodicite,
    required int nombreMembres,
    required DateTime dateDebut,
  }) async {
    final res = await _dio.put('/darets/$id', data: {
      'nom': nom,
      'montant': montant,
      'periodicite': periodicite,
      'nombreMembres': nombreMembres,
      'dateDebut': DateFormat('yyyy-MM-dd').format(dateDebut),
    });
    return Daret.fromJson(res.data as Json);
  }

  Future<void> cancelDaret(int id) => _dio.delete('/darets/$id');

  Future<void> join(String code) => _dio.post('/darets/join', data: {'code': code.trim()});

  Future<List<Member>> members(int id) async =>
      _list(await _dio.get('/darets/$id/members'), Member.fromJson);

  Future<void> setMemberStatus(int daretId, int memberId, String statut) =>
      _dio.put('/darets/$daretId/members/$memberId/status', data: {'statut': statut});

  Future<void> removeMember(int daretId, int memberId) =>
      _dio.delete('/darets/$daretId/members/$memberId');

  /// Quitte une daret ouverte, ou annule une demande d'adhésion.
  Future<void> leave(int daretId) => _dio.post('/darets/$daretId/leave');

  /// Retourne la graine du tirage.
  Future<int?> draw(int id) async {
    final res = await _dio.post('/darets/$id/draw');
    return (res.data as Json)['graine'] as int?;
  }

  Future<void> setOrder(int id, List<int> membershipIds) =>
      _dio.put('/darets/$id/order', data: {'membershipIds': membershipIds});

  Future<List<CycleItem>> cycles(int id) async =>
      _list(await _dio.get('/darets/$id/cycles'), CycleItem.fromJson);

  Future<ContributionItem> pay(int cycleId) async =>
      ContributionItem.fromJson((await _dio.post('/cycles/$cycleId/contributions')).data as Json);

  Future<void> closeCycle(int cycleId) => _dio.post('/cycles/$cycleId/close');

  Future<PageData<ContributionItem>> myContributions({String? statut, int page = 0, int size = 20}) async =>
      _page(
          await _dio.get('/contributions/me', queryParameters: {
            if (statut != null && statut.isNotEmpty) 'statut': statut,
            'page': page,
            'size': size,
          }),
          ContributionItem.fromJson);

  Future<Receipt> receipt(int contributionId) async =>
      Receipt.fromJson((await _dio.get('/contributions/$contributionId/receipt')).data as Json);

  Future<Receipt> verifyReceipt(String code) async =>
      Receipt.fromJson((await _dio.get('/receipts/verify/${code.trim()}')).data as Json);

  Future<AdminStats> adminStats() async =>
      AdminStats.fromJson((await _dio.get('/admin/stats')).data as Json);

  Future<PageData<AdminUser>> adminUsers({int page = 0, int size = 50}) async =>
      _page(await _dio.get('/admin/users', queryParameters: {'page': page, 'size': size}),
          AdminUser.fromJson);

  Future<void> setAdminUserStatus(int id, String statut) =>
      _dio.put('/admin/users/$id/status', data: {'statut': statut});

  Future<PageData<Daret>> adminDarets({int page = 0, int size = 50}) async =>
      _page(await _dio.get('/admin/darets', queryParameters: {'page': page, 'size': size}),
          Daret.fromJson);

  Future<void> createReport(int daretId, String motif) =>
      _dio.post('/reports', data: {'daretId': daretId, 'motif': motif.trim()});

  Future<PageData<SignalementItem>> adminReports({int page = 0, int size = 50}) async =>
      _page(await _dio.get('/admin/reports', queryParameters: {'page': page, 'size': size}),
          SignalementItem.fromJson);

  Future<void> resolveReport(int id) => _dio.put('/admin/reports/$id/resolve');

  Future<List<AppNotification>> notifications() async {
    final res = await _dio.get('/notifications', queryParameters: {'page': 0, 'size': 50});
    return (res.data['content'] as List).map((e) => AppNotification.fromJson(e as Json)).toList();
  }

  Future<void> markRead(int id) => _dio.put('/notifications/$id/read');
}

final repoProvider = Provider<DaretsRepository>((ref) => DaretsRepository(ref.watch(dioProvider)));

final dashboardProvider = FutureProvider.autoDispose<Dashboard>((ref) => ref.watch(repoProvider).dashboard());

final daretProvider =
    FutureProvider.autoDispose.family<Daret, int>((ref, id) => ref.watch(repoProvider).getDaret(id));

final membersProvider =
    FutureProvider.autoDispose.family<List<Member>, int>((ref, id) => ref.watch(repoProvider).members(id));

final cyclesProvider =
    FutureProvider.autoDispose.family<List<CycleItem>, int>((ref, id) => ref.watch(repoProvider).cycles(id));

final receiptProvider =
    FutureProvider.autoDispose.family<Receipt, int>((ref, id) => ref.watch(repoProvider).receipt(id));

/// Intervalle de rafraîchissement des notifications tant qu'elles sont affichées.
const notificationsRefreshInterval = Duration(seconds: 30);

/// Notifications rechargées périodiquement et au retour de l'application au premier plan.
final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>((ref) {
  final timer = Timer(notificationsRefreshInterval, ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
  return ref.watch(repoProvider).notifications();
});

final contributionsProvider = FutureProvider.autoDispose<PageData<ContributionItem>>(
    (ref) => ref.watch(repoProvider).myContributions());
