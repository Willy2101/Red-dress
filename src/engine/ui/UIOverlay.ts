import { DEFAULT_BALANCE } from '../../core/balance.js';
import {
  canSkipCutscene,
  getVisibleEndingNames,
  type EndingOutcome,
} from '../../core/endings.js';
import {
  inspectOrUnlockSafe,
  placeFragmentInSlot,
  pullBreakerSwitch,
  setComboLockDigits,
  toggleFactoryPower,
} from '../../core/puzzles.js';
import { QA_STAGES, type QaStageId } from '../../core/qa-jump.js';
import type {
  BreakerSwitchId,
  EndingsHistory,
  FragmentId,
  NightRuntimeState,
  SaveSlot,
  Settings,
} from '../../core/types.js';
import type { SoundEngine } from '../audio/SoundEngine.js';

export interface DialogueLine {
  speaker: string;
  text: string;
}

export interface NightHudMeters {
  enabled: boolean;
  sanity: number;
  sanityDraining: boolean;
  stamina: number;
  showStamina: boolean;
  heartbeatIntensity: number;
  flashlightOn: boolean;
}

export interface UIOverlayCallbacks {
  onNewGame(): void;
  onContinueGame(): void;
  onQaJumpStage(stageId: QaStageId): void;
  onSaveSettings(next: Settings): void;
  onSaveRealSlot(confirmOverwrite: boolean): { saved: boolean; reasonVi: string };
  onReturnToTitle(discardUnsaved: boolean): void;
  onReloadAfterBadEnding(): void;
}

const FRAGMENT_LABELS: Record<FragmentId, { title: string; clue: string }> = {
  frag_1: {
    title: 'Mảnh ký ức — Phần trên',
    clue: 'Dấu mộc hồ sơ năm 2002 · «...vụ việc xảy ra tại phân xưởng cũ được ghi nhận là tai nạn...»',
  },
  frag_2: {
    title: 'Mảnh ký ức — Phần giữa',
    clue: 'Vết rách chéo khớp mép trên · «...sau sự cố, chủ cũ lập tức cho đóng cửa xưởng may...»',
  },
  frag_3: {
    title: 'Mảnh ký ức — Phần dưới',
    clue: 'Góc dấu giáp lai · «...sang nhượng lại mặt bằng cho chủ mới, hồ sơ cất kín.»',
  },
};

const BREAKER_IDS: readonly BreakerSwitchId[] = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII'];

export class UIOverlay {
  private readonly root: HTMLElement;
  private dialogueQueue: DialogueLine[] = [];
  private onDialogueComplete: (() => void) | null = null;
  private activeModal:
    | 'none'
    | 'settings'
    | 'keybinds'
    | 'endings'
    | 'qa_jump'
    | 'tab'
    | 'pause'
    | 'unsaved_confirm'
    | 'puzzle_combo'
    | 'puzzle_breaker'
    | 'puzzle_safe' = 'none';
  private tabSection: 'notebook' | 'fragments' | 'destiny_book' = 'notebook';
  private selectedAssemblySlot: 0 | 1 | 2 = 0;
  private comboSelectedDial: 0 | 1 | 2 = 0;
  private safeInputDigits = '';
  private puzzleFeedbackVi = '';
  private nightRuntimeRef: NightRuntimeState | null = null;

  private hudBadgeText = '';
  private hudObjectiveLines: string[] = [];
  private promptText = '';
  private bubbleText = '';
  private toastText = '';
  private bubbleTimer: ReturnType<typeof setTimeout> | null = null;
  private toastTimer: ReturnType<typeof setTimeout> | null = null;
  private mode: 'title' | 'gameplay' = 'title';
  private currentSave: SaveSlot | null = null;
  private hasRealSaveOnDisk = false;
  private hasUnsavedChanges = false;
  private qaMode = false;
  private qaMenuEnabled = false;
  private currentSettings: Settings;
  private endingsHistory: EndingsHistory;
  private hintTextVi = '';
  private cutsceneEl: HTMLElement | null = null;

  // Live night HUD elements updated smoothly without tearing down DOM every frame
  private vignetteEl: HTMLElement | null = null;
  private sanityCardEl: HTMLElement | null = null;
  private sanityValEl: HTMLElement | null = null;
  private sanityFillEl: HTMLElement | null = null;
  private staminaWrapEl: HTMLElement | null = null;
  private staminaFillEl: HTMLElement | null = null;
  private nightMeters: NightHudMeters = {
    enabled: false,
    sanity: 100,
    sanityDraining: false,
    stamina: 100,
    showStamina: false,
    heartbeatIntensity: 0,
    flashlightOn: true,
  };

  constructor(
    root: HTMLElement,
    private readonly sound: SoundEngine,
    private readonly callbacks: UIOverlayCallbacks,
    initialSettings: Settings,
    initialHistory: EndingsHistory,
  ) {
    this.root = root;
    this.currentSettings = structuredClone(initialSettings);
    this.endingsHistory = structuredClone(initialHistory);
    window.addEventListener('keydown', this.handleModalKeyDown);
  }

  private readonly handleModalKeyDown = (ev: KeyboardEvent): void => {
    if (this.activeModal === 'puzzle_combo' && this.nightRuntimeRef) {
      const digits = [...this.nightRuntimeRef.save.puzzles.comboLockDigits] as [number, number, number];
      if (ev.key === 'ArrowLeft' || ev.key.toLowerCase() === 'a') {
        this.comboSelectedDial = ((this.comboSelectedDial + 2) % 3) as 0 | 1 | 2;
        this.render();
      } else if (ev.key === 'ArrowRight' || ev.key.toLowerCase() === 'd') {
        this.comboSelectedDial = ((this.comboSelectedDial + 1) % 3) as 0 | 1 | 2;
        this.render();
      } else if (ev.key === 'ArrowUp' || ev.key.toLowerCase() === 'w') {
        digits[this.comboSelectedDial] = (digits[this.comboSelectedDial] + 1) % 10;
        const res = setComboLockDigits(this.nightRuntimeRef, digits);
        this.sound.playSwitchClick(res.ok);
        this.puzzleFeedbackVi = res.messageVi;
        this.render();
      } else if (ev.key === 'ArrowDown' || ev.key.toLowerCase() === 's') {
        digits[this.comboSelectedDial] = (digits[this.comboSelectedDial] + 9) % 10;
        const res = setComboLockDigits(this.nightRuntimeRef, digits);
        this.sound.playSwitchClick(res.ok);
        this.puzzleFeedbackVi = res.messageVi;
        this.render();
      }
      return;
    }

    if (this.activeModal === 'puzzle_breaker' && this.nightRuntimeRef) {
      const idx = Number.parseInt(ev.key, 10) - 1;
      if (idx >= 0 && idx < BREAKER_IDS.length) {
        const res = pullBreakerSwitch(this.nightRuntimeRef, BREAKER_IDS[idx]!);
        this.sound.playSwitchClick(res.ok);
        this.puzzleFeedbackVi = res.messageVi;
        this.render();
      }
      return;
    }

    if (this.activeModal === 'puzzle_safe' && this.nightRuntimeRef) {
      if (/^\d$/.test(ev.key) && this.safeInputDigits.length < 6) {
        this.safeInputDigits += ev.key;
        this.sound.playSwitchClick(true);
        this.render();
      } else if (ev.key === 'Backspace') {
        this.safeInputDigits = this.safeInputDigits.slice(0, -1);
        this.render();
      } else if (ev.key === 'Enter') {
        const res = inspectOrUnlockSafe(this.nightRuntimeRef, this.safeInputDigits);
        this.sound.playSwitchClick(res.ok);
        this.puzzleFeedbackVi = res.messageVi;
        if (res.ok) this.sound.playPickup();
        this.render();
      }
      return;
    }

    if (this.activeModal === 'tab' && this.tabSection === 'fragments' && this.nightRuntimeRef) {
      if (ev.key === 'ArrowLeft' || ev.key.toLowerCase() === 'a') {
        this.selectedAssemblySlot = ((this.selectedAssemblySlot + 2) % 3) as 0 | 1 | 2;
        this.render();
      } else if (ev.key === 'ArrowRight' || ev.key.toLowerCase() === 'd') {
        this.selectedAssemblySlot = ((this.selectedAssemblySlot + 1) % 3) as 0 | 1 | 2;
        this.render();
      } else if (ev.key === '1' || ev.key === '2' || ev.key === '3') {
        const frag = (`frag_${ev.key}`) as FragmentId;
        if (this.nightRuntimeRef.save.inventory.memoryFragmentsCollected.length === 3) {
          const res = placeFragmentInSlot(this.nightRuntimeRef, this.selectedAssemblySlot, frag);
          this.sound.playSwitchClick(res.ok);
          this.puzzleFeedbackVi = res.messageVi;
          this.render();
        }
      }
    }
  };

