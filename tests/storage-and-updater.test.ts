import { describe, expect, it } from 'vitest';
import { createInitialSaveSlot } from '../src/core/state.js';
import {
  LocalStorageService,
  MemoryFileStore,
  STORAGE_FILES,
} from '../src/platform/storage.js';
import { applyUpdateOutcome, evaluateStartupUpdate } from '../src/platform/updater.js';

describe('Local Storage Isolation (4 Files) & GitHub Startup Updater', () => {
  it('enforces overwrite confirmation, isolates QA jump mode completely, and preserves settings & endings history', () => {
    const mem = new MemoryFileStore();
    const storage = new LocalStorageService(mem);

    const realSave = createInitialSaveSlot('2026-12-03T15:00:00Z');
    realSave.chapter = 'map3_day2';
    expect(storage.saveRealSlot(realSave, { confirmOverwrite: false, qaMode: false }).saved).toBe(true);

    // Saving a new run without overwrite confirmation MUST be blocked (New Game preserves old save)
    const newRun = createInitialSaveSlot('2026-12-03T16:00:00Z');
    newRun.chapter = 'map3_day1';
    expect(storage.saveRealSlot(newRun, { confirmOverwrite: false, qaMode: false }).saved).toBe(false);
    expect(storage.loadRealSave()?.chapter).toBe('map3_day2');

    // Record real ending & custom settings
    storage.recordEndingAndCutscene({
      endingId: 'thoat_than_trong_dem',
      cutsceneId: 'map1_call',
      qaMode: false,
    });
    storage.saveSettings({
      schemaVersion: 1,
      displayMode: 'windowed',
      volume: { master: 0.5, music: 0.4, sfx: 0.6 },
    });

    const realSaveBeforeQa = mem.read(STORAGE_FILES.realSave);
    const endingsBeforeQa = mem.read(STORAGE_FILES.endingsHistory);
    const settingsBeforeQa = mem.read(STORAGE_FILES.settings);

    // ADR-007: QA 5-stage jump writes ONLY to qa_temp_slot.json and never mutates real files
    const qaRun = createInitialSaveSlot('2026-12-03T17:00:00Z');
    qaRun.chapter = 'map3_night3';
    expect(storage.saveRealSlot(qaRun, { confirmOverwrite: true, qaMode: true }).saved).toBe(true);
    expect(
      storage.recordEndingAndCutscene({
        endingId: 'chan_tuong_2',
        cutsceneId: 'night3_window_break',
        qaMode: true,
      }).recorded,
    ).toBe(false);

    expect(mem.read(STORAGE_FILES.realSave)).toBe(realSaveBeforeQa);
    expect(mem.read(STORAGE_FILES.endingsHistory)).toBe(endingsBeforeQa);
    expect(mem.read(STORAGE_FILES.settings)).toBe(settingsBeforeQa);
    expect(storage.loadQaTempSlot()?.chapter).toBe('map3_night3');

    // Unsaved progress leave prompt
    expect(storage.checkLeaveRunPrompt(true)).toEqual({
      requiresConfirm: true,
      buttonsVi: ['Tiếp tục chơi', 'Rời đi không lưu'],
    });
  });

  it('implements all 7 GitHub startup updater states including sticky block, 1-minute recall unblock, and 1.0.2 recovery (ADR-008)', () => {
    const mem = new MemoryFileStore();
    const storage = new LocalStorageService(mem);

    // Save real player progress to confirm it survives update failure & rollback
    const playerSave = createInitialSaveSlot('2026-12-03T15:00:00Z');
    playerSave.chapter = 'map3_night3';
    storage.saveRealSlot(playerSave, { confirmOverwrite: true, qaMode: false });

    // 1. Offline on startup -> blocked with exact buttons
    const d1 = evaluateStartupUpdate(storage, '1.0.0', {
      isOnline: false,
      manifestResult: { ok: false, errorMessage: 'offline' },
    });
    expect(d1.status).toBe('blocked_offline');
    expect(d1.buttonsVi).toEqual(['Kiểm tra lại', 'Thoát game']);

    // 2. Online, manifest error, no sticky block yet -> allow current or retry
    const d2 = evaluateStartupUpdate(storage, '1.0.0', {
      isOnline: true,
      manifestResult: { ok: false, errorMessage: '503' },
    });
    expect(d2.status).toBe('manifest_error_allow_current');
    expect(d2.buttonsVi).toEqual(['Chơi bản hiện tại', 'Thử kiểm tra lại']);

    // 3. Newer version 1.0.1 published -> mandatory 1-click update + sets sticky block
    const d3 = evaluateStartupUpdate(storage, '1.0.0', {
      isOnline: true,
      manifestResult: {
        ok: true,
        rawManifest: {
          latestVersion: '1.0.1',
          allowedVersions: ['1.0.1'],
          recalledVersions: [],
          downloadUrl: 'https://github.com/example/red-dress/releases/download/v1.0.1/red-dress.exe',
          sha256: 'abc123',
          releaseNotesVi: 'Bản cập nhật thử',
        },
      },
    });
    expect(d3.status).toBe('update_required');
    expect(d3.buttonsVi).toEqual(['Cập nhật ngay', 'Thoát game']);

    // 4. Update fails -> preserves installed version 1.0.0 & player save, stays blocked
    const d4 = applyUpdateOutcome(storage, '1.0.0', '1.0.1', false);
    expect(d4.status).toBe('blocked_update_retry');
    expect(d4.buttonsVi).toEqual(['Thử cập nhật lại', 'Thoát game']);
    expect(storage.loadRealSave()?.chapter).toBe('map3_night3');

    // 5. Reopen with manifest error AFTER sticky block -> MUST stay blocked!
    const d5 = evaluateStartupUpdate(storage, '1.0.0', {
      isOnline: true,
      manifestResult: { ok: false, errorMessage: 'timeout' },
    });
    expect(d5.status).toBe('blocked_update_retry');

    // 6. Owner withdraws broken 1.0.1 in <= 1 minute & re-allows 1.0.0 -> unblocks automatically!
    const d6 = evaluateStartupUpdate(storage, '1.0.0', {
      isOnline: true,
      manifestResult: {
        ok: true,
        rawManifest: {
          latestVersion: '1.0.0',
          allowedVersions: ['1.0.0'],
          recalledVersions: ['1.0.1'],
          downloadUrl: 'https://github.com/example/red-dress/releases/download/v1.0.0/red-dress.exe',
          sha256: 'stable000',
          releaseNotesVi: 'Đã rút bản lỗi 1.0.1',
        },
      },
    });
    expect(d6.status).toBe('allow_enter_game');

    // 7. Player who ALREADY installed broken 1.0.1 gets 1-click update when stable is republished as 1.0.2 (ADR-008)
    const d7 = evaluateStartupUpdate(storage, '1.0.1', {
      isOnline: true,
      manifestResult: {
        ok: true,
        rawManifest: {
          latestVersion: '1.0.2',
          allowedVersions: ['1.0.0', '1.0.2'],
          recalledVersions: ['1.0.1'],
          downloadUrl: 'https://github.com/example/red-dress/releases/download/v1.0.2/red-dress.exe',
          sha256: 'stable002',
          releaseNotesVi: 'Khôi phục ổn định từ 1.0.0 dưới phiên bản 1.0.2',
        },
      },
    });
    expect(d7.status).toBe('update_required');
    if (d7.status === 'update_required') {
      expect(d7.targetVersion).toBe('1.0.2');
    }
    expect(applyUpdateOutcome(storage, '1.0.1', '1.0.2', true).status).toBe('allow_enter_game');
    expect(storage.loadRealSave()?.chapter).toBe('map3_night3');
  });
});
