import { DEFAULT_BALANCE } from '../balance.js';
import {
  evaluateBadEnding,
  evaluateEscapeEnding,
  resolveBrokenWindowCutsceneEnd,
} from '../endings.js';
import {
  canLeaveThroughExit,
  inspectOrUnlockSafe,
  pickupDestinyNotebook,
  pickupMemoryFragment,
  placeFragmentInSlot,
  pullBreakerSwitch,
  setComboLockDigits,
  toggleFactoryPower,
  unlockSideGate,
} from '../puzzles.js';
import {
  createInitialSaveSlot,
  createNightRuntime,
  enterHidingSpot,
  enterSafeZone,
  exitHidingSpot,
  leaveSafeZone,
  tickPlayerStamina,
} from '../state.js';
import type { BalanceConfig, EndingId, FragmentId } from '../types.js';
import {
  createApprovedBranchingMap3Graph,
  findRoomContainingInteractable,
  findShortestRoomPath,
  type FactoryMapGraph,
  type RequiredInteractableId,
} from '../../maps/graph.js';
import { validateFactoryMapGraph } from '../../maps/validator.js';

export type SimulationScenario =
  | 'bad_ending_caught'
  | 'bad_ending_sanity'
  | 'thoat_than_trong_dem'
  | 'ho_so_dang_do'
  | 'chan_tuong_1_no_notebook'
  | 'chan_tuong_1_with_notebook'
  | 'chan_tuong_2';

export interface SimulationSummary {
  totalRuns: number;
  passedRuns: number;
  softLocks: number;
  mapValidationValid: boolean;
  endingCounts: Record<EndingId, number>;
  scenarioPassCounts: Record<SimulationScenario, number>;
  optionalDialoguesSkipped: true;
  failures: string[];
}

