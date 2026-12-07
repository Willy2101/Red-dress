import { createInitialSaveSlot } from './state.js';
import type { SaveSlot } from './types.js';

export type QaStageId =
  | 'stage1_ptit'
  | 'stage2_bus_gate'
  | 'stage3_day1'
  | 'stage4_day2'
  | 'stage5_night3';

export interface QaStageDefinition {
  id: QaStageId;
  labelVi: string;
  sceneKey: 'map1_ptit' | 'map2_gate' | 'map3_day' | 'map3_night';
}

export const QA_STAGES: readonly QaStageDefinition[] = [
  { id: 'stage1_ptit', labelVi: '1. PTIT (Lễ tốt nghiệp 2005)', sceneKey: 'map1_ptit' },
  { id: 'stage2_bus_gate', labelVi: '2. Bến xe & Nhận việc cổng xưởng', sceneKey: 'map2_gate' },
  { id: 'stage3_day1', labelVi: '3. Xưởng Ngày 1 (Kiểm kê)', sceneKey: 'map3_day' },
  { id: 'stage4_day2', labelVi: '4. Xưởng Ngày 2 (Chú Bảy & Nghe lỏm)', sceneKey: 'map3_day' },
  { id: 'stage5_night3', labelVi: '5. Đêm Ngày 3 (Sinh tồn & Giải đố)', sceneKey: 'map3_night' },
];

/**
 * Builds an isolated starting SaveSlot for the internal 5-stage QA Jump Menu.
 * Always paired with qaMode=true so real save_slot.json & endings_history.json are untouched (ADR-007).
 */
export function buildQaStageSave(stageId: QaStageId, nowIso = new Date().toISOString()): SaveSlot {
  const save = createInitialSaveSlot(nowIso);

  if (stageId === 'stage1_ptit') {
    save.chapter = 'map1_ptit';
    save.checkpointId = 'qa_stage1_ptit';
    return save;
  }

  if (stageId === 'stage2_bus_gate') {
    save.chapter = 'map2_bus_gate';
    save.checkpointId = 'qa_stage2_bus_gate';
    return save;
  }

  if (stageId === 'stage3_day1') {
    save.chapter = 'map3_day1';
    save.checkpointId = 'qa_stage3_day1';
    return save;
  }

  if (stageId === 'stage4_day2') {
    save.chapter = 'map3_day2';
    save.checkpointId = 'qa_stage4_day2';
    save.dayProgress.day1CheckedSewing = true;
    save.dayProgress.day1CheckedStorage = true;
    return save;
  }

  // stage5_night3
  save.chapter = 'map3_night3';
  save.checkpointId = 'qa_stage5_night3_pre_outage';
  save.savePointId = 'save_checklist_manager';
  save.dayProgress.day1CheckedSewing = true;
  save.dayProgress.day1CheckedStorage = true;
  save.dayProgress.day2MetChuBay = true;
  save.dayProgress.day2Eavesdropped = true;
  save.dayProgress.day3PreOutageChecked = true;
  save.dayProgress.tutorialChaseCompleted = false;
  save.notebookEntries = [
    'Phòng Điện nằm ở cuối Hành lang Kính (góc Tây Bắc), có khóa số & cầu dao.',
    'Tờ hướng dẫn mở khóa điện để ở Chốt Chú Bảy; sơ đồ thứ tự cầu dao treo ở Khu Máy may.',
    'Chú Bảy dặn: ánh đèn mạnh dễ làm lộ vị trí người trong đêm — nhớ đề phòng.',
  ];
  return save;
}
