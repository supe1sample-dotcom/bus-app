import 'package:flutter/foundation.dart';

import '../data/dummy_data/bus_dummy_data.dart';
import '../data/local_storage/local_storage_service.dart';
import '../models/pending_sync_action.dart';

class SyncRunResult {
  const SyncRunResult({
    required this.success,
    required this.message,
    this.syncedCount = 0,
    this.failedCount = 0,
    this.skippedDuplicate = false,
  });

  final bool success;
  final String message;
  final int syncedCount;
  final int failedCount;
  final bool skippedDuplicate;
}

class SyncController extends ChangeNotifier {
  SyncController({
    required LocalStorageService storage,
    Duration stepDelay = const Duration(milliseconds: 220),
  })  : _storage = storage,
        _stepDelay = stepDelay;

  final LocalStorageService _storage;
  final Duration _stepDelay;

  List<PendingSyncAction> _queue = [];
  DateTime? _lastSyncedAt;
  bool _isSyncing = false;
  bool _isOnline = true;
  String? _lastSyncBannerMessage;

  List<PendingSyncAction> get queue => List.unmodifiable(_queue);
  List<PendingSyncAction> get unsynchronisedItems => List.unmodifiable(
        _queue.where((item) => item.status != SyncItemStatus.synced),
      );
  int get unsynchronisedCount => unsynchronisedItems.length;
  int get failedCount =>
      _queue.where((item) => item.status == SyncItemStatus.failed).length;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  String? get lastSyncBannerMessage => _lastSyncBannerMessage;

  Future<void> hydrate() async {
    final storedQueue = await _storage.readJson(StorageKeys.pendingSyncQueue);
    if (storedQueue is List<dynamic>) {
      _queue = storedQueue
          .map(
            (item) => PendingSyncAction.fromJson(item as Map<String, dynamic>),
          )
          .where((item) => item.status != SyncItemStatus.synced)
          .toList();
    } else {
      _queue = BusDummyData.createInitialPendingSyncQueue();
      await _persistQueue();
    }

    final storedLastSync = await _storage.readJson(StorageKeys.lastSyncedAt);
    if (storedLastSync is String && storedLastSync.isNotEmpty) {
      _lastSyncedAt = DateTime.tryParse(storedLastSync);
    } else {
      _lastSyncedAt = DateTime.now().subtract(const Duration(minutes: 12));
      await _storage.writeJson(
        StorageKeys.lastSyncedAt,
        _lastSyncedAt!.toIso8601String(),
      );
    }
    notifyListeners();
  }

  /// Programmatic connectivity setter used for automated offline/restart tests
  /// without exposing a fake simulated-offline toggle in the staff UI.
  void setConnectivity(bool online) {
    if (_isOnline == online) return;
    _isOnline = online;
    notifyListeners();
  }

  Future<void> enqueueAction(PendingSyncAction action) async {
    final duplicateExists = _queue.any(
      (existing) => existing.idempotencyKey == action.idempotencyKey,
    );
    if (duplicateExists) return;

    _queue = [..._queue, action];
    await _persistQueue();
    notifyListeners();
  }

  Future<void> removeActionByIdempotencyKey(String idempotencyKey) async {
    final before = _queue.length;
    _queue = _queue
        .where((item) => item.idempotencyKey != idempotencyKey)
        .toList();
    if (_queue.length != before) {
      await _persistQueue();
      notifyListeners();
    }
  }

