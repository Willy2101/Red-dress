import Phaser from 'phaser';
import type { GameAppContext } from '../GameAppContext.js';
import { InputManager } from '../input/InputManager.js';

export class Map1PtitScene extends Phaser.Scene {
  private inputMgr!: InputManager;
  private answered = false;

  constructor() {
    super('map1_ptit');
  }

  init(): void {
    this.answered = false;
  }

  create(): void {
    const app = this.registry.get('app') as GameAppContext;
    app.activeSave.chapter = 'map1_ptit';
    app.syncUiContext('Điện thoại phím bấm đang reo trong túi áo — bấm [E] để nghe máy.');

    const map = this.make.tilemap({ key: 'map1_ptit' });
    const tileset = map.addTilesetImage('red_dress_tileset', 'red_dress_tileset');
    if (tileset) {
      map.createLayer('floor', tileset, 0, 0);
      map.createLayer('walls', tileset, 0, 0);
      map.createLayer('props_low', tileset, 0, 0);
    }

    // Subtle PTIT sky backdrop overlay at top of ceremony ground
    this.add.image(320, 64, 'ptit_bg').setDisplaySize(480, 128).setAlpha(0.35);

    const spawn = map.findObject('npcs', (obj) => obj.name === 'spawn_sang');
    const sx = (spawn?.x ?? 320) + 8;
    const sy = (spawn?.y ?? 256) + 8;

    const sang = this.add.sprite(sx, sy, 'sang_ptit').setOrigin(0.5, 0.85);
    sang.setDepth(sang.y);

    // Blinking phone ring indicator next to Sang
    const phoneIcon = this.add.rectangle(sx + 16, sy - 20, 8, 12, 0xfef08a).setDepth(999);
    this.tweens.add({
      targets: phoneIcon,
      y: sy - 24,
      duration: 240,
      yoyo: true,
      repeat: -1,
    });

    this.cameras.main.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setZoom(1.38);
    this.cameras.main.centerOn(sx, sy - 16);

    this.inputMgr = new InputManager(this);
    app.sound.playSceneSting('day');
    app.sound.startPhoneRing();

    app.ui.showGameplayHud('MAP 1 · LỄ TỐT NGHIỆP PTIT (2005)', [
      '• Nghe điện thoại đang reo',
    ]);
    app.ui.setPrompt('[E] Nghe máy');

    this.events.once('shutdown', () => {
      app.sound.stopPhoneRingImmediately();
    });
  }

  override update(): void {
    const app = this.registry.get('app') as GameAppContext;
    const frame = this.inputMgr.poll();

    if (frame.escPressed) {
      app.ui.handleEsc();
      return;
    }

    if (app.ui.isDialogueOpen()) {
      if (frame.interactPressed) app.ui.advanceDialogue();
      return;
    }

    if (!this.answered && frame.interactPressed) {
      this.answered = true;
      // Rule: phone ring stops IMMEDIATELY and prompt disappears when pressing E
      app.sound.stopPhoneRingImmediately();
      app.ui.setPrompt('');
      app.ui.startDialogue(
        [
          {
            speaker: 'Sang (Tân cử nhân Quản trị Nhân sự — PTIT)',
            text: 'Alô, Tiến hả mày? Tao mới nhận bằng xong còn đang rầu thúi ruột chưa biết xin việc ở đâu đây...',
          },
          {
            speaker: 'Tiến (Qua điện thoại)',
            text: 'Ê mừng quá còn rầu gì nữa! Chú tao mới mua lại cái xưởng may dưới Bến Lức, đang thiếu gấp quản lý nhân công kiêm kiểm kê kho. Lương khá, lại gần quê tiện thăm ba mẹ mày lắm!',
          },
          {
            speaker: 'Sang',
            text: 'Thiệt hôn đó? Gần nhà mà lương ổn vậy thì tao nhận liền! Mai tao bắt xe khách về Bến Lức liền nha mày!',
          },
        ],
        () => {
          app.activeSave.chapter = 'map2_bus_gate';
          app.hasUnsavedChanges = true;
          this.scene.start('map2_gate');
        },
      );
    }
  }
}
