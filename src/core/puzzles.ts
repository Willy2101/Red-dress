import { DEFAULT_BALANCE } from './balance.js';
import type {
  BalanceConfig,
  BreakerSwitchId,
  ExitDoor,
  FragmentId,
  NightRuntimeState,
} from './types.js';

export interface ActionResult {
  ok: boolean;
  messageVi: string;
  toastVi?: string;
}

const FRAGMENT_DISPLAY_NAMES: Record<FragmentId, string> = {
  frag_1: 'Mảnh ký ức (góc trên)',
  frag_2: 'Mảnh ký ức (giữa trang)',
  frag_3: 'Mảnh ký ức (mép dưới)',
};

const EXPECTED_BOARD_ORDER: readonly [FragmentId, FragmentId, FragmentId] = [
  'frag_1',
  'frag_2',
  'frag_3',
];

export function pickupMemoryFragment(
  runtime: NightRuntimeState,
  fragmentId: FragmentId,
): ActionResult {
  // Allowed even while being chased; never reveals total number of fragments
  if (runtime.save.inventory.memoryFragmentsCollected.includes(fragmentId)) {
    return { ok: false, messageVi: 'Bạn đã nhặt mẩu giấy này rồi.' };
  }

  runtime.save.inventory.memoryFragmentsCollected.push(fragmentId);
  runtime.hasUnsavedChanges = true;
  return {
    ok: true,
    messageVi: 'Đã nhặt một Mảnh ký ức.',
    toastVi: FRAGMENT_DISPLAY_NAMES[fragmentId],
  };
}

export function canOpenFragmentAssembly(runtime: NightRuntimeState): ActionResult {
  if (runtime.isBeingChased) {
    return { ok: false, messageVi: 'Đang bị truy đuổi — không thể mở tài liệu lúc này!' };
  }
  if (runtime.save.inventory.memoryFragmentsCollected.length < 3) {
    return { ok: false, messageVi: 'Chưa đủ mảnh giấy để ghép lại.' };
  }
  return { ok: true, messageVi: 'Đã mở bàn ghép Mảnh ký ức (Ma áo đỏ tạm dừng).' };
}

export function placeFragmentInSlot(
  runtime: NightRuntimeState,
  slotIndex: 0 | 1 | 2,
  fragmentId: FragmentId,
): ActionResult {
  const openCheck = canOpenFragmentAssembly(runtime);
  if (!openCheck.ok) return openCheck;

  const slots = runtime.save.inventory.fragmentBoardSlots;
  const existingIndex = slots.indexOf(fragmentId);
  if (existingIndex !== -1 && existingIndex !== slotIndex) {
    // Swap positions so player can freely rearrange wrong placements
    const displaced = slots[slotIndex];
    slots[slotIndex] = fragmentId;
    slots[existingIndex as 0 | 1 | 2] = displaced;
  } else {
    slots[slotIndex] = fragmentId;
  }

  runtime.hasUnsavedChanges = true;

  const isSolved =
    slots[0] === EXPECTED_BOARD_ORDER[0] &&
    slots[1] === EXPECTED_BOARD_ORDER[1] &&
    slots[2] === EXPECTED_BOARD_ORDER[2];

  if (isSolved) {
    runtime.save.inventory.fragmentsAssembled = true;
    return {
      ok: true,
      messageVi:
        'Đã ghép khớp cả ba Mảnh ký ức! Mặt sau hiện chỉ dẫn cố định: tủ đồ cũ của Cô Ba ở Khu Vệ sinh Đông Bắc.',
    };
  }

  return {
    ok: true,
    messageVi: 'Đã đặt mảnh vào ô. Bạn có thể đổi chỗ các mảnh hoặc đóng bảng giữ phần xếp dở.',
  };
}

