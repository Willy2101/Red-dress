import type { EndingId, EndingsHistory, ExitDoor, NightRuntimeState } from './types.js';

export interface EndingOutcome {
  endingId: EndingId;
  displayTitleVi: string;
  variant?: 'caught' | 'sanity_zero' | 'without_notebook' | 'with_notebook';
  show2002WitnessFlashback: boolean;
  showToBeContinueScreen: boolean;
  buttonsVi: readonly string[];
  summaryVi: string;
}

export const ENDING_DISPLAY_TITLES: Record<EndingId, string> = {
  bad_ending: 'Kết thúc xấu',
  thoat_than_trong_dem: 'Thoát thân trong đêm',
  ho_so_dang_do: 'Hồ sơ dang dở',
  chan_tuong_1: 'Chân tướng 1',
  chan_tuong_2: 'Chân tướng 2',
};

export function evaluateBadEnding(cause: 'caught' | 'sanity_zero'): EndingOutcome {
  return {
    endingId: 'bad_ending',
    displayTitleVi: ENDING_DISPLAY_TITLES.bad_ending,
    variant: cause,
    show2002WitnessFlashback: false,
    showToBeContinueScreen: false,
    buttonsVi: ['Trở về menu chính', 'Quay lại trước đó'],
    summaryVi:
      cause === 'caught'
        ? 'Ma áo đỏ áp sát và bắt được Sang.'
        : 'Tinh thần của Sang sụp đổ hoàn toàn trước cú hù.',
  };
}

export function evaluateEscapeEnding(
  runtime: NightRuntimeState,
  exitDoor: ExitDoor,
): EndingOutcome {
  const fragmentCount = runtime.save.inventory.memoryFragmentsCollected.length;
  const hasNotebook = runtime.save.inventory.hasDestinyNotebook;

  if (exitDoor === 'side_gate') {
    if (
      fragmentCount < 3 ||
      !runtime.save.inventory.fragmentsAssembled ||
      !hasNotebook ||
      !runtime.save.inventory.hasSideGateKey ||
      !runtime.save.doors.sideGateUnlocked
    ) {
      throw new Error('Không thể kích hoạt Chân tướng 2 khi thiếu điều kiện Cổng phụ.');
    }
    return {
      endingId: 'chan_tuong_2',
      displayTitleVi: ENDING_DISPLAY_TITLES.chan_tuong_2,
      variant: 'with_notebook',
      show2002WitnessFlashback: true, // ADR-002: exclusive to side gate
      showToBeContinueScreen: true, // ADR-003: all 4 escape endings
      buttonsVi: ['Về menu RED-DRESS'],
      summaryVi:
        'Thoát qua Cổng phụ với đủ 3 Mảnh ký ức và Cuốn sổ định mệnh; chiếu hồi tưởng năm 2002 từ góc nhìn nhân chứng, Sang giữ riêng sổ và ở lại xưởng tự tìm hiểu thêm.',
    };
  }

  // Main door escape branches (0..3 fragments)
  if (!runtime.save.doors.mainDoorUnlocked) {
    throw new Error('Cửa chính chưa mở khóa.');
  }

  if (fragmentCount === 0) {
    return {
      endingId: 'thoat_than_trong_dem',
      displayTitleVi: ENDING_DISPLAY_TITLES.thoat_than_trong_dem,
      show2002WitnessFlashback: false,
      showToBeContinueScreen: true,
      buttonsVi: ['Về menu RED-DRESS'],
      summaryVi:
        'Sang báo công an nhưng hiện trường trống; anh chỉ có lời kể, xin nghỉ lý do «cá nhân» và về thành phố.',
    };
  }

  if (fragmentCount === 1 || fragmentCount === 2) {
    return {
      endingId: 'ho_so_dang_do', // ADR-004: keep «Hồ sơ dang dở»
      displayTitleVi: ENDING_DISPLAY_TITLES.ho_so_dang_do,
      show2002WitnessFlashback: false,
      showToBeContinueScreen: true,
      buttonsVi: ['Về menu RED-DRESS'],
      summaryVi:
        'Công an nhận ra dấu của bộ hồ sơ cũ về vụ việc năm 2002, nhưng Sang chưa hiểu chuyện gì đã xảy ra nên xin nghỉ và về thành phố.',
    };
  }

  // fragmentCount === 3 via main door => Chân tướng 1
  if (hasNotebook) {
    return {
      endingId: 'chan_tuong_1',
      displayTitleVi: ENDING_DISPLAY_TITLES.chan_tuong_1,
      variant: 'with_notebook',
      show2002WitnessFlashback: false, // ADR-002: NO 2002 flashback on main door
      showToBeContinueScreen: true,
      buttonsVi: ['Về menu RED-DRESS'],
      summaryVi:
        'Đối chiếu 3 mảnh cho biết vụ «tai nạn» cũ; Sang giữ Cuốn sổ định mệnh, chỉ chiếu cảnh đọc sổ và quyết định ở lại xưởng để tìm hiểu thêm.',
    };
  }

  return {
    endingId: 'chan_tuong_1',
    displayTitleVi: ENDING_DISPLAY_TITLES.chan_tuong_1,
    variant: 'without_notebook',
    show2002WitnessFlashback: false,
    showToBeContinueScreen: true,
    buttonsVi: ['Về menu RED-DRESS'],
    summaryVi:
      'Đối chiếu 3 mảnh cho biết từng xảy ra «tai nạn», xưởng đóng cửa rồi đổi chủ; không có sổ nên Sang xin nghỉ và về thành phố.',
  };
}

export function canSkipCutscene(history: EndingsHistory, cutsceneId: string): boolean {
  return history.seenCutscenes.includes(cutsceneId);
}

export function resolveBrokenWindowCutsceneEnd(
  runtime: NightRuntimeState,
): { enterTutorialChase: boolean } {
  // Even if cutscene was skipped because it was seen before,
  // tutorial chase MUST still run if not completed in this playthrough
  if (!runtime.save.dayProgress.tutorialChaseCompleted) {
    runtime.inTutorialChase = true;
    runtime.isBeingChased = true;
    return { enterTutorialChase: true };
  }
  return { enterTutorialChase: false };
}

export function getVisibleEndingNames(history: EndingsHistory): string[] {
  // Menu list ONLY shows names of unlocked endings — never reveals missing count
  return history.unlockedEndings.map((id) => ENDING_DISPLAY_TITLES[id]);
}