  isBlockingMovement(): boolean {
    return (
      this.mode === 'title' ||
      this.dialogueQueue.length > 0 ||
      this.activeModal !== 'none' ||
      this.cutsceneEl !== null
    );
  }

  /** Backward-compatible alias for Map2/Map3Day scenes */
  isBlockingInput(): boolean {
    return this.isBlockingMovement();
  }

  /** Ghost MUST keep moving during live puzzles (combo lock, breaker, safe) and pause during Pause/Tab/Cutscene */
  shouldPauseWorldSimulation(): boolean {
    if (this.mode === 'title' || this.cutsceneEl !== null) return true;
    return (
      this.activeModal === 'pause' ||
      this.activeModal === 'settings' ||
      this.activeModal === 'keybinds' ||
      this.activeModal === 'unsaved_confirm' ||
      this.activeModal === 'tab'
    );
  }

  isDialogueOpen(): boolean {
    return this.dialogueQueue.length > 0;
  }

  isPuzzlePanelOpen(): boolean {
    return (
      this.activeModal === 'puzzle_combo' ||
      this.activeModal === 'puzzle_breaker' ||
      this.activeModal === 'puzzle_safe'
    );
  }

  attachNightRuntime(runtime: NightRuntimeState | null): void {
    this.nightRuntimeRef = runtime;
    if (!runtime) {
      this.nightMeters.enabled = false;
    }
  }

  setContext(ctx: {
    save: SaveSlot | null;
    hasRealSaveOnDisk: boolean;
    hasUnsavedChanges: boolean;
    qaMode?: boolean;
    qaMenuEnabled?: boolean;
    settings: Settings;
    history: EndingsHistory;
    hintTextVi?: string;
  }): void {
    this.currentSave = ctx.save;
    this.hasRealSaveOnDisk = ctx.hasRealSaveOnDisk;
    this.hasUnsavedChanges = ctx.hasUnsavedChanges;
    if (ctx.qaMode !== undefined) this.qaMode = ctx.qaMode;
    if (ctx.qaMenuEnabled !== undefined) this.qaMenuEnabled = ctx.qaMenuEnabled;
    this.currentSettings = structuredClone(ctx.settings);
    this.endingsHistory = structuredClone(ctx.history);
    if (ctx.hintTextVi !== undefined) this.hintTextVi = ctx.hintTextVi;
  }

  showTitleMenu(): void {
    this.mode = 'title';
    this.activeModal = 'none';
    this.dialogueQueue = [];
    this.promptText = '';
    this.bubbleText = '';
    this.toastText = '';
    this.nightRuntimeRef = null;
    this.nightMeters.enabled = false;
    this.render();
  }

  showGameplayHud(badge: string, objectives: string[], nightEnabled = false): void {
    this.mode = 'gameplay';
    this.hudBadgeText = badge;
    this.hudObjectiveLines = objectives;
    this.nightMeters.enabled = nightEnabled;
    this.render();
  }

  updateNightMeters(meters: NightHudMeters): void {
    this.nightMeters = meters;
    if (this.vignetteEl) {
      const i = meters.heartbeatIntensity;
      const spread = Math.round(16 + i * 54);
      const alpha = (i * 0.52).toFixed(2);
      this.vignetteEl.style.boxShadow =
        i > 0.02 ? `inset 0 0 ${spread}px ${Math.round(spread * 0.4)}px rgba(185, 28, 28, ${alpha})` : 'none';
    }
    if (this.sanityCardEl && this.sanityValEl && this.sanityFillEl) {
      this.sanityCardEl.classList.toggle('draining', meters.sanityDraining);
      this.sanityValEl.textContent = `${Math.round(meters.sanity)}%`;
      this.sanityFillEl.style.width = `${Math.max(0, Math.min(100, meters.sanity))}%`;
    }
    if (this.staminaWrapEl && this.staminaFillEl) {
      this.staminaWrapEl.style.display = meters.showStamina ? 'block' : 'none';
      this.staminaFillEl.style.width = `${Math.max(0, Math.min(100, meters.stamina))}%`;
    }
  }

  setPrompt(text: string): void {
    if (this.promptText === text) return;
    this.promptText = text;
    if (this.mode === 'gameplay' && this.activeModal === 'none' && !this.isDialogueOpen()) {
      this.render();
    }
  }

  showOverheadBubble(text: string, durationMs = 3600): void {
    this.bubbleText = text;
    if (this.bubbleTimer) clearTimeout(this.bubbleTimer);
    this.render();
    this.bubbleTimer = setTimeout(() => {
      this.bubbleText = '';
      this.render();
    }, durationMs);
  }

  showToast(text: string, durationMs = 2400): void {
    this.toastText = text;
    if (this.toastTimer) clearTimeout(this.toastTimer);
    this.render();
    this.toastTimer = setTimeout(() => {
      this.toastText = '';
      this.render();
    }, durationMs);
  }

  startDialogue(lines: DialogueLine[], onComplete?: () => void): void {
    this.dialogueQueue = [...lines];
    this.onDialogueComplete = onComplete ?? null;
    this.sound.playDialogueBlip();
    this.render();
  }

  advanceDialogue(): boolean {
    if (this.dialogueQueue.length === 0) return false;
    this.dialogueQueue.shift();
    if (this.dialogueQueue.length === 0) {
      const cb = this.onDialogueComplete;
      this.onDialogueComplete = null;
      this.render();
      cb?.();
      return true;
    }
    this.sound.playDialogueBlip();
    this.render();
    return true;
  }