function createMulberry32(seed: number): () => number {
  let state = seed >>> 0;
  return () => {
    state += 0x6d2b79f5;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t ^= t + Math.imul(t ^ (t >>> 7), 61 | t);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function walkToInteractable(
  graph: FactoryMapGraph,
  currentRoomId: string,
  targetInteractable: RequiredInteractableId,
  rng: () => number,
): { reached: boolean; nextRoomId: string; steps: number } {
  const goalRoom = findRoomContainingInteractable(graph, targetInteractable);
  if (!goalRoom) {
    return { reached: false, nextRoomId: currentRoomId, steps: 0 };
  }

  let cursor = currentRoomId;
  let steps = 0;

  // Inject realistic player wandering (1-2 random neighbor detours) before heading straight to goal
  const detours = Math.floor(rng() * 3);
  for (let d = 0; d < detours; d++) {
    const node = graph.rooms[cursor];
    if (!node || node.neighbors.length === 0) break;
    const pick = node.neighbors[Math.floor(rng() * node.neighbors.length)]!;
    cursor = pick;
    steps++;
  }

  const shortest = findShortestRoomPath(graph, cursor, goalRoom);
  if (!shortest) {
    return { reached: false, nextRoomId: cursor, steps };
  }
  return {
    reached: true,
    nextRoomId: goalRoom,
    steps: steps + Math.max(0, shortest.length - 1),
  };
}

function runSingleSimulation(
  graph: FactoryMapGraph,
  scenario: SimulationScenario,
  rng: () => number,
  balance: BalanceConfig,
): { ok: true; endingId: EndingId } | { ok: false; reason: string } {
  // 1. Start at Night 3 with ZERO optional daytime dialogues completed
  const save = createInitialSaveSlot('2026-12-03T15:00:00Z');
  save.chapter = 'map3_night3';
  save.checkpointId = 'day3_pre_outage_saved';
  save.savePointId = 'save_checklist_manager';
  save.dayProgress.day1CheckedStorage = true;
  save.dayProgress.day1CheckedSewing = true;
  save.dayProgress.day2MetChuBay = true;
  save.dayProgress.day2Eavesdropped = true;
  save.dayProgress.day3PreOutageChecked = true;
  // Mandatory handover entries ONLY (no optional NPC dialogue clues)
  save.notebookEntries = ['chu_bay_handover_power', 'chu_bay_warning_light'];

  const runtime = createNightRuntime(save, { balance });

  // 2. Broken window cutscene -> protected tutorial chase + hiding
  const cutEnd = resolveBrokenWindowCutsceneEnd(runtime);
  if (!cutEnd.enterTutorialChase) {
    return { ok: false, reason: 'Không vào được đoạn rượt tập sau cảnh vỡ kính.' };
  }

  // Simulate sprinting from broken window to tutorial locker using real stamina rule
  const sprintTimeSec = graph.tutorialWindowBreakDistancePx / balance.player.sprintSpeedPxPerSec;
  const sprintTick = tickPlayerStamina(
    runtime,
    { isMoving: true, shiftHeld: true, dtSec: sprintTimeSec },
    balance,
  );
  if (!sprintTick.isSprinting || runtime.stamina <= 0) {
    return { ok: false, reason: 'Cạn sức chạy trước khi tới khúc cua tủ nấp tập.' };
  }

  enterHidingSpot(runtime, 'hide_tutorial_locker');
  // Test early exit protection during tutorial
  const earlyExit = exitHidingSpot(runtime, false);
  if (earlyExit.allowed) {
    return { ok: false, reason: 'Đoạn tập không chặn ra tủ sớm trước khi ma đi qua.' };
  }
  const doneExit = exitHidingSpot(runtime, true);
  if (!doneExit.allowed || runtime.inTutorialChase) {
    return { ok: false, reason: 'Không thoát được đoạn tập sau khi ma đi qua.' };
  }

  runtime.currentRoomId = 'glass_corridor';

  // 3. Bad ending paths
  if (scenario === 'bad_ending_caught') {
    const out = evaluateBadEnding('caught');
    return { ok: true, endingId: out.endingId };
  }
  if (scenario === 'bad_ending_sanity') {
    const out = evaluateBadEnding('sanity_zero');
    return { ok: true, endingId: out.endingId };
  }

  // Helper to move to an interactable cleanly
  const move = (target: RequiredInteractableId): boolean => {
    const res = walkToInteractable(graph, runtime.currentRoomId, target, rng);
    if (!res.reached) return false;
    runtime.currentRoomId = res.nextRoomId;
    return true;
  };

  // Randomly visit safe zone Manager Room mid-run to prove chase cut + save point reachability
  if (rng() > 0.4) {
    if (!move('save_checklist_manager')) return { ok: false, reason: 'Không tới được Phòng Quản lý.' };
    enterSafeZone(runtime);
    leaveSafeZone(runtime, 'south_west_junction');
  }

  // 4. Collect fragments according to scenario (randomized pickup order!)
  const allFrags: FragmentId[] = ['frag_1', 'frag_2', 'frag_3'];
  const shuffledFrags = [...allFrags].sort(() => rng() - 0.5);
  let targetFragments: FragmentId[] = [];

  if (scenario === 'thoat_than_trong_dem') {
    targetFragments = [];
  } else if (scenario === 'ho_so_dang_do') {
    const count = rng() < 0.5 ? 1 : 2;
    targetFragments = shuffledFrags.slice(0, count);
  } else {
    targetFragments = shuffledFrags;
  }

  for (const fragId of targetFragments) {
    const mapInteractable = `clue_${fragId}` as RequiredInteractableId;
    if (!move(mapInteractable)) return { ok: false, reason: `Không tìm thấy đường tới ${mapInteractable}.` };
    const pickRes = pickupMemoryFragment(runtime, fragId);
    if (!pickRes.ok) return { ok: false, reason: `Không nhặt được ${fragId}.` };
  }

  // 5. Assemble 3 fragments & grab Destiny Notebook if required by scenario
  const needsNotebook = scenario === 'chan_tuong_1_with_notebook' || scenario === 'chan_tuong_2';
  if (needsNotebook) {
    // Test wrong placement + swap before correct assembly
    placeFragmentInSlot(runtime, 0, 'frag_3');
    placeFragmentInSlot(runtime, 1, 'frag_1');
    placeFragmentInSlot(runtime, 2, 'frag_2');
    placeFragmentInSlot(runtime, 0, 'frag_1');
    placeFragmentInSlot(runtime, 1, 'frag_2');
    placeFragmentInSlot(runtime, 2, 'frag_3');
    if (!runtime.save.inventory.fragmentsAssembled) {
      return { ok: false, reason: 'Ghép đúng 3 Mảnh ký ức nhưng không mở khóa mặt sau.' };
    }
    if (!move('clue_destiny_notebook')) {
      return { ok: false, reason: 'Không tới được tủ đồ cũ chứa Cuốn sổ định mệnh.' };
    }
    const nbRes = pickupDestinyNotebook(runtime);
    if (!nbRes.ok) return { ok: false, reason: 'Không lấy được Cuốn sổ định mệnh sau khi ghép 3 mảnh.' };
  }

  // 6. Read mandatory clues (from fixed objects in factory, zero optional NPC talk) & solve Electrical Room
  if (!move('clue_note_power_code')) return { ok: false, reason: 'Không tới được tờ hướng dẫn khóa điện.' };
  if (!move('clue_note_breaker_order')) return { ok: false, reason: 'Không tới được biển sơ đồ cầu dao.' };
  if (!move('puzzle_combo_lock')) return { ok: false, reason: 'Không tới được Phòng Điện.' };

  const lockRes = setComboLockDigits(runtime, balance.puzzles.comboLockCode, balance);
  if (!lockRes.ok) return { ok: false, reason: 'Không mở được Khóa số Phòng Điện.' };

  // Test wrong breaker step does not wipe correct progress
  pullBreakerSwitch(runtime, 'I', balance);
  for (const step of balance.puzzles.breakerOrder) {
    const bRes = pullBreakerSwitch(runtime, step, balance);
    if (!bRes.ok) return { ok: false, reason: `Gạt cầu dao ${step} thất bại.` };
  }

  // Optionally toggle power off and back on to verify breaker stays solved
  if (rng() > 0.5) {
    toggleFactoryPower(runtime);
    if (!runtime.save.puzzles.breakerSolved) {
      return { ok: false, reason: 'Tắt điện làm mất tiến độ cầu dao.' };
    }
    toggleFactoryPower(runtime);
  }

  // 7. Exit through Main Door or Side Gate
  if (scenario === 'chan_tuong_2') {
    if (!move('puzzle_safe')) return { ok: false, reason: 'Không tới được Két điện tử Phòng Chủ xưởng.' };
    const safeRes = inspectOrUnlockSafe(runtime, balance.puzzles.safeCode, balance);
    if (!safeRes.ok) return { ok: false, reason: `Mở két thất bại: ${safeRes.messageVi}` };

    if (!move('door_side_gate')) return { ok: false, reason: 'Không tới được Cổng phụ.' };
    const gateRes = unlockSideGate(runtime);
    if (!gateRes.ok) return { ok: false, reason: `Mở Cổng phụ thất bại: ${gateRes.messageVi}` };

    const leaveCheck = canLeaveThroughExit(runtime, 'side_gate');
    if (!leaveCheck.ok) return { ok: false, reason: leaveCheck.messageVi };

    const ending = evaluateEscapeEnding(runtime, 'side_gate');
    if (!ending.show2002WitnessFlashback || !ending.showToBeContinueScreen) {
      return { ok: false, reason: 'Chân tướng 2 thiếu hồi tưởng 2002 hoặc màn to be continue...' };
    }
    return { ok: true, endingId: ending.endingId };
  }

  // Main door escape
  if (!move('door_main')) return { ok: false, reason: 'Không tới được Cửa chính.' };
  const leaveCheck = canLeaveThroughExit(runtime, 'main_door');
  if (!leaveCheck.ok) return { ok: false, reason: leaveCheck.messageVi };

  const ending = evaluateEscapeEnding(runtime, 'main_door');
  if (ending.show2002WitnessFlashback) {
    return { ok: false, reason: 'Cửa chính không được chiếu hồi tưởng năm 2002 (ADR-002).' };
  }
  if (!ending.showToBeContinueScreen) {
    return { ok: false, reason: 'Nhánh thoát cửa chính thiếu màn to be continue... (ADR-003).' };
  }
  return { ok: true, endingId: ending.endingId };
}

export function runReachabilitySimulationSuite(options?: {
  runsPerScenario?: number;
  seed?: number;
  graph?: FactoryMapGraph;
  balance?: BalanceConfig;
}): SimulationSummary {
  const runsPerScenario = options?.runsPerScenario ?? 80;
  const seed = options?.seed ?? 20051203;
  const graph = options?.graph ?? createApprovedBranchingMap3Graph();
  const balance = options?.balance ?? DEFAULT_BALANCE;

  const validation = validateFactoryMapGraph(graph, balance);
  const rng = createMulberry32(seed);

  const scenarios: readonly SimulationScenario[] = [
    'bad_ending_caught',
    'bad_ending_sanity',
    'thoat_than_trong_dem',
    'ho_so_dang_do',
    'chan_tuong_1_no_notebook',
    'chan_tuong_1_with_notebook',
    'chan_tuong_2',
  ];

  const endingCounts: Record<EndingId, number> = {
    bad_ending: 0,
    thoat_than_trong_dem: 0,
    ho_so_dang_do: 0,
    chan_tuong_1: 0,
    chan_tuong_2: 0,
  };
  const scenarioPassCounts: Record<SimulationScenario, number> = {
    bad_ending_caught: 0,
    bad_ending_sanity: 0,
    thoat_than_trong_dem: 0,
    ho_so_dang_do: 0,
    chan_tuong_1_no_notebook: 0,
    chan_tuong_1_with_notebook: 0,
    chan_tuong_2: 0,
  };

  const failures: string[] = [];
  if (!validation.valid) {
    failures.push(...validation.errors);
  }

  let totalRuns = 0;
  let passedRuns = 0;

  for (const scenario of scenarios) {
    for (let i = 0; i < runsPerScenario; i++) {
      totalRuns++;
      const res = runSingleSimulation(graph, scenario, rng, balance);
      if (res.ok) {
        passedRuns++;
        endingCounts[res.endingId]++;
        scenarioPassCounts[scenario]++;
      } else {
        failures.push(`[${scenario} #${i + 1}] ${res.reason}`);
      }
    }
  }

  return {
    totalRuns,
    passedRuns,
    softLocks: totalRuns - passedRuns,
    mapValidationValid: validation.valid,
    endingCounts,
    scenarioPassCounts,
    optionalDialoguesSkipped: true,
    failures,
  };
}
