import { describe, expect, it } from 'vitest';
import {
  canSkipCutscene,
  evaluateBadEnding,
  evaluateEscapeEnding,
  getVisibleEndingNames,
  resolveBrokenWindowCutsceneEnd,
} from '../src/core/endings.js';
import {
  canLeaveThroughExit,
  canOpenFragmentAssembly,
  inspectOrUnlockSafe,
  pickupDestinyNotebook,
  pickupMemoryFragment,
  placeFragmentInSlot,
  pullBreakerSwitch,
  setComboLockDigits,
  toggleFactoryPower,
  unlockSideGate,
} from '../src/core/puzzles.js';
import { createInitialSaveSlot, createNightRuntime } from '../src/core/state.js';

function makeNightRuntimeAfterTutorial() {
  const save = createInitialSaveSlot('2026-12-03T15:00:00Z');
  save.chapter = 'map3_night3';
  save.dayProgress.tutorialChaseCompleted = true;
  return createNightRuntime(save);
}

describe('Puzzles, Memory Fragments, Destiny Notebook & 5 Endings', () => {
  it('allows picking up fragments while chased and never exposes total fragment count', () => {
    const rt = makeNightRuntimeAfterTutorial();
    rt.isBeingChased = true;

    const res = pickupMemoryFragment(rt, 'frag_1');
    expect(res.ok).toBe(true);
    expect(res.toastVi).toBe('Mảnh ký ức (góc trên)');
    expect(res.toastVi).not.toMatch(/\/3|3 mảnh/);
  });

  it('requires all 3 fragments and not being chased to assemble, preserves partial board, and unlocks fixed notebook only after solved', () => {
    const rt = makeNightRuntimeAfterTutorial();
    pickupMemoryFragment(rt, 'frag_1');
    pickupMemoryFragment(rt, 'frag_2');

    expect(canOpenFragmentAssembly(rt).ok).toBe(false);
    expect(pickupDestinyNotebook(rt).ok).toBe(false);

    pickupMemoryFragment(rt, 'frag_3');
    rt.isBeingChased = true;
    expect(canOpenFragmentAssembly(rt).ok).toBe(false);

    rt.isBeingChased = false;
    expect(canOpenFragmentAssembly(rt).ok).toBe(true);

    // Wrong placement persists and can be swapped
    placeFragmentInSlot(rt, 0, 'frag_2');
    placeFragmentInSlot(rt, 1, 'frag_1');
    expect(rt.save.inventory.fragmentBoardSlots).toEqual(['frag_2', 'frag_1', null]);
    expect(rt.save.inventory.fragmentsAssembled).toBe(false);
    expect(pickupDestinyNotebook(rt).ok).toBe(false);

    // Swap into exact order
    placeFragmentInSlot(rt, 0, 'frag_1');
    placeFragmentInSlot(rt, 2, 'frag_3');
    expect(rt.save.inventory.fragmentsAssembled).toBe(true);

    // Fixed Destiny Notebook now obtainable
    const nb = pickupDestinyNotebook(rt);
    expect(nb.ok).toBe(true);
    expect(rt.save.inventory.hasDestinyNotebook).toBe(true);
  });

  it('preserves combo lock digits, keeps correct breaker steps on wrong pull, and preserves breaker progress when toggling power off', () => {
    const rt = makeNightRuntimeAfterTutorial();

    const wrongLock = setComboLockDigits(rt, [1, 1, 9]);
    expect(wrongLock.ok).toBe(false);
    expect(rt.save.puzzles.comboLockDigits).toEqual([1, 1, 9]);

    expect(pullBreakerSwitch(rt, 'III').ok).toBe(false); // locked by combo lock
    expect(setComboLockDigits(rt, [1, 1, 2]).ok).toBe(true);

    expect(pullBreakerSwitch(rt, 'III').ok).toBe(true);
    const wrongStep = pullBreakerSwitch(rt, 'II'); // old obsolete rule II->III->I must fail
    expect(wrongStep.ok).toBe(false);
    expect(rt.save.puzzles.breakerStepsDone).toEqual(['III']); // keeps correct step!

    expect(pullBreakerSwitch(rt, 'V').ok).toBe(true);
    expect(pullBreakerSwitch(rt, 'VIII').ok).toBe(true);
    expect(rt.save.puzzles.breakerSolved).toBe(true);
    expect(rt.save.puzzles.powerEnabled).toBe(true);
    expect(rt.save.doors.mainDoorUnlocked).toBe(true);

    // Toggle power off must NOT erase breaker progress
    toggleFactoryPower(rt);
    expect(rt.save.puzzles.powerEnabled).toBe(false);
    expect(rt.save.puzzles.breakerSolved).toBe(true);
    expect(rt.save.puzzles.breakerStepsDone).toEqual(['III', 'V', 'VIII']);
  });

  it('enforces safe line, power + notebook requirement, and explicit Rời xưởng for all 5 endings (ADR-002, ADR-003, ADR-004)', () => {
    // Bad ending
    const badCaught = evaluateBadEnding('caught');
    expect(badCaught.showToBeContinueScreen).toBe(false);
    expect(badCaught.buttonsVi).toEqual(['Trở về menu chính', 'Quay lại trước đó']);

    const badSanity = evaluateBadEnding('sanity_zero');
    expect(badSanity.endingId).toBe('bad_ending');
    expect(badSanity.variant).toBe('sanity_zero');

    // Main door 0 fragments => Thoát thân trong đêm
    const rt0 = makeNightRuntimeAfterTutorial();
    expect(inspectOrUnlockSafe(rt0).messageVi).toBe('Có vẻ mình cần mật mã gì đó!');
    setComboLockDigits(rt0, [1, 1, 2]);
    pullBreakerSwitch(rt0, 'III');
    pullBreakerSwitch(rt0, 'V');
    pullBreakerSwitch(rt0, 'VIII');
    expect(canLeaveThroughExit(rt0, 'main_door').ok).toBe(true);
    const e0 = evaluateEscapeEnding(rt0, 'main_door');
    expect(e0.endingId).toBe('thoat_than_trong_dem');
    expect(e0.showToBeContinueScreen).toBe(true);
    expect(e0.show2002WitnessFlashback).toBe(false);

    // Main door 1-2 fragments => Hồ sơ dang dở (ADR-004)
    pickupMemoryFragment(rt0, 'frag_1');
    const e1 = evaluateEscapeEnding(rt0, 'main_door');
    expect(e1.endingId).toBe('ho_so_dang_do');
    expect(e1.displayTitleVi).toBe('Hồ sơ dang dở');
    expect(e1.showToBeContinueScreen).toBe(true);

    // Main door 3 fragments without notebook => Chân tướng 1 (without_notebook)
    pickupMemoryFragment(rt0, 'frag_2');
    pickupMemoryFragment(rt0, 'frag_3');
    const e3NoNb = evaluateEscapeEnding(rt0, 'main_door');
    expect(e3NoNb.endingId).toBe('chan_tuong_1');
    expect(e3NoNb.variant).toBe('without_notebook');
    expect(e3NoNb.show2002WitnessFlashback).toBe(false);
    expect(e3NoNb.showToBeContinueScreen).toBe(true);

    // Main door 3 fragments WITH notebook => Chân tướng 1 (with_notebook, NO 2002 flashback per ADR-002)
    placeFragmentInSlot(rt0, 0, 'frag_1');
    placeFragmentInSlot(rt0, 1, 'frag_2');
    placeFragmentInSlot(rt0, 2, 'frag_3');
    pickupDestinyNotebook(rt0);
    const e3WithNb = evaluateEscapeEnding(rt0, 'main_door');
    expect(e3WithNb.endingId).toBe('chan_tuong_1');
    expect(e3WithNb.variant).toBe('with_notebook');
    expect(e3WithNb.show2002WitnessFlashback).toBe(false);
    expect(e3WithNb.showToBeContinueScreen).toBe(true);

    // Side gate => Chân tướng 2 (WITH exclusive 2002 witness flashback per ADR-002)
    expect(inspectOrUnlockSafe(rt0, '112358').ok).toBe(true);
    expect(unlockSideGate(rt0).ok).toBe(true);
    expect(canLeaveThroughExit(rt0, 'side_gate').ok).toBe(true);
    const eSide = evaluateEscapeEnding(rt0, 'side_gate');
    expect(eSide.endingId).toBe('chan_tuong_2');
    expect(eSide.show2002WitnessFlashback).toBe(true);
    expect(eSide.showToBeContinueScreen).toBe(true);
  });

  it('allows skipping only seen cutscenes, still enters tutorial chase after skipping broken window, and hides missing ending counts', () => {
    const history = {
      schemaVersion: 1 as const,
      unlockedEndings: ['thoat_than_trong_dem' as const],
      seenCutscenes: ['night3_window_break'],
    };

    expect(canSkipCutscene(history, 'night3_window_break')).toBe(true);
    expect(canSkipCutscene(history, 'day2_chu_bay_flashback')).toBe(false);
    expect(getVisibleEndingNames(history)).toEqual(['Thoát thân trong đêm']);

    const save = createInitialSaveSlot('2026-12-03T15:00:00Z');
    save.chapter = 'map3_night3';
    save.dayProgress.tutorialChaseCompleted = false;
    const rt = createNightRuntime(save);
    const res = resolveBrokenWindowCutsceneEnd(rt);
    expect(res.enterTutorialChase).toBe(true);
    expect(rt.inTutorialChase).toBe(true);
  });
});