  openPuzzlePanel(panel: 'puzzle_combo' | 'puzzle_breaker' | 'puzzle_safe'): void {
    this.puzzleFeedbackVi = '';
    if (panel === 'puzzle_safe') this.safeInputDigits = '';
    this.activeModal = panel;
    if (this.nightRuntimeRef) {
      this.nightRuntimeRef.activePuzzlePanel =
        panel === 'puzzle_combo' ? 'combo_lock' : panel === 'puzzle_breaker' ? 'breaker' : 'safe';
    }
    this.render();
  }

  toggleTabModal(blockedReasonVi?: string): void {
    if (this.mode !== 'gameplay' || this.isDialogueOpen() || this.cutsceneEl) return;
    if (this.activeModal === 'tab') {
      this.activeModal = 'none';
      if (this.nightRuntimeRef) this.nightRuntimeRef.isTabOpen = false;
      this.render();
      return;
    }
    if (blockedReasonVi) {
      this.showToast(blockedReasonVi, 2200);
      return;
    }
    this.puzzleFeedbackVi = '';
    this.activeModal = 'tab';
    if (this.nightRuntimeRef) this.nightRuntimeRef.isTabOpen = true;
    this.render();
  }

  handleEsc(): void {
    if (this.mode === 'title') {
      if (this.activeModal !== 'none') {
        this.activeModal = 'none';
        this.render();
      }
      return;
    }
    if (this.cutsceneEl) return;

    // Rule: Esc closes active puzzle panel FIRST before Pause Menu
    if (this.isPuzzlePanelOpen()) {
      this.activeModal = 'none';
      if (this.nightRuntimeRef) this.nightRuntimeRef.activePuzzlePanel = null;
      this.render();
      return;
    }

    if (this.activeModal === 'tab') {
      this.activeModal = 'none';
      if (this.nightRuntimeRef) this.nightRuntimeRef.isTabOpen = false;
      this.render();
      return;
    }

    if (this.activeModal === 'settings' || this.activeModal === 'keybinds') {
      this.activeModal = 'pause';
      this.render();
      return;
    }

    if (this.activeModal !== 'none') {
      this.activeModal = 'none';
      this.render();
      return;
    }

    // Pause works even during chase!
    this.activeModal = 'pause';
    this.render();
  }

  showCutscene(options: {
    cutsceneId?: string;
    titleVi: string;
    bodyVi: string;
    buttonLabelVi?: string;
    isJumpscare?: boolean;
    spriteUrl?: string;
    autoAdvanceMs?: number;
    onDone: () => void;
  }): void {
    this.clearCutscene();
    const div = document.createElement('div');
    div.className = `cutscene-overlay${options.isJumpscare ? ' jumpscare-overlay' : ''}`;

    if (options.spriteUrl) {
      const img = document.createElement('img');
      img.src = options.spriteUrl;
      img.alt = options.titleVi;
      img.style.width = options.isJumpscare ? '144px' : '96px';
      img.style.height = options.isJumpscare ? '288px' : '192px';
      img.style.imageRendering = 'pixelated';
      div.appendChild(img);
    }

    const h = document.createElement('div');
    h.style.fontFamily = 'var(--font-mono)';
    h.style.fontSize = options.isJumpscare ? '24px' : '18px';
    h.style.fontWeight = '700';
    h.style.color = options.isJumpscare ? '#FCA5A5' : 'var(--accent-warm)';
    h.textContent = options.titleVi;
    div.appendChild(h);

    const p = document.createElement('p');
    p.style.maxWidth = '540px';
    p.style.lineHeight = '1.65';
    p.style.fontSize = '15px';
    p.textContent = options.bodyVi;
    div.appendChild(p);

    let finished = false;
    let timer: ReturnType<typeof setTimeout> | null = null;
    const finish = () => {
      if (finished) return;
      finished = true;
      if (timer) clearTimeout(timer);
      this.clearCutscene();
      options.onDone();
    };

    // Only allow skipping cutscenes that were ALREADY seen in endings_history!
    const skippable =
      options.cutsceneId !== undefined && canSkipCutscene(this.endingsHistory, options.cutsceneId);

    const row = document.createElement('div');
    row.style.display = 'flex';
    row.style.gap = '10px';
    if (!options.autoAdvanceMs) {
      const btn = document.createElement('button');
      btn.className = 'ui-btn ui-btn-primary';
      btn.textContent = options.buttonLabelVi ?? 'Tiếp tục';
      btn.addEventListener('click', finish);
      row.appendChild(btn);
    }
    if (skippable) {
      const skipBtn = document.createElement('button');
      skipBtn.className = 'ui-btn';
      skipBtn.textContent = 'Bỏ qua cắt cảnh (đã xem)';
      skipBtn.addEventListener('click', finish);
      row.appendChild(skipBtn);
    }
    if (row.children.length > 0) div.appendChild(row);

    if (options.autoAdvanceMs) {
      timer = setTimeout(finish, options.autoAdvanceMs);
    }

    this.cutsceneEl = div;
    this.root.appendChild(div);
  }