  Future<SyncRunResult> syncAllPending() async {
    if (_isSyncing) {
      return const SyncRunResult(
        success: false,
        skippedDuplicate: true,
        message: 'Simulated sync is already in progress.',
      );
    }

    if (unsynchronisedCount == 0) {
      return const SyncRunResult(
        success: true,
        message: 'All attendance actions are already synchronised.',
      );
    }

    if (!_isOnline) {
      _lastSyncBannerMessage =
          'Device is offline. $unsynchronisedCount action(s) remain queued locally.';
      notifyListeners();
      return SyncRunResult(
        success: false,
        message: _lastSyncBannerMessage!,
      );
    }

    _isSyncing = true;
    _lastSyncBannerMessage = 'Simulated synchronisation in progress...';
    notifyListeners();

    int syncedCount = 0;
    int failedCount = 0;

    final snapshotIds = _queue.map((e) => e.id).toList();
    for (final id in snapshotIds) {
      final index = _queue.indexWhere((e) => e.id == id);
      if (index == -1) continue;

      final current = _queue[index];
      if (current.status == SyncItemStatus.synced) continue;

      _queue[index] = current.copyWith(
        status: SyncItemStatus.syncing,
        clearErrorMessage: true,
      );
      notifyListeners();

      if (_stepDelay > Duration.zero) {
        await Future<void>.delayed(_stepDelay);
      }

      final afterDelayIndex = _queue.indexWhere((e) => e.id == id);
      if (afterDelayIndex == -1) continue;

      final item = _queue[afterDelayIndex];
      if (!_isOnline) {
        _queue[afterDelayIndex] = item.copyWith(
          status: SyncItemStatus.failed,
          errorMessage: 'Connection lost during simulated sync.',
          retryCount: item.retryCount + 1,
        );
        failedCount++;
        continue;
      }

      if (item.simulateFailureOnce) {
        _queue[afterDelayIndex] = item.copyWith(
          status: SyncItemStatus.failed,
          errorMessage: 'Simulated server rejection — tap Retry to resend.',
          retryCount: item.retryCount + 1,
          simulateFailureOnce: false,
        );
        failedCount++;
        continue;
      }

      _queue[afterDelayIndex] = item.copyWith(
        status: SyncItemStatus.synced,
        clearErrorMessage: true,
      );
      syncedCount++;
    }

    // Remove synced items from pending queue; retain failed items for retry.
    _queue = _queue.where((e) => e.status != SyncItemStatus.synced).toList();
    if (syncedCount > 0) {
      _lastSyncedAt = DateTime.now();
      await _storage.writeJson(
        StorageKeys.lastSyncedAt,
        _lastSyncedAt!.toIso8601String(),
      );
    }

    _isSyncing = false;
    if (failedCount > 0) {
      _lastSyncBannerMessage =
          'Simulated sync: $syncedCount synced, $failedCount failed.';
    } else {
      _lastSyncBannerMessage =
          'Simulated sync completed: $syncedCount action(s) processed.';
    }
    await _persistQueue();
    notifyListeners();

    return SyncRunResult(
      success: failedCount == 0,
      syncedCount: syncedCount,
      failedCount: failedCount,
      message: _lastSyncBannerMessage!,
    );
  }

  Future<SyncRunResult> retrySingleAction(String queueId) async {
    if (_isSyncing) {
      return const SyncRunResult(
        success: false,
        skippedDuplicate: true,
        message: 'Sync already in progress. Please wait.',
      );
    }

    final index = _queue.indexWhere((e) => e.id == queueId);
    if (index == -1) {
      return const SyncRunResult(
        success: false,
        message: 'Queued action not found.',
      );
    }

    if (!_isOnline) {
      return const SyncRunResult(
        success: false,
        message: 'Cannot retry while offline. Action remains queued locally.',
      );
    }

    _isSyncing = true;
    _queue[index] = _queue[index].copyWith(
      status: SyncItemStatus.syncing,
      clearErrorMessage: true,
    );
    notifyListeners();

    if (_stepDelay > Duration.zero) {
      await Future<void>.delayed(_stepDelay);
    }

    final currentIdx = _queue.indexWhere((e) => e.id == queueId);
    if (currentIdx == -1) {
      _isSyncing = false;
      notifyListeners();
      return const SyncRunResult(
        success: false,
        message: 'Queued action was removed.',
      );
    }

    final target = _queue[currentIdx];
    if (target.simulateFailureOnce) {
      _queue[currentIdx] = target.copyWith(
        status: SyncItemStatus.failed,
        errorMessage: 'Simulated failure on retry. Please retry again.',
        retryCount: target.retryCount + 1,
        simulateFailureOnce: false,
      );
      _isSyncing = false;
      await _persistQueue();
      notifyListeners();
      return const SyncRunResult(
        success: false,
        failedCount: 1,
        message: 'Retry failed (simulated).',
      );
    }

    _queue.removeAt(currentIdx);
    _lastSyncedAt = DateTime.now();
    await _storage.writeJson(
      StorageKeys.lastSyncedAt,
      _lastSyncedAt!.toIso8601String(),
    );
    _isSyncing = false;
    _lastSyncBannerMessage =
        'Simulated retry succeeded for ${target.studentName}.';
    await _persistQueue();
    notifyListeners();

    return SyncRunResult(
      success: true,
      syncedCount: 1,
      message: _lastSyncBannerMessage!,
    );
  }

  Future<void> _persistQueue() async {
    await _storage.writeJson(
      StorageKeys.pendingSyncQueue,
      _queue.map((e) => e.toJson()).toList(),
    );
  }
}
