import { describe, expect, it } from 'vitest';
import {
  computeHeartbeatIntensity,
  createGhostRuntime,
  getSubtleHerdingTargetRoom,
  notifyGhostPlayerEnteredHiding,
  tickGhostAI,
} from '../src/core/ai.js';
import {
  pickupDestinyNotebook,
  pickupMemoryFragment,
  placeFragmentInSlot,
} from '../src/core/puzzles.js';
import {
  createInitialSaveSlot,
  createNightRuntime,
  enterHidingSpot,
  enterSafeZone,
  exitHidingSpot,
  pressEsc,
  pressTab,
  tickPlayerSanity,
  tickPlayerStamina,
  toggleFlashlight,
} from '../src/core/state.js';

function makeNightRuntime(completedTutorial = true) {
  const save = createInitialSaveSlot('2026-12-03T15:00:00Z');
  save.chapter = 'map3_night3';
  save.dayProgress.tutorialChaseCompleted = completedTutorial;
  return createNightRuntime(save);
}

describe('Survival Rules & Red Dress Ghost AI', () => {
  it('enforces night stamina drain, exhaustion lock, and release-Shift-to-re-sprint rule', () => {
    const rt = makeNightRuntime(true);

    // Exhaust stamina completely
    const t1 = tickPlayerStamina(rt, { isMoving: true, shiftHeld: true, dtSec: 4 });
    expect(rt.stamina).toBe(0);
    expect(t1.playHeavyBreathing).toBe(true);
    expect(rt.staminaExhaustedLock).toBe(true);

    // Recover above threshold while STILL holding Shift -> cannot sprint yet
    const t2 = tickPlayerStamina(rt, { isMoving: false, shiftHeld: true, dtSec: 2 });
    expect(rt.stamina).toBeGreaterThanOrEqual(25);
    expect(t2.isSprinting).toBe(false);
    expect(rt.staminaExhaustedLock).toBe(true);

    // Release Shift, then hold Shift again -> can sprint
    tickPlayerStamina(rt, { isMoving: false, shiftHeld: false, dtSec: 0.1 });
    const t3 = tickPlayerStamina(rt, { isMoving: true, shiftHeld: true, dtSec: 0.2 });
    expect(t3.isSprinting).toBe(true);
  });

  it('drains sanity only during real chase, pauses during search, recovers on patrol, and protects tutorial chase', () => {
    const rtTut = makeNightRuntime(false);
    tickPlayerSanity(rtTut, 'chase', 5);
    expect(rtTut.sanity).toBe(100); // protected in tutorial

    const rt = makeNightRuntime(true);
    const chaseRes = tickPlayerSanity(rt, 'chase', 4);
    expect(chaseRes.highlightSanityBar).toBe(true);
    expect(rt.sanity).toBeLessThan(100);
    const afterChase = rt.sanity;

    tickPlayerSanity(rt, 'search', 3);
    expect(rt.sanity).toBe(afterChase); // stops draining during search

    tickPlayerSanity(rt, 'patrol', 3);
    expect(rt.sanity).toBeGreaterThan(afterChase); // recovers slowly after chase
  });

  it('auto-turns off flashlight when hiding, keeps it off on exit, and enforces layered Esc & Tab rules', () => {
    const rt = makeNightRuntime(true);
    rt.flashlightOn = true;
    enterHidingSpot(rt, 'hide_sewing_table');
    expect(rt.flashlightOn).toBe(false);
    expect(toggleFlashlight(rt)).toBe(false); // cannot turn on while hidden

    exitHidingSpot(rt, true);
    expect(rt.flashlightOn).toBe(false); // player must press F manually
    expect(toggleFlashlight(rt)).toBe(true);

    // Esc closes active puzzle before Pause Menu
    rt.activePuzzlePanel = 'combo_lock';
    expect(pressEsc(rt)).toBe('closed_puzzle');
    expect(pressEsc(rt)).toBe('open_pause_menu');

    // Tab locked during chase, pauses ghost outside chase
    rt.isBeingChased = true;
    expect(pressTab(rt).opened).toBe(false);
    expect(pressEsc(rt)).toBe('open_pause_menu'); // Pause works even during chase!

    rt.isBeingChased = false;
    const tabRes = pressTab(rt);
    expect(tabRes.opened).toBe(true);
    expect(tabRes.ghostShouldPause).toBe(true);
  });

  it('applies ghost hesitation, lit vision boost, sprint-only hearing, safe hiding, safe zone chase cut, and subtle herding', () => {
    const rt = makeNightRuntime(true);
    const ghost = createGhostRuntime('sewing_hall');

    // Heartbeat works even behind walls / patrolling
    expect(computeHeartbeatIntensity(130)).toBeCloseTo(0.5, 2);
    expect(computeHeartbeatIntensity(300)).toBe(0);

    // Flashlight on increases detection range beyond dark vision range (140px > 96px dark, <= 168px lit)
    rt.flashlightOn = false;
    let res = tickGhostAI(ghost, rt, {
      distanceToPlayerPx: 140,
      hasLineOfSight: true,
      playerInVisionCone: true,
      playerInPoweredLight: false,
      playerIsSprinting: false,
      playerRoomId: 'sewing_hall',
      dtSec: 0.2,
    });
    expect(res.state).toBe('patrol');

    rt.flashlightOn = true;
    res = tickGhostAI(ghost, rt, {
      distanceToPlayerPx: 140,
      hasLineOfSight: true,
      playerInVisionCone: true,
      playerInPoweredLight: false,
      playerIsSprinting: false,
      playerRoomId: 'sewing_hall',
      dtSec: 0.2,
    });
    expect(res.state).toBe('hesitate');

    // After hesitation beat, enters chase + herds toward first uncollected fragment (frag_1 -> sewing_hall)
    res = tickGhostAI(ghost, rt, {
      distanceToPlayerPx: 120,
      hasLineOfSight: true,
      playerInVisionCone: true,
      playerInPoweredLight: false,
      playerIsSprinting: false,
      playerRoomId: 'center_corridor',
      dtSec: 0.8,
    });
    expect(res.state).toBe('chase');
    expect(res.herdingTargetRoomId).toBe('sewing_hall');

    // Entering safe room cuts chase immediately
    const safeRes = enterSafeZone(rt);
    expect(safeRes.chaseCut).toBe(true);
    res = tickGhostAI(ghost, rt, {
      distanceToPlayerPx: 40,
      hasLineOfSight: false,
      playerInVisionCone: false,
      playerInPoweredLight: false,
      playerIsSprinting: false,
      playerRoomId: 'manager_room',
      dtSec: 0.2,
    });
    expect(res.state).toBe('patrol');
    expect(res.caughtPlayer).toBe(false);

    // Hiding out of sight prevents being caught even at close range
    rt.inSafeZone = false;
    enterHidingSpot(rt, 'hide_sewing_table');
    notifyGhostPlayerEnteredHiding(ghost, 'hide_sewing_table', false);
    res = tickGhostAI(ghost, rt, {
      distanceToPlayerPx: 10,
      hasLineOfSight: true,
      playerInVisionCone: true,
      playerInPoweredLight: false,
      playerIsSprinting: false,
      playerRoomId: 'sewing_hall',
      dtSec: 0.2,
    });
    expect(res.caughtPlayer).toBe(false);

    // If ghost SAW player enter hiding spot, close contact catches player
    notifyGhostPlayerEnteredHiding(ghost, 'hide_sewing_table', true);
    res = tickGhostAI(ghost, rt, {
      distanceToPlayerPx: 10,
      hasLineOfSight: true,
      playerInVisionCone: true,
      playerInPoweredLight: false,
      playerIsSprinting: false,
      playerRoomId: 'sewing_hall',
      dtSec: 0.2,
    });
    expect(res.caughtPlayer).toBe(true);
  });

  it('transitions subtle herding targets accurately across fragment/assembly/notebook stages', () => {
    const rt = makeNightRuntime(true);
    expect(getSubtleHerdingTargetRoom(rt)).toBe('sewing_hall'); // frag_1

    pickupMemoryFragment(rt, 'frag_1');
    expect(getSubtleHerdingTargetRoom(rt)).toBe('fabric_storage'); // frag_2

    pickupMemoryFragment(rt, 'frag_2');
    expect(getSubtleHerdingTargetRoom(rt)).toBe('owner_office'); // frag_3

    pickupMemoryFragment(rt, 'frag_3');
    // All 3 collected but NOT assembled => normal chase (null)
    expect(getSubtleHerdingTargetRoom(rt)).toBeNull();

    // Assembled, notebook not taken => herd toward restroom_old_storage
    placeFragmentInSlot(rt, 0, 'frag_1');
    placeFragmentInSlot(rt, 1, 'frag_2');
    placeFragmentInSlot(rt, 2, 'frag_3');
    expect(getSubtleHerdingTargetRoom(rt)).toBe('restroom_old_storage');

    // Notebook taken => normal chase (null)
    pickupDestinyNotebook(rt);
    expect(getSubtleHerdingTargetRoom(rt)).toBeNull();
  });
});