  showEndingSequence(outcome: EndingOutcome, onFinished: () => void): void {
    this.activeModal = 'none';
    this.dialogueQueue = [];

    if (outcome.endingId === 'bad_ending') {
      this.sound.playJumpscareSting();
      this.clearCutscene();
      const div = document.createElement('div');
      div.className = 'cutscene-overlay jumpscare-overlay';

      const img = document.createElement('img');
      img.src = '/assets/sprites/red_dress.png';
      img.alt = 'Ma áo đỏ';
      img.style.width = '144px';
      img.style.height = '288px';
      img.style.imageRendering = 'pixelated';

      const title = document.createElement('div');
      title.style.fontFamily = 'var(--font-display)';
      title.style.fontSize = '36px';
      title.style.color = '#FCA5A5';
      title.textContent = 'KẾT THÚC XẤU';

      const desc = document.createElement('p');
      desc.style.maxWidth = '500px';
      desc.textContent = outcome.summaryVi;

      const btnRow = document.createElement('div');
      btnRow.style.display = 'flex';
      btnRow.style.gap = '12px';

      // Exact 2 buttons required by REQUIREMENTS.md
      const btnMenu = document.createElement('button');
      btnMenu.className = 'ui-btn';
      btnMenu.textContent = 'Trở về menu chính';
      btnMenu.addEventListener('click', () => {
        this.clearCutscene();
        this.callbacks.onReturnToTitle(true);
      });

      const btnReload = document.createElement('button');
      btnReload.className = 'ui-btn ui-btn-primary';
      btnReload.textContent = 'Quay lại trước đó';
      btnReload.addEventListener('click', () => {
        this.clearCutscene();
        this.callbacks.onReloadAfterBadEnding();
      });

      btnRow.append(btnMenu, btnReload);
      div.append(img, title, desc, btnRow);
      this.cutsceneEl = div;
      this.root.appendChild(div);
      return;
    }

    // Build slides for the 4 escape endings
    const slides: Array<{ titleVi: string; bodyVi: string; spriteUrl?: string }> = [
      {
        titleVi: `KẾT THÚC — ${outcome.displayTitleVi.toUpperCase()}`,
        bodyVi: outcome.summaryVi,
        spriteUrl: '/assets/sprites/sang_factory.png',
      },
    ];

    // ADR-002: Exclusive 2002 witness flashback ONLY for Chân tướng 2 (Side Gate)
    if (outcome.show2002WitnessFlashback) {
      slides.push(
        {
          titleVi: 'HỒI TƯỞNG NĂM 2002 (GÓC NHÌN NHÂN CHỨNG)',
          bodyVi:
            '«Tận mắt tôi thấy đêm đó dưới thời chủ cũ: bà công nhân may lâu năm — người vẫn hay vá áo giúp thợ mới — lao vào can cuộc ẩu đả rồi bị đâm chí mạng. Máu nhuộm đỏ cả chiếc áo lao động giữa sàn xưởng, nhưng chẳng một ai gọi cấp cứu hay đưa bà đi viện...»',
          spriteUrl: '/assets/sprites/red_dress.png',
        },
        {
          titleVi: 'TRANG CUỐI CUỐN SỔ ĐỊNH MỆNH',
          bodyVi:
            '«Về sau tôi mới biết công an ghi hồ sơ là “tai nạn do xô xát”, mấy người liên quan bị tạm giam rồi được thả. Chủ cũ đóng cửa bán xưởng. Tôi sợ liên lụy nên chỉ dám chép lại sự thật và giấu ở tủ cũ cho người đến sau...» Sang khép sổ, quyết định ở lại xưởng tự tìm hiểu tiếp.',
          spriteUrl: '/assets/sprites/sang_factory.png',
        },
      );
    }

    const playSlide = (idx: number) => {
      if (idx >= slides.length) {
        // ADR-003: Show exact «to be continue...» screen on ALL 4 escape endings
        this.showToBeContinueScreen(onFinished);
        return;
      }
      const s = slides[idx]!;
      this.showCutscene({
        titleVi: s.titleVi,
        bodyVi: s.bodyVi,
        ...(s.spriteUrl ? { spriteUrl: s.spriteUrl } : {}),
        buttonLabelVi: idx === slides.length - 1 ? 'Khép lại đêm nay' : 'Trang tiếp theo',
        onDone: () => playSlide(idx + 1),
      });
    };

    playSlide(0);
  }

  private showToBeContinueScreen(onDone: () => void): void {
    this.clearCutscene();
    const div = document.createElement('div');
    div.className = 'cutscene-overlay';
    div.style.cursor = 'pointer';

    const txt = document.createElement('div');
    txt.className = 'to-be-continue-text';
    txt.textContent = 'to be continue...';

    const hint = document.createElement('div');
    hint.style.fontFamily = 'var(--font-mono)';
    hint.style.fontSize = '12px';
    hint.style.color = 'var(--text-muted)';
    hint.textContent = 'Bấm phím bất kỳ hoặc nhấp chuột để về menu RED-DRESS';

    let closed = false;
    const finish = () => {
      if (closed) return;
      closed = true;
      clearTimeout(autoTimer);
      window.removeEventListener('keydown', finish);
      this.clearCutscene();
      onDone();
    };

    const autoTimer = setTimeout(finish, 4500);
    div.addEventListener('click', finish);
    window.addEventListener('keydown', finish);

    div.append(txt, hint);
    this.cutsceneEl = div;
    this.root.appendChild(div);
  }

  showChoiceModal(options: {
    titleVi: string;
    bodyVi: string;
    choices: Array<{ labelVi: string; primary?: boolean; onPick: () => void }>;
  }): void {
    this.clearCutscene();
    const wrap = document.createElement('div');
    wrap.className = 'modal-backdrop';
    const card = document.createElement('div');
    card.className = 'modal-card';

    const hdr = document.createElement('div');
    hdr.className = 'modal-header';
    hdr.textContent = options.titleVi;
    card.appendChild(hdr);

    const body = document.createElement('div');
    body.className = 'modal-body';
    body.textContent = options.bodyVi;
    card.appendChild(body);

    const foot = document.createElement('div');
    foot.className = 'modal-footer';
    for (const ch of options.choices) {
      const btn = document.createElement('button');
      btn.className = ch.primary ? 'ui-btn ui-btn-primary' : 'ui-btn';
      btn.textContent = ch.labelVi;
      btn.addEventListener('click', () => {
        this.clearCutscene();
        ch.onPick();
      });
      foot.appendChild(btn);
    }
    card.appendChild(foot);
    wrap.appendChild(card);
    this.cutsceneEl = wrap;
    this.root.appendChild(wrap);
  }

  private clearCutscene(): void {
    if (this.cutsceneEl) {
      this.cutsceneEl.remove();
      this.cutsceneEl = null;
    }
  }

  private render(): void {
    const savedCutscene = this.cutsceneEl;
    this.root.innerHTML = '';
    this.vignetteEl = null;
    this.sanityCardEl = null;
    this.sanityValEl = null;
    this.sanityFillEl = null;
    this.staminaWrapEl = null;
    this.staminaFillEl = null;

    if (this.mode === 'title') {
      this.renderTitleScreen();
    } else {
      this.renderGameplayHud();
    }

    if (this.activeModal !== 'none') {
      this.renderModal();
    }

    if (this.qaMode && this.mode === 'gameplay') {
      const qa = document.createElement('div');
      qa.className = 'qa-badge';
      qa.textContent = 'CHẾ ĐỘ KIỂM THỬ NỘI BỘ · KHÔNG ĐỤNG Ô LƯU THẬT';
      this.root.appendChild(qa);
    }

    if (savedCutscene) {
      this.root.appendChild(savedCutscene);
    }
  }

  private renderTitleScreen(): void {
    const screen = document.createElement('div');
    screen.className = 'title-screen';

    const logo = document.createElement('div');
    logo.className = 'title-logo';
    logo.textContent = 'RED-DRESS';

    const sub = document.createElement('div');
    sub.className = 'title-sub';
    sub.textContent = 'LONG AN — NĂM 2005';

    const list = document.createElement('div');
    list.className = 'title-menu-list';

    const addBtn = (label: string, primary: boolean, disabled: boolean, onClick: () => void) => {
      const b = document.createElement('button');
      b.className = primary ? 'ui-btn ui-btn-primary' : 'ui-btn';
      b.textContent = label;
      b.disabled = disabled;
      b.addEventListener('click', onClick);
      list.appendChild(b);
    };

    addBtn('Chơi mới', true, false, () => this.callbacks.onNewGame());
    addBtn('Tiếp tục', false, !this.hasRealSaveOnDisk, () => this.callbacks.onContinueGame());
    addBtn('Danh sách kết thúc', false, false, () => {
      this.activeModal = 'endings';
      this.render();
    });
    addBtn('Cài đặt', false, false, () => {
      this.activeModal = 'settings';
      this.render();
    });
    addBtn('Bảng tra phím', false, false, () => {
      this.activeModal = 'keybinds';
      this.render();
    });

    // Internal QA 5-Stage Jump Menu — shown ONLY in internal dev/QA build
    if (this.qaMenuEnabled) {
      addBtn('Menu nhảy 5 chặng (Nội bộ)', false, false, () => {
        this.activeModal = 'qa_jump';
        this.render();
      });
    }

    screen.append(logo, sub, list);
    this.root.appendChild(screen);
  }

