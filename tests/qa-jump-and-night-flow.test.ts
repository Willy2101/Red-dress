import { describe, expect, it } from 'vitest';
import { buildQaStageSave, QA_STAGES } from '../src/core/qa-jump.js';
import { createInitialSaveSlot, createNightRuntime } from '../src/core/state.js';
import {
  LocalStorageService,
  MemoryFileStore,
  STORAGE_FILES,
} from '../src/platform/storage.js';

describe('Chặng 3 — Internal 5-Stage QA Jump Menu & Night 3 Safe Reload', () => {
  it('defines exactly 5 QA stages matching REQUIREMENTS.md and constructs valid starting saves', () => {
    expect(QA_STAGES).toHaveLength(5);
    expect(QA_STAGES.map((s) => s.id)).toEqual([
      'stage1_ptit',
      'stage2_bus_gate',
      'stage3_day1',
      'stage4_day2',
      'stage5_night3',
    ]);

    const nightSave = buildQaStageSave('stage5_night3', '2026-12-07T13:00:00Z');
    expect(nightSave.chapter).toBe('map3_night3');
    expect(nightSave.savePointId).toBe('save_checklist_manager');
    expect(nightSave.dayProgress.day3PreOutageChecked).toBe(true);
    expect(nightSave.dayProgress.tutorialChaseCompleted).toBe(false);
    expect(nightSave.notebookEntries.length).toBeGreaterThanOrEqual(3);
  });

  it('keeps real save_slot.json and endings_history.json byte-identical across all 5 QA stage jumps', () => {
    const mem = new MemoryFileStore();
    const storage = new LocalStorageService(mem);

    const realSave = createInitialSaveSlot('2026-12-07T10:00:00Z');
    realSave.chapter = 'map3_day1';
    realSave.dayProgress.day1CheckedSewing = true;
    storage.saveRealSlot(realSave, { confirmOverwrite: true, qaMode: false });
    storage.recordEndingAndCutscene({
      endingId: 'ho_so_dang_do',
      cutsceneId: 'map1_call',
      qaMode: false,
    });

    const realSaveBefore = mem.read(STORAGE_FILES.realSave);
    const endingsBefore = mem.read(STORAGE_FILES.endingsHistory);

    for (const stage of QA_STAGES) {
      const qaSave = buildQaStageSave(stage.id);
      expect(storage.saveRealSlot(qaSave, { confirmOverwrite: true, qaMode: true }).saved).toBe(true);
      expect(
        storage.recordEndingAndCutscene({
          endingId: 'chan_tuong_2',
          cutsceneId: 'night3_window_break',
          qaMode: true,
        }).recorded,
      ).toBe(false);
    }

    expect(mem.read(STORAGE_FILES.realSave)).toBe(realSaveBefore);
    expect(mem.read(STORAGE_FILES.endingsHistory)).toBe(endingsBefore);
    expect(storage.loadQaTempSlot()?.chapter).toBe('map3_night3');
  });

  it('restores full sanity (100%) and stamina (100%) when loading a Night 3 Manager Room save', () => {
    const nightSave = buildQaStageSave('stage5_night3');
    nightSave.dayProgress.tutorialChaseCompleted = true;
    nightSave.puzzles.comboLockSolved = true;

    const rt = createNightRuntime(nightSave, { qaMode: false });
    expect(rt.sanity).toBe(100);
    expect(rt.stamina).toBe(100);
    expect(rt.inSafeZone).toBe(true);
    expect(rt.currentRoomId).toBe('manager_room');
    expect(rt.save.puzzles.comboLockSolved).toBe(true);
  });
});
