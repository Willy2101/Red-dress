import type { Settings } from '../../core/types.js';

/**
 * Silent Horror procedural Web Audio engine (DESIGN.md section 3):
 * - Title BGM loop that fades out cleanly (1000ms) when entering gameplay
 * - No continuous BGM during gameplay — only 3-5s scene intro stings & Foley SFX
 * - Nighttime proximity heartbeat, directional rain near broken glass, breathing, pickup & scare SFX
 */
export class SoundEngine {
  private ctx: AudioContext | null = null;
  private titleOsc: OscillatorNode | null = null;
  private titleGain: GainNode | null = null;
  private ringTimer: ReturnType<typeof setInterval> | null = null;
  private rainNode: AudioBufferSourceNode | null = null;
  private rainGain: GainNode | null = null;
  private settings: Settings;

  constructor(settings: Settings) {
    this.settings = structuredClone(settings);
  }

  private ensureContext(): AudioContext | null {
    if (typeof window === 'undefined') return null;
    if (!this.ctx) {
      const AudioCtx =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      if (!AudioCtx) return null;
      this.ctx = new AudioCtx();
    }
    if (this.ctx.state === 'suspended') {
      void this.ctx.resume();
    }
    return this.ctx;
  }

  updateSettings(settings: Settings): void {
    this.settings = structuredClone(settings);
    if (this.titleGain && this.ctx) {
      this.titleGain.gain.setTargetAtTime(this.musicVol() * 0.14, this.ctx.currentTime, 0.08);
    }
  }

  private musicVol(): number {
    return this.settings.volume.master * this.settings.volume.music;
  }

  private sfxVol(): number {
    return this.settings.volume.master * this.settings.volume.sfx;
  }

  startTitleBgm(): void {
    const ctx = this.ensureContext();
    if (!ctx || this.titleOsc) return;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = 'sine';
    osc.frequency.value = 65.4;
    gain.gain.value = this.musicVol() * 0.14;
    osc.connect(gain).connect(ctx.destination);
    osc.start();
    this.titleOsc = osc;
    this.titleGain = gain;
  }

  fadeOutTitleBgm(durationMs = 1000): void {
    if (!this.ctx || !this.titleGain || !this.titleOsc) return;
    const now = this.ctx.currentTime;
    const osc = this.titleOsc;
    this.titleGain.gain.cancelScheduledValues(now);
    this.titleGain.gain.setValueAtTime(this.titleGain.gain.value, now);
    this.titleGain.gain.linearRampToValueAtTime(0.0001, now + durationMs / 1000);
    setTimeout(() => {
      try {
        osc.stop();
        osc.disconnect();
      } catch {
        // already stopped
      }
    }, durationMs + 50);
    this.titleOsc = null;
    this.titleGain = null;
  }

  playTone(freq: number, durationSec: number, type: OscillatorType = 'triangle', volScale = 0.2): void {
    const ctx = this.ensureContext();
    if (!ctx) return;
    const now = ctx.currentTime;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = type;
    osc.frequency.value = freq;
    gain.gain.setValueAtTime(Math.max(0.0001, this.sfxVol() * volScale), now);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + durationSec);
    osc.connect(gain).connect(ctx.destination);
    osc.start(now);
    osc.stop(now + durationSec + 0.02);
  }

  playSceneSting(mood: 'day' | 'dusk' | 'horror'): void {
    const notes = mood === 'day' ? [262, 330, 392] : mood === 'dusk' ? [220, 208, 175] : [130, 123, 98];
    notes.forEach((f, idx) => {
      setTimeout(() => this.playTone(f, 0.9, 'sine', 0.15), idx * 320);
    });
  }

  playDialogueBlip(): void {
    this.playTone(540, 0.045, 'square', 0.06);
  }

  playFootstep(sprinting: boolean): void {
    this.playTone(sprinting ? 140 : 95, 0.06, 'triangle', sprinting ? 0.1 : 0.05);
  }

  playChime(): void {
    this.playTone(660, 0.14, 'sine', 0.14);
    setTimeout(() => this.playTone(880, 0.18, 'sine', 0.14), 110);
  }

  playPickup(): void {
    this.playTone(740, 0.09, 'triangle', 0.14);
    setTimeout(() => this.playTone(980, 0.12, 'triangle', 0.12), 75);
  }

  playSwitchClick(ok: boolean): void {
    this.playTone(ok ? 520 : 190, 0.08, ok ? 'square' : 'sawtooth', 0.12);
  }

  playHeavyBreath(): void {
    this.playTone(170, 0.24, 'sine', 0.09);
  }

  playHeartbeat(intensity: number): void {
    if (intensity <= 0.04) return;
    const vol = Math.min(0.32, 0.06 + intensity * 0.24);
    this.playTone(58, 0.11, 'sine', vol);
    setTimeout(() => this.playTone(50, 0.13, 'sine', vol * 0.8), 150);
  }

  playGlassShatterAndScream(): void {
    // High dissonant glass crash + eerie shriek
    [1400, 1950, 2600].forEach((f, i) => {
      setTimeout(() => this.playTone(f, 0.16, 'sawtooth', 0.2), i * 45);
    });
    setTimeout(() => {
      this.playTone(720, 0.75, 'sawtooth', 0.28);
      this.playTone(340, 0.85, 'square', 0.22);
    }, 140);
  }

  playJumpscareSting(): void {
    this.playTone(92, 0.9, 'sawtooth', 0.36);
    this.playTone(622, 0.75, 'square', 0.22);
  }

  startRainAmbience(): void {
    const ctx = this.ensureContext();
    if (!ctx || this.rainNode) return;
    const bufferSize = ctx.sampleRate * 2;
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      data[i] = Math.random() * 2 - 1;
    }
    const src = ctx.createBufferSource();
    src.buffer = buffer;
    src.loop = true;

    const filter = ctx.createBiquadFilter();
    filter.type = 'bandpass';
    filter.frequency.value = 950;
    filter.Q.value = 0.7;

    const gain = ctx.createGain();
    gain.gain.value = 0.001;
    src.connect(filter).connect(gain).connect(ctx.destination);
    src.start();
    this.rainNode = src;
    this.rainGain = gain;
  }

  setRainIntensity(level01: number): void {
    if (!this.ctx || !this.rainGain) return;
    const clamped = Math.max(0, Math.min(1, level01));
    const target = Math.max(0.0001, this.sfxVol() * (0.015 + clamped * 0.11));
    this.rainGain.gain.setTargetAtTime(target, this.ctx.currentTime, 0.15);
  }

  stopRainAmbience(): void {
    if (this.rainNode) {
      try {
        this.rainNode.stop();
        this.rainNode.disconnect();
      } catch {
        // already stopped
      }
      this.rainNode = null;
      this.rainGain = null;
    }
  }

  startPhoneRing(): void {
    if (this.ringTimer) return;
    const burst = () => {
      this.playTone(820, 0.14, 'square', 0.12);
      setTimeout(() => this.playTone(960, 0.14, 'square', 0.12), 180);
    };
    burst();
    this.ringTimer = setInterval(burst, 1500);
  }

  stopPhoneRingImmediately(): void {
    if (this.ringTimer) {
      clearInterval(this.ringTimer);
      this.ringTimer = null;
    }
  }
}