  private renderGameplayHud(): void {
    if (this.nightMeters.enabled) {
      const vig = document.createElement('div');
      vig.className = 'heartbeat-vignette';
      this.vignetteEl = vig;
      this.root.appendChild(vig);
    }

    const top = document.createElement('div');
    top.className = 'hud-top';

    const leftCol = document.createElement('div');
    leftCol.className = 'night-bars-col';

    const badge = document.createElement('div');
    badge.className = 'hud-badge';
    badge.textContent = this.hudBadgeText;
    leftCol.appendChild(badge);

    if (this.nightMeters.enabled) {
      const sc = document.createElement('div');
      sc.className = `sanity-card${this.nightMeters.sanityDraining ? ' draining' : ''}`;
      const lbl = document.createElement('div');
      lbl.className = 'meter-label';
      const l1 = document.createElement('span');
      l1.textContent = 'TINH THẦN';
      const l2 = document.createElement('span');
      l2.textContent = `${Math.round(this.nightMeters.sanity)}%`;
      lbl.append(l1, l2);

      const tr = document.createElement('div');
      tr.className = 'meter-track';
      const fl = document.createElement('div');
      fl.className = 'meter-fill-sanity';
      fl.style.width = `${Math.max(0, Math.min(100, this.nightMeters.sanity))}%`;
      tr.appendChild(fl);

      sc.append(lbl, tr);
      leftCol.appendChild(sc);
      this.sanityCardEl = sc;
      this.sanityValEl = l2;
      this.sanityFillEl = fl;
    }

    const obj = document.createElement('div');
    obj.className = 'hud-objective';
    const ot = document.createElement('div');
    ot.className = 'hud-objective-title';
    ot.textContent = this.nightMeters.enabled
      ? 'MỤC TIÊU · [F] Đèn pin · [Tab] Sổ · [Esc] Tạm dừng'
      : 'MỤC TIÊU · [Tab] Danh sách · [Esc] Tạm dừng';
    obj.appendChild(ot);
    for (const line of this.hudObjectiveLines) {
      const p = document.createElement('div');
      p.textContent = line;
      obj.appendChild(p);
    }

    top.append(leftCol, obj);
    this.root.appendChild(top);

    // Middle area: Overhead bubble & pickup toast
    const mid = document.createElement('div');
    mid.style.display = 'flex';
    mid.style.flexDirection = 'column';
    mid.style.alignItems = 'center';
    mid.style.gap = '8px';
    mid.style.zIndex = '6';
    if (this.bubbleText) {
      const b = document.createElement('div');
      b.className = 'overhead-bubble';
      b.textContent = this.bubbleText;
      mid.appendChild(b);
    }
    if (this.toastText) {
      const t = document.createElement('div');
      t.className = 'toast-banner';
      t.textContent = this.toastText;
      mid.appendChild(t);
    }
    this.root.appendChild(mid);

    // Bottom area: Stamina bar (only when sprinting/recovering), Dialogue OR Prompt pill
    const bot = document.createElement('div');
    bot.style.display = 'flex';
    bot.style.flexDirection = 'column';
    bot.style.zIndex = '6';

    if (this.nightMeters.enabled) {
      const sw = document.createElement('div');
      sw.className = 'stamina-bar-wrap';
      sw.style.display = this.nightMeters.showStamina ? 'block' : 'none';
      const lbl = document.createElement('div');
      lbl.className = 'meter-label';
      lbl.textContent = 'SỨC CHẠY (Shift)';
      const tr = document.createElement('div');
      tr.className = 'meter-track';
      const fl = document.createElement('div');
      fl.className = 'meter-fill-stamina';
      fl.style.width = `${Math.max(0, Math.min(100, this.nightMeters.stamina))}%`;
      tr.appendChild(fl);
      sw.append(lbl, tr);
      bot.appendChild(sw);
      this.staminaWrapEl = sw;
      this.staminaFillEl = fl;
    }

    if (this.dialogueQueue.length > 0) {
      const cur = this.dialogueQueue[0]!;
      const box = document.createElement('div');
      box.className = 'dialogue-box';
      box.addEventListener('click', () => this.advanceDialogue());

      const sp = document.createElement('div');
      sp.className = 'dialogue-speaker';
      sp.textContent = cur.speaker;

      const tx = document.createElement('div');
      tx.className = 'dialogue-text';
      tx.textContent = cur.text;

      const hint = document.createElement('div');
      hint.className = 'dialogue-hint';
      hint.textContent = '[E] Tiếp tục';

      box.append(sp, tx, hint);
      bot.appendChild(box);
    } else if (this.promptText) {
      const pill = document.createElement('div');
      pill.className = 'prompt-pill';
      pill.textContent = this.promptText;
      bot.appendChild(pill);
    }

    this.root.appendChild(bot);
    if (this.nightMeters.enabled) {
      this.updateNightMeters(this.nightMeters);
    }
  }