export function pickupDestinyNotebook(runtime: NightRuntimeState): ActionResult {
  // Fixed location; ONLY obtainable after all 3 fragments are assembled
  if (!runtime.save.inventory.fragmentsAssembled) {
    return {
      ok: false,
      messageVi: 'Tủ đồ cũ bám bụi — Sang chưa thấy lý do gì để lục kỹ bên trong.',
    };
  }
  if (runtime.save.inventory.hasDestinyNotebook) {
    return { ok: false, messageVi: 'Bạn đã cầm Cuốn sổ định mệnh rồi.' };
  }

  runtime.save.inventory.hasDestinyNotebook = true;
  runtime.hasUnsavedChanges = true;
  return {
    ok: true,
    messageVi: 'Đã tìm thấy Cuốn sổ định mệnh!',
    toastVi: 'Cuốn sổ định mệnh',
  };
}

export function setComboLockDigits(
  runtime: NightRuntimeState,
  digits: [number, number, number],
  balance: BalanceConfig = DEFAULT_BALANCE,
): ActionResult {
  runtime.save.puzzles.comboLockDigits = [...digits] as [number, number, number];
  runtime.hasUnsavedChanges = true;

  const target = balance.puzzles.comboLockCode;
  if (digits[0] === target[0] && digits[1] === target[1] && digits[2] === target[2]) {
    runtime.save.puzzles.comboLockSolved = true;
    return { ok: true, messageVi: 'Khóa số tủ điện đã mở!' };
  }
  return {
    ok: false,
    messageVi: 'Khóa số chưa khớp. Số bạn xoay vẫn được giữ nguyên nếu thoát ra bằng Esc.',
  };
}

export function pullBreakerSwitch(
  runtime: NightRuntimeState,
  switchId: BreakerSwitchId,
  balance: BalanceConfig = DEFAULT_BALANCE,
): ActionResult {
  if (!runtime.save.puzzles.comboLockSolved) {
    return { ok: false, messageVi: 'Hộp cầu dao vẫn đang bị khóa bằng khóa số.' };
  }
  if (runtime.save.puzzles.breakerSolved) {
    return { ok: true, messageVi: 'Cầu dao đã giải xong; dùng công tắc chính để bật hoặc tắt điện.' };
  }

  const done = runtime.save.puzzles.breakerStepsDone;
  const expectedNext = balance.puzzles.breakerOrder[done.length];
  if (switchId !== expectedNext) {
    // Report wrong step WITHOUT wiping already-correct steps
    return {
      ok: false,
      messageVi: `Cần gạt ${switchId} chưa đúng thứ tự — các bước gạt đúng trước đó vẫn được giữ nguyên.`,
    };
  }

  done.push(switchId);
  runtime.hasUnsavedChanges = true;

  if (done.length === balance.puzzles.breakerOrder.length) {
    runtime.save.puzzles.breakerSolved = true;
    runtime.save.puzzles.powerEnabled = true;
    runtime.save.doors.mainDoorUnlocked = true;
    return {
      ok: true,
      messageVi:
        'Đã cấp điện lại cho các khu chính! Chốt điện Cửa chính đã mở và Két điện tử Phòng Chủ xưởng đã có nguồn.',
    };
  }

  return {
    ok: true,
    messageVi: `Đã gạt đúng cần ${switchId} (${done.length}/${balance.puzzles.breakerOrder.length}).`,
  };
}

export function toggleFactoryPower(runtime: NightRuntimeState): ActionResult {
  if (!runtime.save.puzzles.breakerSolved) {
    return { ok: false, messageVi: 'Chưa hoàn thành thứ tự cầu dao để bật/tắt nguồn điện.' };
  }
  // Toggling power off MUST NOT erase breaker progress or relock solved breaker
  runtime.save.puzzles.powerEnabled = !runtime.save.puzzles.powerEnabled;
  runtime.hasUnsavedChanges = true;
  return {
    ok: true,
    messageVi: runtime.save.puzzles.powerEnabled
      ? 'Đã bật lại điện các khu chính.'
      : 'Đã tắt điện để ẩn mình trong bóng tối (tiến độ cầu dao vẫn giữ nguyên).',
  };
}

