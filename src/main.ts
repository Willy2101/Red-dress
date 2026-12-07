import Phaser from 'phaser';
import './styles/ui.css';
import { SoundEngine } from './engine/audio/SoundEngine.js';
import { GameAppContext } from './engine/GameAppContext.js';
import { BootScene } from './engine/scenes/BootScene.js';
import { Map1PtitScene } from './engine/scenes/Map1PtitScene.js';
import { Map2GateScene } from './engine/scenes/Map2GateScene.js';
import { Map3DayScene } from './engine/scenes/Map3DayScene.js';
import { Map3NightScene } from './engine/scenes/Map3NightScene.js';
import { TitleScene } from './engine/scenes/TitleScene.js';
import { UIOverlay } from './engine/ui/UIOverlay.js';
import { BrowserFileStore } from './platform/browser-storage.js';
import { LocalStorageService } from './platform/storage.js';

const uiLayer = document.getElementById('ui-layer');
const canvasHost = document.getElementById('game-canvas-host');
if (!uiLayer || !canvasHost) {
  throw new Error('Không tìm thấy khung #ui-layer hoặc #game-canvas-host.');
}

// Internal QA 5-Stage Jump Menu is enabled ONLY in internal dev/QA builds (stripped from beta/prod)
const qaMenuEnabled = Boolean(import.meta.env.DEV || import.meta.env.VITE_ENABLE_QA_MENU === 'true');

const storage = new LocalStorageService(new BrowserFileStore());
const initialSettings = storage.loadSettings();
const initialHistory = storage.loadEndingsHistory();
const sound = new SoundEngine(initialSettings);
const app = new GameAppContext(storage, sound, qaMenuEnabled);

const ui = new UIOverlay(
  uiLayer,
  sound,
  {
    onNewGame: () => app.startNewGame(),
    onContinueGame: () => app.continueSavedGame(),
    onQaJumpStage: (stageId) => app.jumpToQaStage(stageId),
    onSaveSettings: (next) => storage.saveSettings(next),
    onSaveRealSlot: (confirmOverwrite) =>
      storage.saveRealSlot(app.activeSave, { confirmOverwrite, qaMode: app.qaMode }),
    onReturnToTitle: () => app.returnToTitle(),
    onReloadAfterBadEnding: () => app.reloadLatestCheckpointAfterBadEnding(),
  },
  initialSettings,
  initialHistory,
);
app.ui = ui;

const game = new Phaser.Game({
  type: Phaser.AUTO,
  parent: 'game-canvas-host',
  width: 480,
  height: 270,
  backgroundColor: '#07090e',
  pixelArt: true,
  roundPixels: true,
  scale: {
    mode: Phaser.Scale.FIT,
    autoCenter: Phaser.Scale.CENTER_BOTH,
  },
  physics: {
    default: 'arcade',
    arcade: {
      gravity: { x: 0, y: 0 },
      debug: false,
    },
  },
  scene: [BootScene, TitleScene, Map1PtitScene, Map2GateScene, Map3DayScene, Map3NightScene],
});

app.game = game;
game.registry.set('app', app);
Object.assign(window, { game, redDressApp: app });
