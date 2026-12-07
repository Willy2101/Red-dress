import { z } from 'zod';

export const ChapterIdSchema = z.enum([
  'map1_ptit',
  'map2_bus_gate',
  'map3_day1',
  'map3_day2',
  'map3_day3_afternoon',
  'map3_night3',
]);
export type ChapterId = z.infer<typeof ChapterIdSchema>;

export const FragmentIdSchema = z.enum(['frag_1', 'frag_2', 'frag_3']);
export type FragmentId = z.infer<typeof FragmentIdSchema>;

export const BreakerSwitchIdSchema = z.enum(['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII']);
export type BreakerSwitchId = z.infer<typeof BreakerSwitchIdSchema>;

export const EndingIdSchema = z.enum([
  'bad_ending',
  'thoat_than_trong_dem',
  'ho_so_dang_do',
  'chan_tuong_1',
  'chan_tuong_2',
]);
export type EndingId = z.infer<typeof EndingIdSchema>;

export const ExitDoorSchema = z.enum(['main_door', 'side_gate']);
export type ExitDoor = z.infer<typeof ExitDoorSchema>;

export const GhostStateSchema = z.enum(['patrol', 'hesitate', 'chase', 'search', 'paused']);
export type GhostState = z.infer<typeof GhostStateSchema>;

export const BalanceConfigSchema = z.object({
  puzzles: z.object({
    comboLockCode: z.tuple([z.number().int().min(0).max(9), z.number().int().min(0).max(9), z.number().int().min(0).max(9)]),
    breakerOrder: z.array(BreakerSwitchIdSchema).min(1),
    safeCode: z.string().regex(/^\d{6}$/),
    safeHintText: z.string().min(1),
  }),
  player: z.object({
    walkSpeedPxPerSec: z.number().positive(),
    sprintSpeedPxPerSec: z.number().positive(),
    maxStamina: z.number().positive(),
    staminaDrainPerSec: z.number().positive(),
    staminaRecoverWalkPerSec: z.number().positive(),
    staminaRecoverIdlePerSec: z.number().positive(),
    staminaReSprintThreshold: z.number().min(0).max(100),
    lowStaminaBreathThreshold: z.number().min(0).max(100),
    maxSanity: z.number().positive(),
    sanityDrainChasePerSec: z.number().positive(),
    sanityRecoverAfterChasePerSec: z.number().positive(),
  }),
  ghost: z.object({
    patrolSpeedPxPerSec: z.number().positive(),
    chaseSpeedPxPerSec: z.number().positive(),
    hesitationSec: z.number().positive(),
    visionRangeDarkPx: z.number().positive(),
    visionRangeLitPx: z.number().positive(),
    hearingSprintRadiusPx: z.number().positive(),
    searchDurationSec: z.number().positive(),
    heartbeatMaxRadiusPx: z.number().positive(),
    safeReloadMinDistancePx: z.number().positive(),
  }),
  tutorialChase: z.object({
    windowBreakToLockerDistancePx: z.number().positive(),
  }),
});
export type BalanceConfig = z.infer<typeof BalanceConfigSchema>;

export const SaveSlotSchema = z.object({
  schemaVersion: z.literal(1),
  savedAtIso: z.string(),
  checkpointId: z.string(),
  chapter: ChapterIdSchema,
  savePointId: z.string(),
  dayProgress: z.object({
    day1CheckedStorage: z.boolean(),
    day1CheckedSewing: z.boolean(),
    day2MetChuBay: z.boolean(),
    day2Eavesdropped: z.boolean(),
    day3PreOutageChecked: z.boolean(),
    tutorialChaseCompleted: z.boolean(),
  }),
  inventory: z.object({
    memoryFragmentsCollected: z.array(FragmentIdSchema),
    fragmentBoardSlots: z.tuple([
      FragmentIdSchema.nullable(),
      FragmentIdSchema.nullable(),
      FragmentIdSchema.nullable(),
    ]),
    fragmentsAssembled: z.boolean(),
    hasDestinyNotebook: z.boolean(),
    hasSideGateKey: z.boolean(),
  }),
  puzzles: z.object({
    comboLockDigits: z.tuple([z.number().int().min(0).max(9), z.number().int().min(0).max(9), z.number().int().min(0).max(9)]),
    comboLockSolved: z.boolean(),
    breakerStepsDone: z.array(BreakerSwitchIdSchema),
    breakerSolved: z.boolean(),
    powerEnabled: z.boolean(),
    safeSolved: z.boolean(),
  }),
  doors: z.object({
    mainDoorUnlocked: z.boolean(),
    sideGateUnlocked: z.boolean(),
  }),
  notebookEntries: z.array(z.string()),
});
export type SaveSlot = z.infer<typeof SaveSlotSchema>;

export const EndingsHistorySchema = z.object({
  schemaVersion: z.literal(1),
  unlockedEndings: z.array(EndingIdSchema),
  seenCutscenes: z.array(z.string()),
});
export type EndingsHistory = z.infer<typeof EndingsHistorySchema>;

export const SettingsSchema = z.object({
  schemaVersion: z.literal(1),
  displayMode: z.enum(['fullscreen', 'windowed']),
  volume: z.object({
    master: z.number().min(0).max(1),
    music: z.number().min(0).max(1),
    sfx: z.number().min(0).max(1),
  }),
});
export type Settings = z.infer<typeof SettingsSchema>;

export const UpdaterStateSchema = z.object({
  schemaVersion: z.literal(1),
  installedVersion: z.string(),
  stickyRequiredVersion: z.string().nullable(),
  lastSuccessfulManifestAt: z.string().nullable(),
});
export type UpdaterState = z.infer<typeof UpdaterStateSchema>;

export const ReleaseManifestSchema = z.object({
  latestVersion: z.string(),
  allowedVersions: z.array(z.string()),
  recalledVersions: z.array(z.string()),
  downloadUrl: z.string().url(),
  sha256: z.string().min(1),
  releaseNotesVi: z.string(),
});
export type ReleaseManifest = z.infer<typeof ReleaseManifestSchema>;

export interface NightRuntimeState {
  save: SaveSlot;
  currentRoomId: string;
  flashlightOn: boolean;
  isHiding: boolean;
  hidingSpotId: string | null;
  inSafeZone: boolean;
  inTutorialChase: boolean;
  isBeingChased: boolean;
  isTabOpen: boolean;
  activePuzzlePanel: 'combo_lock' | 'breaker' | 'safe' | null;
  sanity: number;
  stamina: number;
  staminaExhaustedLock: boolean;
  shiftReleasedSinceExhaustion: boolean;
  hasUnsavedChanges: boolean;
  qaMode: boolean;
  observedClues: string[];
}