  private renderModal(): void {
    const backdrop = document.createElement('div');
    backdrop.className = 'modal-backdrop';
    const card = document.createElement('div');
    card.className = 'modal-card';
    const hdr = document.createElement('div');
    hdr.className = 'modal-header';
    const body = document.createElement('div');
    body.className = 'modal-body';
    const foot = document.createElement('div');
    foot.className = 'modal-footer';

    const closeBtn = (label = 'Đóng [Esc]') => {
      const b = document.createElement('button');
      b.className = 'ui-btn';
      b.textContent = label;
      b.addEventListener('click', () => this.handleEsc());
      foot.appendChild(b);
    };

    if (this.activeModal === 'qa_jump') {
      hdr.textContent = 'MENU NHẢY 5 CHẶNG (CHỈ BẢN KIỂM THỬ NỘI BỘ)';
      const note = document.createElement('p');
      note.style.color = '#fde68a';
      note.style.fontSize = '13px';
      note.textContent =
        'Chế độ này chạy trong ngăn dữ liệu tạm riêng (qa_temp_slot.json), tuyệt đối không đụng ô lưu thật hay danh sách kết thúc thật.';
      body.appendChild(note);

      for (const stage of QA_STAGES) {
        const b = document.createElement('button');
        b.className = stage.id === 'stage5_night3' ? 'ui-btn ui-btn-primary' : 'ui-btn';
        b.textContent = stage.labelVi;
        b.addEventListener('click', () => {
          this.activeModal = 'none';
          this.callbacks.onQaJumpStage(stage.id);
        });
        body.appendChild(b);
      }
      closeBtn();
    } else if (this.activeModal === 'keybinds') {
      hdr.textContent = 'BẢNG TRA PHÍM (CHƠI 100% BẰNG BÀN PHÍM)';
      const rows = [
        ['WASD / Phím mũi tên', 'Di chuyển 4 hướng / chọn ô ghép mảnh & khóa số'],
        ['Giữ Shift', 'Chạy nhanh (ca đêm cạn sức cần thả rồi bấm lại)'],
        ['E', 'Tương tác / Nhặt đồ / Chui tủ nấp / Rời xưởng'],
        ['F', 'Bật / Tắt đèn pin (tự tắt khi nấp)'],
        ['Tab', 'Mở Danh sách, Sổ tay, Ghép 3 Mảnh & Sổ định mệnh'],
        ['Esc', 'Đóng bảng câu đố trước, bấm tiếp mới mở Tạm dừng'],
      ];
      for (const [k, desc] of rows) {
        const row = document.createElement('div');
        row.className = 'checklist-item';
        row.innerHTML = `<strong style="font-family:var(--font-mono);color:var(--accent-warm);min-width:170px">${k}</strong><span>${desc}</span>`;
        body.appendChild(row);
      }
      closeBtn();
    } else if (this.activeModal === 'endings') {
      hdr.textContent = 'DANH SÁCH KẾT THÚC ĐÃ XEM';
      const unlocked = getVisibleEndingNames(this.endingsHistory);
      if (unlocked.length === 0) {
        const p = document.createElement('p');
        p.style.color = 'var(--text-muted)';
        p.textContent =
          'Chưa có kết thúc nào được mở. Hãy tự khám phá câu chuyện tại xưởng may Bến Lức.';
        body.appendChild(p);
      } else {
        for (const title of unlocked) {
          const item = document.createElement('div');
          item.className = 'checklist-item checklist-done';
          item.textContent = `✓  ${title}`;
          body.appendChild(item);
        }
      }
      closeBtn();
    } else if (this.activeModal === 'settings') {
      hdr.textContent = 'CÀI ĐẶT ÂM THANH & HIỂN THỊ';
      const s = structuredClone(this.currentSettings);

      const addSlider = (label: string, key: 'master' | 'music' | 'sfx') => {
        const row = document.createElement('div');
        row.className = 'slider-row';
        const lbl = document.createElement('span');
        lbl.textContent = label;
        lbl.style.minWidth = '140px';
        const input = document.createElement('input');
        input.type = 'range';
        input.min = '0';
        input.max = '100';
        input.value = String(Math.round(s.volume[key] * 100));
        const val = document.createElement('span');
        val.style.fontFamily = 'var(--font-mono)';
        val.style.minWidth = '42px';
        val.textContent = `${input.value}%`;
        input.addEventListener('input', () => {
          s.volume[key] = Number(input.value) / 100;
          val.textContent = `${input.value}%`;
          this.currentSettings = structuredClone(s);
          this.sound.updateSettings(s);
          this.callbacks.onSaveSettings(s);
        });
        row.append(lbl, input, val);
        body.appendChild(row);
      };

      addSlider('Âm lượng chung', 'master');
      addSlider('Âm lượng nhạc', 'music');
      addSlider('Âm lượng hiệu ứng', 'sfx');

      const modeBtn = document.createElement('button');
      modeBtn.className = 'ui-btn';
      modeBtn.textContent =
        s.displayMode === 'fullscreen'
          ? 'Chế độ: Toàn màn hình (Bấm đổi sang Cửa sổ)'
          : 'Chế độ: Cửa sổ (Bấm đổi sang Toàn màn hình)';
      modeBtn.addEventListener('click', () => {
        s.displayMode = s.displayMode === 'fullscreen' ? 'windowed' : 'fullscreen';
        if (s.displayMode === 'fullscreen' && document.documentElement.requestFullscreen) {
          void document.documentElement.requestFullscreen().catch(() => {});
        } else if (document.fullscreenElement && document.exitFullscreen) {
          void document.exitFullscreen().catch(() => {});
        }
        this.currentSettings = structuredClone(s);
        this.callbacks.onSaveSettings(s);
        this.render();
      });
      body.appendChild(modeBtn);
      closeBtn();
    } else if (this.activeModal === 'tab') {
      this.renderTabModalContent(hdr, body, foot);
      closeBtn();
    } else if (this.activeModal === 'puzzle_combo' && this.nightRuntimeRef) {
      hdr.textContent = 'KHÓA SỐ TỦ ĐIỆN (Ma vẫn di chuyển ngoài nền!)';
      const digits = this.nightRuntimeRef.save.puzzles.comboLockDigits;
      const tip = document.createElement('p');
      tip.style.fontSize = '13px';
      tip.style.color = 'var(--text-muted)';
      tip.textContent =
        'Dùng phím ←/→ chọn vòng số, ↑/↓ xoay số (hoặc bấm nút +/-). Thoát Esc vẫn giữ nguyên số bạn đã xoay.';
      body.appendChild(tip);

      const row = document.createElement('div');
      row.className = 'puzzle-dial-row';
      for (let i = 0; i < 3; i++) {
        const dial = document.createElement('div');
        dial.className = `puzzle-dial${this.comboSelectedDial === i ? ' active' : ''}`;
        const up = document.createElement('button');
        up.className = 'ui-btn';
        up.textContent = '▲';
        up.addEventListener('click', () => {
          this.comboSelectedDial = i as 0 | 1 | 2;
          const next = [...digits] as [number, number, number];
          next[i] = (next[i]! + 1) % 10;
          const res = setComboLockDigits(this.nightRuntimeRef!, next);
          this.sound.playSwitchClick(res.ok);
          this.puzzleFeedbackVi = res.messageVi;
          this.render();
        });
        const num = document.createElement('div');
        num.className = 'puzzle-digit';
        num.textContent = String(digits[i]);
        const dn = document.createElement('button');
        dn.className = 'ui-btn';
        dn.textContent = '▼';
        dn.addEventListener('click', () => {
          this.comboSelectedDial = i as 0 | 1 | 2;
          const next = [...digits] as [number, number, number];
          next[i] = (next[i]! + 9) % 10;
          const res = setComboLockDigits(this.nightRuntimeRef!, next);
          this.sound.playSwitchClick(res.ok);
          this.puzzleFeedbackVi = res.messageVi;
          this.render();
        });
        dial.append(up, num, dn);
        row.appendChild(dial);
      }
      body.appendChild(row);
      if (this.puzzleFeedbackVi) {
        const fb = document.createElement('div');
        fb.className = `checklist-item${this.nightRuntimeRef.save.puzzles.comboLockSolved ? ' checklist-done' : ''}`;
        fb.textContent = this.puzzleFeedbackVi;
        body.appendChild(fb);
      }
      closeBtn('Thoát bảng khóa [Esc]');
    } else if (this.activeModal === 'puzzle_breaker' && this.nightRuntimeRef) {
      hdr.textContent = 'CẦU DAO PHÒNG ĐIỆN (Ma vẫn di chuyển ngoài nền!)';
      const puz = this.nightRuntimeRef.save.puzzles;
      const tip = document.createElement('p');
      tip.style.fontSize = '13px';
      tip.style.color = 'var(--text-muted)';
      tip.textContent = puz.breakerSolved
        ? 'Cầu dao đã hoàn thành! Bạn có thể bật hoặc tắt nguồn điện bất cứ lúc nào (tắt điện không mất tiến độ giải).'
        : 'Gạt đúng thứ tự bằng phím số 1–8 hoặc bấm nút. Gạt sai sẽ báo lỗi nhưng giữ nguyên các bước gạt đúng trước đó.';
      body.appendChild(tip);

      const grid = document.createElement('div');
      grid.className = 'breaker-grid';
      BREAKER_IDS.forEach((sw, idx) => {
        const b = document.createElement('button');
        const isDone = puz.breakerStepsDone.includes(sw);
        b.className = `ui-btn breaker-btn${isDone ? ' done' : ''}`;
        b.textContent = `[${idx + 1}] ${sw}${isDone ? ' ✓' : ''}`;
        b.disabled = puz.breakerSolved;
        b.addEventListener('click', () => {
          const res = pullBreakerSwitch(this.nightRuntimeRef!, sw);
          this.sound.playSwitchClick(res.ok);
          this.puzzleFeedbackVi = res.messageVi;
          this.render();
        });
        grid.appendChild(b);
      });
      body.appendChild(grid);

      if (puz.breakerSolved) {
        const tog = document.createElement('button');
        tog.className = 'ui-btn ui-btn-primary';
        tog.textContent = puz.powerEnabled
          ? 'Nguồn điện đang BẬT — Bấm để TẮT điện ẩn mình'
          : 'Nguồn điện đang TẮT — Bấm để BẬT lại điện xưởng';
        tog.addEventListener('click', () => {
          const res = toggleFactoryPower(this.nightRuntimeRef!);
          this.sound.playSwitchClick(true);
          this.puzzleFeedbackVi = res.messageVi;
          this.render();
        });
        body.appendChild(tog);
      }

      if (this.puzzleFeedbackVi) {
        const fb = document.createElement('div');
        fb.className = `checklist-item${puz.breakerSolved ? ' checklist-done' : ''}`;
        fb.textContent = this.puzzleFeedbackVi;
        body.appendChild(fb);
      }
      closeBtn('Thoát bảng cầu dao [Esc]');
    } else if (this.activeModal === 'puzzle_safe' && this.nightRuntimeRef) {
      hdr.textContent = 'KÉT ĐIỆN TỬ PHÒNG CHỦ XƯỞNG';
      const puz = this.nightRuntimeRef.save.puzzles;
      const inv = this.nightRuntimeRef.save.inventory;

      const statusLine = document.createElement('p');
      statusLine.style.fontSize = '13px';
      statusLine.style.color = 'var(--accent-warm)';
      statusLine.textContent = puz.safeSolved
        ? 'Két đã mở — bạn đã giữ Chìa khóa Cổng phụ.'
        : !puz.powerEnabled || !puz.breakerSolved
          ? 'Có vẻ mình cần mật mã gì đó! (Bảng phím điện tử hiện chưa có nguồn điện từ Phòng Điện.)'
          : !inv.hasDestinyNotebook
            ? 'Có vẻ mình cần mật mã gì đó! Sang chưa có manh mối nào cho 6 chữ số này.'
            : `Gợi ý ở trang cuối sổ: «${DEFAULT_BALANCE.puzzles.safeHintText}» (Quy luật số trên bàn Chủ xưởng: mỗi số sau bằng tổng 2 số trước).`;
      body.appendChild(statusLine);

      const display = document.createElement('div');
      display.className = 'checklist-item';
      display.style.justifyContent = 'center';
      display.style.fontFamily = 'var(--font-mono)';
      display.style.fontSize = '24px';
      display.style.letterSpacing = '6px';
      display.textContent = this.safeInputDigits.padEnd(6, '_');
      body.appendChild(display);

      const pad = document.createElement('div');
      pad.style.display = 'grid';
      pad.style.gridTemplateColumns = 'repeat(5, minmax(0, 1fr))';
      pad.style.gap = '6px';
      for (const ch of ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0']) {
        const b = document.createElement('button');
        b.className = 'ui-btn';
        b.textContent = ch;
        b.disabled = puz.safeSolved;
        b.addEventListener('click', () => {
          if (this.safeInputDigits.length < 6) {
            this.safeInputDigits += ch;
            this.sound.playSwitchClick(true);
            this.render();
          }
        });
        pad.appendChild(b);
      }
      body.appendChild(pad);

      if (this.puzzleFeedbackVi) {
        const fb = document.createElement('div');
        fb.className = `checklist-item${puz.safeSolved ? ' checklist-done' : ''}`;
        fb.textContent = this.puzzleFeedbackVi;
        body.appendChild(fb);
      }

      if (!puz.safeSolved) {
        const clearB = document.createElement('button');
        clearB.className = 'ui-btn';
        clearB.textContent = 'Xóa số';
        clearB.addEventListener('click', () => {
          this.safeInputDigits = '';
          this.render();
        });
        const submitB = document.createElement('button');
        submitB.className = 'ui-btn ui-btn-primary';
        submitB.textContent = 'Xác nhận mã [Enter]';
        submitB.addEventListener('click', () => {
          const res = inspectOrUnlockSafe(this.nightRuntimeRef!, this.safeInputDigits);
          this.sound.playSwitchClick(res.ok);
          this.puzzleFeedbackVi = res.messageVi;
          if (res.ok) this.sound.playPickup();
          this.render();
        });
        foot.append(clearB, submitB);
      }
      closeBtn('Đóng bảng két [Esc]');
    } else if (this.activeModal === 'pause') {
      hdr.textContent = 'TẠM DỪNG';
      const addAction = (label: string, primary: boolean, onClick: () => void) => {
        const b = document.createElement('button');
        b.className = primary ? 'ui-btn ui-btn-primary' : 'ui-btn';
        b.textContent = label;
        b.addEventListener('click', onClick);
        body.appendChild(b);
      };
      addAction('Tiếp tục chơi', true, () => {
        this.activeModal = 'none';
        this.render();
      });
      addAction('Cài đặt', false, () => {
        this.activeModal = 'settings';
        this.render();
      });
      addAction('Bảng tra phím', false, () => {
        this.activeModal = 'keybinds';
        this.render();
      });
      addAction('Trở về menu chính', false, () => {
        if (this.hasUnsavedChanges) {
          this.activeModal = 'unsaved_confirm';
          this.render();
        } else {
          this.callbacks.onReturnToTitle(false);
        }
      });
    } else if (this.activeModal === 'unsaved_confirm') {
      hdr.textContent = 'CÓ TIẾN ĐỘ CHƯA LƯU';
      const p = document.createElement('p');
      p.textContent =
        'Bạn có tiến độ chưa lưu vào Danh sách hàng hóa. Rời đi ngay sẽ mất phần chưa lưu này.';
      body.appendChild(p);
      const stay = document.createElement('button');
      stay.className = 'ui-btn ui-btn-primary';
      stay.textContent = 'Tiếp tục chơi';
      stay.addEventListener('click', () => {
        this.activeModal = 'none';
        this.render();
      });
      const leave = document.createElement('button');
      leave.className = 'ui-btn';
      leave.textContent = 'Rời đi không lưu';
      leave.addEventListener('click', () => this.callbacks.onReturnToTitle(true));
      foot.append(stay, leave);
    }

    card.append(hdr, body, foot);
    backdrop.appendChild(card);
    this.root.appendChild(backdrop);
  }