export function inspectOrUnlockSafe(
  runtime: NightRuntimeState,
  codeAttempt?: string,
  balance: BalanceConfig = DEFAULT_BALANCE,
): ActionResult {
  if (runtime.save.puzzles.safeSolved) {
    return { ok: true, messageVi: 'Két đã mở và bạn đã lấy Chìa khóa Cổng phụ.' };
  }
  if (codeAttempt === undefined) {
    return {
      ok: false,
      messageVi: 'Có vẻ mình cần mật mã gì đó!',
    };
  }
  if (!runtime.save.puzzles.comboLockSolved || !runtime.save.puzzles.breakerSolved || !runtime.save.puzzles.powerEnabled) {
    return {
      ok: false,
      messageVi: 'Bảng số két điện tử chưa có nguồn — cần cấp điện ở Phòng Điện trước.',
    };
  }
  if (!runtime.save.inventory.hasDestinyNotebook) {
    return {
      ok: false,
      messageVi: 'Có vẻ mình cần mật mã gì đó! Sang chưa có manh mối nào về dãy số này.',
    };
  }
  if (codeAttempt !== balance.puzzles.safeCode) {
    return {
      ok: false,
      messageVi: 'Mật mã két không đúng.',
    };
  }

  runtime.save.puzzles.safeSolved = true;
  runtime.save.inventory.hasSideGateKey = true;
  runtime.hasUnsavedChanges = true;
  return {
    ok: true,
    messageVi: 'Két điện tử đã mở! Bạn lấy được Chìa khóa Cổng phụ.',
    toastVi: 'Chìa khóa Cổng phụ',
  };
}

export function unlockSideGate(runtime: NightRuntimeState): ActionResult {
  if (runtime.save.doors.sideGateUnlocked) {
    return { ok: true, messageVi: 'Cổng phụ đã mở khóa. Bấm «Rời xưởng» khi bạn sẵn sàng thoát.' };
  }
  if (!runtime.save.inventory.hasSideGateKey) {
    return { ok: false, messageVi: 'Cổng phụ đang khóa chặt — cần chìa khóa mới mở được.' };
  }
  if (
    !runtime.save.inventory.hasDestinyNotebook ||
    runtime.save.inventory.memoryFragmentsCollected.length < 3
  ) {
    return { ok: false, messageVi: 'Chưa đủ điều kiện mở Cổng phụ.' };
  }

  runtime.save.doors.sideGateUnlocked = true;
  runtime.hasUnsavedChanges = true;
  return {
    ok: true,
    messageVi: 'Đã mở khóa Cổng phụ! Mở cửa chưa kết thúc lượt — bấm «Rời xưởng» để thoát.',
  };
}

export function canLeaveThroughExit(
  runtime: NightRuntimeState,
  exitDoor: ExitDoor,
): ActionResult {
  if (runtime.inTutorialChase) {
    return { ok: false, messageVi: 'Hãy hoàn thành đoạn chạy và nấp đầu tiên trước!' };
  }
  if (exitDoor === 'main_door') {
    if (!runtime.save.doors.mainDoorUnlocked) {
      return {
        ok: false,
        messageVi: 'Cửa chính đang bị khóa chốt — Sang chưa rõ vì sao chưa mở được.',
      };
    }
    return { ok: true, messageVi: 'Sẵn sàng bấm «Rời xưởng» qua Cửa chính.' };
  }
  if (!runtime.save.doors.sideGateUnlocked) {
    return { ok: false, messageVi: 'Cổng phụ vẫn đang khóa — cần mở khóa trước khi rời xưởng.' };
  }
  return { ok: true, messageVi: 'Sẵn sàng bấm «Rời xưởng» qua Cổng phụ.' };
}
