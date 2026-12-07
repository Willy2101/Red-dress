import type Phaser from 'phaser';
import { buildQaStageSave, QA_STAGES, type QaStageId } from '../core/qa-jump.js';
import { createInitialSaveSlot } from '../core/state.js';
import type { EndingId, SaveSlot } from '../core/types.js';
import type { LocalStorageService } from '../platform/storage.js';
import type { SoundEngine } from './audio/SoundEngine.js';
import type { UIOverlay } from './ui/UIOverlay.js';

export class GameAppContext {
  activeSave: SaveSlot = createInitialSaveSlot();
  hasUnsavedChanges = false;
  qaMode = false;
  readonly qaMenuEnabled: boolean;
  game: Phaser.Game | null = null;
  ui!: UIOverlay;

  constructor(
    readonly storage: LocalStorageService,
    readonly sound: SoundEngine,
    qaMenuEnabled = false,
  ) {
    this.qaMenuEnabled = qaMenuEnabled;
  }

  syncUiContext(hintTextVi?: string): void {
    this.ui.setContext({
      save: this.activeSave,
      hasRealSaveOnDisk: this.storage.loadRealSave() !== null,
      hasUnsavedChanges: this.hasUnsavedChanges,
      qaMode: this.qaMode,
      qaMenuEnabled: this.qaMenuEnabled,
      settings: this.storage.loadSettings(),
      history: this.storage.loadEndingsHistory(),
      ...(hintTextVi !== undefined ? { hintTextVi } : {}),
    });
  }

  startNewGame(): void {
    // New Game preserves old save until explicit overwrite confirmation!
    this.qaMode = false;
    this.activeSave = createInitialSaveSlot();
    this.hasUnsavedChanges = false;
    this.sound.fadeOutTitleBgm(1000);
    this.syncUiContext('Bấm E để nghe cuộc gọi từ Tiến.');
    this.game?.scene.start('map1_ptit');
  }

  continueSavedGame(): void {
    const saved = this.storage.loadRealSave();
    if (!saved) return;
    this.qaMode = false;
    this.activeSave = structuredClone(saved);
    this.hasUnsavedChanges = false;
    this.sound.fadeOutTitleBgm(1000);
    this.syncUiContext();
    this.startSceneForChapter(saved.chapter);
  }

  jumpToQaStage(stageId: QaStageId): void {
    // ADR-007: isolated qaMode using qa_temp_slot.json only
    this.qaMode = true;
    const stage = QA_STAGES.find((s) => s.id === stageId);
    if (!stage) return;
    this.activeSave = buildQaStageSave(stageId);
    this.storage.saveRealSlot(this.activeSave, { confirmOverwrite: true, qaMode: true });
    this.hasUnsavedChanges = false;
    this.sound.fadeOutTitleBgm(600);
    this.syncUiContext();
    this.game?.scene.start(stage.sceneKey);
  }

  reloadLatestCheckpointAfterBadEnding(): void {
    const loaded = this.qaMode ? this.storage.loadQaTempSlot() : this.storage.loadRealSave();
    if (!loaded) {
      this.returnToTitle();
      return;
    }
    this.activeSave = structuredClone(loaded);
    this.hasUnsavedChanges = false;
    this.syncUiContext();
    this.startSceneForChapter(loaded.chapter);
  }

  private startSceneForChapter(chapter: SaveSlot['chapter']): void {
    if (chapter === 'map1_ptit') {
      this.game?.scene.start('map1_ptit');
    } else if (chapter === 'map2_bus_gate') {
      this.game?.scene.start('map2_gate');
    } else if (chapter === 'map3_night3') {
      this.game?.scene.start('map3_night');
    } else {
      this.game?.scene.start('map3_day');
    }
  }

  recordSeenCutscene(cutsceneId: string): void {
    this.storage.recordEndingAndCutscene({ cutsceneId, qaMode: this.qaMode });
    this.syncUiContext();
  }

  recordUnlockedEnding(endingId: EndingId): void {
    this.storage.recordEndingAndCutscene({ endingId, qaMode: this.qaMode });
    this.syncUiContext();
  }

  saveProgressWithConfirm(onDone?: (saved: boolean) => void): void {
    // In QA mode, write directly to isolated qa_temp_slot.json without touching real save
    if (this.qaMode) {
      this.activeSave.savedAtIso = new Date().toISOString();
      const res = this.storage.saveRealSlot(this.activeSave, {
        confirmOverwrite: true,
        qaMode: true,
      });
      if (res.saved) {
        this.hasUnsavedChanges = false;
        this.sound.playChime();
      }
      this.syncUiContext();
      this.ui.showToast('Đã lưu vào ngăn kiểm thử tạm (ô lưu thật giữ nguyên).');
      onDone?.(res.saved);
      return;
    }

    const hasExisting = this.storage.loadRealSave() !== null;
    const doSave = (confirmOverwrite: boolean) => {
      this.activeSave.savedAtIso = new Date().toISOString();
      const res = this.storage.saveRealSlot(this.activeSave, {
        confirmOverwrite,
        qaMode: false,
      });
      if (res.saved) {
        this.hasUnsavedChanges = false;
        this.sound.playChime();
        this.ui.showToast('Đã lưu vào Danh sách hàng hóa.');
      }
      this.syncUiContext();
      onDone?.(res.saved);
    };

    if (!hasExisting) {
      doSave(true);
      return;
    }

    this.ui.showChoiceModal({
      titleVi: 'XÁC NHẬN GHI ĐÈ Ô LƯU',
      bodyVi:
        'Bạn đã có một bản lưu Danh sách hàng hóa trước đó. Bạn muốn ghi đè tiến độ mới lên ô lưu này không?',
      choices: [
        { labelVi: 'Hủy, giữ bản lưu cũ', onPick: () => onDone?.(false) },
        { labelVi: 'Xác nhận ghi đè & Lưu', primary: true, onPick: () => doSave(true) },
      ],
    });
  }

  returnToTitle(): void {
    this.sound.stopPhoneRingImmediately();
    this.sound.stopRainAmbience();
    const active = this.game?.scene.getScenes(true) ?? [];
    for (const s of active) {
      if (s.sys.settings.key !== 'title') {
        s.scene.stop();
      }
    }
    this.game?.scene.start('title');
  }
}
