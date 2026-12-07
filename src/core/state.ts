import { DEFAULT_BALANCE } from './balance.js';
import type { BalanceConfig, NightRuntimeState, SaveSlot } from './types.js';

export function createInitialSaveSlot(nowIso = new Date().toISOString()): SaveSlot {
  return {
    schemaVersion: 1,
    savedAtIso: nowIso,
    checkpointId: 'map1_start',
    chapter: 'map1_ptit',
    savePointId: 'none',
    dayProgress: {
      day1CheckedStorage: false,
      day1CheckedSewing: false,
      day2MetChuBay: false,
      day2Eavesdropped: false,
      day3PreOutageChecked: false,
      tutorialChaseCompleted: false,
    },
    inventory: {
      memoryFragmentsCollected: [],
      fragmentBoardSlots: [null, null, null],
      fragmentsAssembled: false,
      hasDestinyNotebook: false,
      hasSideGateKey: false,
    },
    puzzles: {
      comboLockDigits: [0, 0, 0],
      comboLockSolved: false,
      breakerStepsDone: [],
      breakerSolved: false,
      powerEnabled: false,
      safeSolved: false,
    },
    doors: {
      mainDoorUnlocked: false,
      sideGateUnlocked: false,
    },
    notebookEntries: [],
  };
}

export function createNightRuntime(
  save: SaveSlot,
  options?: { qaMode?: boolean; balance?: BalanceConfig },
): NightRuntimeState {
  const balance = options?.balance ?? DEFAULT_BALANCE;
  const clonedSave: SaveSlot = structuredClone(save);
  return {
    save: clonedSave,
    currentRoomId: clonedSave.savePointId === 'save_checklist_manager' ? 'manager_room' : 'glass_corridor',
    flashlightOn: true,
    isHiding: false,
    hidingSpotId: null,
    inSafeZone: clonedSave.savePointId === 'save_checklist_manager',
    inTutorialChase: !clonedSave.dayProgress.tutorialChaseCompleted,
    isBeingChased: false,
    isTabOpen: false,
    activePuzzlePanel: null,
    // Always restore full sanity and stamina on night load
    sanity: balance.player.maxSanity,
    stamina: balance.player.maxStamina,
    staminaExhaustedLock: false,
    shiftReleasedSinceExhaustion: true,
    hasUnsavedChanges: false,
    qaMode: options?.qaMode ?? false,
    observedClues: [...clonedSave.notebookEntries],
  };
}

export interface MovementTickInput {
  isMoving: boolean;
  shiftHeld: boolean;
  dtSec: number;
}

export interface MovementTickOutput {
  effectiveSpeedPxPerSec: number;
  isSprinting: boolean;
  showStaminaBar: boolean;
  playHeavyBreathing: boolean;
}

export function tickPlayerStamina(
  runtime: NightRuntimeState,
  input: MovementTickInput,
  balance: BalanceConfig = DEFAULT_BALANCE,
): MovementTickOutput {
  if (!input.shiftHeld) {
    runtime.shiftReleasedSinceExhaustion = true;
  }

  // Only night chapter limits stamina
  if (runtime.save.chapter !== 'map3_night3') {
    const isSprinting = input.isMoving && input.shiftHeld;
    return {
      effectiveSpeedPxPerSec: isSprinting
        ? balance.player.sprintSpeedPxPerSec
        : input.isMoving
          ? balance.player.walkSpeedPxPerSec
          : 0,
      isSprinting,
      showStaminaBar: false,
      playHeavyBreathing: false,
    };
  }

  // Can sprint again only after recovering threshold AND releasing Shift once
  if (
    runtime.staminaExhaustedLock &&
    runtime.stamina >= balance.player.staminaReSprintThreshold &&
    runtime.shiftReleasedSinceExhaustion
  ) {
    runtime.staminaExhaustedLock = false;
  }

  const wantsSprint = input.isMoving && input.shiftHeld && !runtime.isHiding;
  const canSprint = wantsSprint && !runtime.staminaExhaustedLock && runtime.stamina > 0;

  if (canSprint) {
    runtime.stamina = Math.max(0, runtime.stamina - balance.player.staminaDrainPerSec * input.dtSec);
    if (runtime.stamina <= 0) {
      runtime.stamina = 0;
      runtime.staminaExhaustedLock = true;
      runtime.shiftReleasedSinceExhaustion = false;
    }
  } else {
    const recoveryRate = input.isMoving
      ? balance.player.staminaRecoverWalkPerSec
      : balance.player.staminaRecoverIdlePerSec;
    runtime.stamina = Math.min(
      balance.player.maxStamina,
      runtime.stamina + recoveryRate * input.dtSec,
    );
  }

  const isSprinting = canSprint && runtime.stamina > 0;
  return {
    effectiveSpeedPxPerSec: !input.isMoving
      ? 0
      : isSprinting
        ? balance.player.sprintSpeedPxPerSec
        : balance.player.walkSpeedPxPerSec,
    isSprinting,
    showStaminaBar: isSprinting || runtime.stamina < balance.player.maxStamina,
    playHeavyBreathing: runtime.stamina <= balance.player.lowStaminaBreathThreshold,
  };
}

export interface SanityTickOutput {
  sanityZeroTriggered: boolean;
  highlightSanityBar: boolean;
}