  private renderTabModalContent(hdr: HTMLElement, body: HTMLElement, foot: HTMLElement): void {
    hdr.textContent = 'DANH SÁCH HÀNG HÓA, SỔ TAY & TÀI LIỆU (Ma tạm dừng)';
    const save = this.nightRuntimeRef?.save ?? this.currentSave;
    if (!save) return;

    const nav = document.createElement('div');
    nav.className = 'tab-nav';
    const addTab = (id: 'notebook' | 'fragments' | 'destiny_book', label: string, show = true) => {
      if (!show) return;
      const b = document.createElement('button');
      b.className = `ui-btn${this.tabSection === id ? ' active' : ''}`;
      b.textContent = label;
      b.addEventListener('click', () => {
        this.tabSection = id;
        this.render();
      });
      nav.appendChild(b);
    };
    addTab('notebook', 'Sổ tay & Danh sách', true);
    addTab('fragments', 'Mảnh ký ức', save.inventory.memoryFragmentsCollected.length > 0);
    addTab('destiny_book', 'Cuốn sổ định mệnh', save.inventory.hasDestinyNotebook);
    body.appendChild(nav);

    if (this.tabSection === 'notebook') {
      const c1 = document.createElement('div');
      c1.className = `checklist-item${save.dayProgress.day1CheckedSewing ? ' checklist-done' : ''}`;
      c1.textContent = `${save.dayProgress.day1CheckedSewing ? '✓' : '○'}  Khu Máy may chính`;
      const c2 = document.createElement('div');
      c2.className = `checklist-item${save.dayProgress.day1CheckedStorage ? ' checklist-done' : ''}`;
      c2.textContent = `${save.dayProgress.day1CheckedStorage ? '✓' : '○'}  Kho Vải & Thành phẩm`;
      body.append(c1, c2);

      if (save.notebookEntries.length > 0) {
        const t = document.createElement('div');
        t.style.color = 'var(--accent-warm)';
        t.style.fontWeight = '700';
        t.textContent = 'Ghi chép bàn giao trong Sổ tay Sang:';
        body.appendChild(t);
        for (const note of save.notebookEntries) {
          const item = document.createElement('div');
          item.className = 'checklist-item';
          item.textContent = `• ${note}`;
          body.appendChild(item);
        }
      }
    } else if (this.tabSection === 'fragments') {
      const collected = save.inventory.memoryFragmentsCollected;
      for (const id of collected) {
        const row = document.createElement('div');
        row.className = 'checklist-item';
        row.innerHTML = `<div><strong style="color:var(--accent-warm)">${FRAGMENT_LABELS[id].title}</strong><div style="font-size:13px">${FRAGMENT_LABELS[id].clue}</div></div>`;
        body.appendChild(row);
      }

      // Interactive Assembly Board unlocks ONLY when all 3 fragments are collected!
      if (collected.length === 3 && this.nightRuntimeRef) {
        const sub = document.createElement('div');
        sub.style.color = 'var(--accent-warm)';
        sub.style.fontWeight = '700';
        sub.style.marginTop = '6px';
        sub.textContent = save.inventory.fragmentsAssembled
          ? '✓ Đã ghép khớp! Mặt sau chỉ dẫn: Tủ đồ cũ của Cô Ba ở Khu Vệ sinh Đông Bắc.'
          : 'Bàn ghép Mảnh ký ức (chọn ô bằng ←/→ rồi bấm phím 1/2/3 hoặc bấm nút bên dưới):';
        body.appendChild(sub);

        const slots = save.inventory.fragmentBoardSlots;
        const grid = document.createElement('div');
        grid.className = 'assembly-grid';
        for (let i = 0; i < 3; i++) {
          const slot = document.createElement('div');
          slot.className = `assembly-slot${this.selectedAssemblySlot === i ? ' selected' : ''}${save.inventory.fragmentsAssembled ? ' solved' : ''}`;
          const placed = slots[i];
          slot.innerHTML = `<span style="font-family:var(--font-mono);font-size:11px;color:var(--text-muted)">Ô ${i + 1} (${i === 0 ? 'Trên' : i === 1 ? 'Giữa' : 'Dưới'})</span><strong>${placed ? FRAGMENT_LABELS[placed].title : '[Trống]'}</strong>`;
          slot.addEventListener('click', () => {
            this.selectedAssemblySlot = i as 0 | 1 | 2;
            this.render();
          });
          grid.appendChild(slot);
        }
        body.appendChild(grid);

        if (!save.inventory.fragmentsAssembled) {
          const picker = document.createElement('div');
          picker.className = 'tab-nav';
          (['frag_1', 'frag_2', 'frag_3'] as const).forEach((fid, idx) => {
            const b = document.createElement('button');
            b.className = 'ui-btn';
            b.textContent = `Đặt [${idx + 1}] ${FRAGMENT_LABELS[fid].title} vào Ô ${this.selectedAssemblySlot + 1}`;
            b.addEventListener('click', () => {
              const res = placeFragmentInSlot(this.nightRuntimeRef!, this.selectedAssemblySlot, fid);
              this.sound.playSwitchClick(res.ok);
              this.puzzleFeedbackVi = res.messageVi;
              this.render();
            });
            picker.appendChild(b);
          });
          body.appendChild(picker);
        }

        if (this.puzzleFeedbackVi) {
          const fb = document.createElement('div');
          fb.className = `checklist-item${save.inventory.fragmentsAssembled ? ' checklist-done' : ''}`;
          fb.textContent = this.puzzleFeedbackVi;
          body.appendChild(fb);
        }
      }
    } else if (this.tabSection === 'destiny_book') {
      const p1 = document.createElement('div');
      p1.className = 'checklist-item';
      p1.textContent =
        '«Điều tôi tận mắt chứng kiến năm 2002: dưới thời chủ cũ, một nữ công nhân may lâu năm — người vẫn hay vá áo giúp thợ mới — lao vào can cuộc ẩu đả và bị đâm chí mạng. Máu nhuộm đỏ chiếc áo lao động nhưng không ai gọi cấp cứu hay đưa bà đến bệnh viện.»';
      const p2 = document.createElement('div');
      p2.className = 'checklist-item';
      p2.textContent =
        '«Điều tôi biết về sau: công an kết luận là “tai nạn do xô xát”, mấy người liên quan bị tạm giam rồi thả. Chủ cũ đóng xưởng và bán lại cho chủ mới không biết sự thật. Vì sợ liên lụy, tôi chỉ dám giấu cuốn sổ này cho người sau tìm thấy.»';
      const p3 = document.createElement('div');
      p3.className = 'checklist-item';
      p3.style.borderLeft = '3px solid var(--accent-red-bright)';
      p3.textContent = `Trang cuối bị nhòe mực đỏ ghi dãy số két Phòng Chủ xưởng: «${DEFAULT_BALANCE.puzzles.safeHintText}»`;
      body.append(p1, p2, p3);
    }

    if (this.hintTextVi) {
      const hintBtn = document.createElement('button');
      hintBtn.className = 'ui-btn';
      hintBtn.textContent = 'Xem gợi ý';
      hintBtn.addEventListener('click', () => {
        const box = document.createElement('div');
        box.className = 'checklist-item';
        box.style.borderLeft = '3px solid var(--accent-warm)';
        box.textContent = `Gợi ý: ${this.hintTextVi}`;
        body.appendChild(box);
        hintBtn.disabled = true;
      });
      foot.appendChild(hintBtn);
    }
  }
}
