import {
  EndingsHistorySchema,
  SaveSlotSchema,
  SettingsSchema,
  UpdaterStateSchema,
  type EndingId,
  type EndingsHistory,
  type SaveSlot,
  type Settings,
  type UpdaterState,
} from '../core/types.js';

export interface KeyValueFileStore {
  read(filename: string): string | null;
  write(filename: string, content: string): void;
  delete(filename: string): void;
}

export class MemoryFileStore implements KeyValueFileStore {
  private readonly files = new Map<string, string>();

  read(filename: string): string | null {
    return this.files.get(filename) ?? null;
  }

  write(filename: string, content: string): void {
    this.files.set(filename, content);
  }

  delete(filename: string): void {
    this.files.delete(filename);
  }

  snapshot(): Record<string, string> {
    return Object.fromEntries(this.files.entries());
  }
}

export const STORAGE_FILES = {
  realSave: 'save_slot.json',
  endingsHistory: 'endings_history.json',
  settings: 'settings.json',
  updaterState: 'updater_state.json',
  qaTempSlot: 'qa_temp_slot.json',
} as const;

export const DEFAULT_SETTINGS: Settings = {
  schemaVersion: 1,
  displayMode: 'fullscreen',
  volume: { master: 0.8, music: 0.7, sfx: 0.85 },
};

export const DEFAULT_ENDINGS_HISTORY: EndingsHistory = {
  schemaVersion: 1,
  unlockedEndings: [],
  seenCutscenes: [],
};

export function createDefaultUpdaterState(installedVersion: string): UpdaterState {
  return {
    schemaVersion: 1,
    installedVersion,
    stickyRequiredVersion: null,
    lastSuccessfulManifestAt: null,
  };
}

export class LocalStorageService {
  constructor(private readonly store: KeyValueFileStore) {}

  loadRealSave(): SaveSlot | null {
    const raw = this.store.read(STORAGE_FILES.realSave);
    if (raw === null) return null;
    return SaveSlotSchema.parse(JSON.parse(raw));
  }

  saveRealSlot(
    slot: SaveSlot,
    options: { confirmOverwrite: boolean; qaMode: boolean },
  ): { saved: boolean; reasonVi: string } {
    const validated = SaveSlotSchema.parse(slot);

    // ADR-007: QA 5-stage jump mode MUST ONLY write to qa_temp_slot.json
    if (options.qaMode) {
      this.store.write(STORAGE_FILES.qaTempSlot, JSON.stringify(validated, null, 2));
      return {
        saved: true,
        reasonVi: 'Đã lưu vào ngăn dữ liệu kiểm thử tạm (ô lưu thật giữ nguyên vẹn).',
      };
    }

    const existing = this.store.read(STORAGE_FILES.realSave);
    if (existing !== null && !options.confirmOverwrite) {
      return {
        saved: false,
        reasonVi: 'Đã có ô lưu trước đó — cần xác nhận ghi đè trước khi lưu.',
      };
    }

    this.store.write(STORAGE_FILES.realSave, JSON.stringify(validated, null, 2));
    return { saved: true, reasonVi: 'Đã lưu tiến độ vào Danh sách hàng hóa.' };
  }

  loadQaTempSlot(): SaveSlot | null {
    const raw = this.store.read(STORAGE_FILES.qaTempSlot);
    if (raw === null) return null;
    return SaveSlotSchema.parse(JSON.parse(raw));
  }

  loadEndingsHistory(): EndingsHistory {
    const raw = this.store.read(STORAGE_FILES.endingsHistory);
    if (raw === null) return structuredClone(DEFAULT_ENDINGS_HISTORY);
    return EndingsHistorySchema.parse(JSON.parse(raw));
  }

  recordEndingAndCutscene(options: {
    endingId?: EndingId;
    cutsceneId?: string;
    qaMode: boolean;
  }): { recorded: boolean } {
    // ADR-007: QA jump-chapter runs MUST NOT touch real endings history
    if (options.qaMode) {
      return { recorded: false };
    }

    const history = this.loadEndingsHistory();
    let changed = false;
    if (options.endingId !== undefined && !history.unlockedEndings.includes(options.endingId)) {
      history.unlockedEndings.push(options.endingId);
      changed = true;
    }
    if (options.cutsceneId !== undefined && !history.seenCutscenes.includes(options.cutsceneId)) {
      history.seenCutscenes.push(options.cutsceneId);
      changed = true;
    }
    if (changed) {
      this.store.write(STORAGE_FILES.endingsHistory, JSON.stringify(history, null, 2));
    }
    return { recorded: changed };
  }

  loadSettings(): Settings {
    const raw = this.store.read(STORAGE_FILES.settings);
    if (raw === null) return structuredClone(DEFAULT_SETTINGS);
    return SettingsSchema.parse(JSON.parse(raw));
  }

  saveSettings(settings: Settings): void {
    const validated = SettingsSchema.parse(settings);
    this.store.write(STORAGE_FILES.settings, JSON.stringify(validated, null, 2));
  }

  loadUpdaterState(fallbackInstalledVersion: string): UpdaterState {
    const raw = this.store.read(STORAGE_FILES.updaterState);
    if (raw === null) return createDefaultUpdaterState(fallbackInstalledVersion);
    return UpdaterStateSchema.parse(JSON.parse(raw));
  }

  saveUpdaterState(state: UpdaterState): void {
    const validated = UpdaterStateSchema.parse(state);
    this.store.write(STORAGE_FILES.updaterState, JSON.stringify(validated, null, 2));
  }

  checkLeaveRunPrompt(hasUnsavedChanges: boolean): {
    requiresConfirm: boolean;
    buttonsVi: readonly string[];
  } {
    if (!hasUnsavedChanges) {
      return { requiresConfirm: false, buttonsVi: [] };
    }
    return {
      requiresConfirm: true,
      buttonsVi: ['Tiếp tục chơi', 'Rời đi không lưu'],
    };
  }
}