export function tickPlayerSanity(
  runtime: NightRuntimeState,
  ghostState: 'patrol' | 'hesitate' | 'chase' | 'search' | 'paused',
  dtSec: number,
  balance: BalanceConfig = DEFAULT_BALANCE,
): SanityTickOutput {
  // Tutorial chase protects player sanity
  if (runtime.inTutorialChase || ghostState === 'paused') {
    return { sanityZeroTriggered: false, highlightSanityBar: false };
  }

  if (ghostState === 'chase') {
    runtime.sanity = Math.max(0, runtime.sanity - balance.player.sanityDrainChasePerSec * dtSec);
    return {
      sanityZeroTriggered: runtime.sanity <= 0,
      highlightSanityBar: true,
    };
  }

  // Stops draining when ghost enters search; recovers slowly once back to patrol
  if (ghostState === 'patrol' && runtime.sanity < balance.player.maxSanity) {
    runtime.sanity = Math.min(
      balance.player.maxSanity,
      runtime.sanity + balance.player.sanityRecoverAfterChasePerSec * dtSec,
    );
  }

  return { sanityZeroTriggered: false, highlightSanityBar: false };
}

export function toggleFlashlight(runtime: NightRuntimeState): boolean {
  if (runtime.isHiding) {
    runtime.flashlightOn = false;
    return false;
  }
  runtime.flashlightOn = !runtime.flashlightOn;
  return runtime.flashlightOn;
}

export function enterHidingSpot(runtime: NightRuntimeState, spotId: string): void {
  runtime.isHiding = true;
  runtime.hidingSpotId = spotId;
  // Flashlight auto-turns off when hiding
  runtime.flashlightOn = false;
}

export function exitHidingSpot(
  runtime: NightRuntimeState,
  ghostHasPassedInTutorial = true,
): { allowed: boolean; messageVi?: string } {
  if (!runtime.isHiding) return { allowed: true };

  if (runtime.inTutorialChase && !ghostHasPassedInTutorial) {
    // Tutorial protection: remind player to stay hidden until ghost passes
    return {
      allowed: false,
      messageVi: 'Khoan đã! Ma áo đỏ vẫn còn sát bên ngoài — hãy nấp lại chờ tiếng bước chân đi qua.',
    };
  }

  runtime.isHiding = false;
  runtime.hidingSpotId = null;
  // Flashlight stays off on exit; player chooses whether to press F
  if (runtime.inTutorialChase && ghostHasPassedInTutorial) {
    runtime.inTutorialChase = false;
    runtime.isBeingChased = false;
    runtime.save.dayProgress.tutorialChaseCompleted = true;
    runtime.hasUnsavedChanges = true;
  }
  return { allowed: true };
}

export function enterSafeZone(runtime: NightRuntimeState): { chaseCut: boolean } {
  runtime.inSafeZone = true;
  runtime.currentRoomId = 'manager_room';
  const wasChased = runtime.isBeingChased;
  runtime.isBeingChased = false;
  return { chaseCut: wasChased };
}

export function leaveSafeZone(runtime: NightRuntimeState, nextRoomId: string): void {
  runtime.inSafeZone = false;
  runtime.currentRoomId = nextRoomId;
}

export function pressTab(runtime: NightRuntimeState): {
  opened: boolean;
  ghostShouldPause: boolean;
  noticeVi?: string;
} {
  if (runtime.isTabOpen) {
    runtime.isTabOpen = false;
    return { opened: false, ghostShouldPause: false };
  }
  if (runtime.isBeingChased) {
    return {
      opened: false,
      ghostShouldPause: false,
      noticeVi: 'Đang bị rượt — tạm khóa Danh sách & Tài liệu! Tiếp tục chạy tìm chỗ nấp hoặc lối thoát.',
    };
  }
  runtime.isTabOpen = true;
  return { opened: true, ghostShouldPause: true };
}

export function pressEsc(runtime: NightRuntimeState): 'closed_puzzle' | 'closed_tab' | 'open_pause_menu' {
  // Esc closes active puzzle panel FIRST; next Esc opens Pause Menu (even during chase)
  if (runtime.activePuzzlePanel !== null) {
    runtime.activePuzzlePanel = null;
    return 'closed_puzzle';
  }
  if (runtime.isTabOpen) {
    runtime.isTabOpen = false;
    return 'closed_tab';
  }
  return 'open_pause_menu';
}

export function getContextualHintVi(runtime: NightRuntimeState): string {
  // Non-spoiler step-by-step guidance based ONLY on Sang's observed objective/progress
  if (runtime.inTutorialChase) {
    return 'Chạy nhanh (giữ Shift) theo khúc cua trước mặt và nấp vào tủ nhân viên chờ ma đi qua.';
  }
  if (!runtime.save.puzzles.comboLockSolved) {
    return 'Phòng Điện ở cuối Hành lang Kính (Tây Bắc). Chú Bảy có nhắc tờ hướng dẫn khóa tủ điện để ở Phòng Quản lý hoặc chốt bảo vệ.';
  }
  if (!runtime.save.puzzles.breakerSolved) {
    return 'Hộp cầu dao đã mở nhưng chưa cấp điện. Hãy xem lại biển sơ đồ điện treo trong Khu Máy may để gạt đúng thứ tự.';
  }
  if (!runtime.save.doors.mainDoorUnlocked) {
    return 'Hãy hoàn tất cầu dao tại Phòng Điện để mở chốt điện Cửa chính.';
  }
  return 'Cửa chính phía Nam đã mở chốt điện — bạn có thể tới bấm «Rời xưởng» để thoát thân, hoặc kiểm tra lại những gì còn bỏ sót trong xưởng.';
}
