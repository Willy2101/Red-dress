import Phaser from 'phaser';
import { DEFAULT_BALANCE } from '../../core/balance.js';
import type { GameAppContext } from '../GameAppContext.js';
import { InputManager } from '../input/InputManager.js';

export class Map2GateScene extends Phaser.Scene {
  private inputMgr!: InputManager;
  private player!: Phaser.Physics.Arcade.Sprite;
  private ownerPos = { x: 320, y: 208 };
  private hasMoved = false;
  private lagTimerSec = 0;
  private greetedOwner = false;
  private stepTimer = 0;

  constructor() {
    super('map2_gate');
  }

  init(): void {
    this.hasMoved = false;
    this.lagTimerSec = 0;
    this.greetedOwner = false;
    this.stepTimer = 0;
  }

  create(): void {
    const app = this.registry.get('app') as GameAppContext;
    app.activeSave.chapter = 'map2_bus_gate';
    app.syncUiContext('Đi thẳng lên cổng xưởng may (WASD hoặc phím mũi tên) và bấm [E] chào Chủ xưởng.');

    const map = this.make.tilemap({ key: 'map2_gate' });
    const tileset = map.addTilesetImage('red_dress_tileset', 'red_dress_tileset');
    let wallsLayer: Phaser.Tilemaps.TilemapLayer | null = null;
    if (tileset) {
      map.createLayer('floor', tileset, 0, 0);
      wallsLayer = map.createLayer('walls', tileset, 0, 0);
      const propsLow = map.createLayer('props_low', tileset, 0, 0);
      wallsLayer?.setCollisionByProperty({ collides: true });
      propsLow?.setCollisionByProperty({ collides: true });
    }

    const spawn = map.findObject('npcs', (o) => o.name === 'spawn_sang');
    const tienObj = map.findObject('npcs', (o) => o.name === 'npc_tien');
    const ownerObj = map.findObject('npcs', (o) => o.name === 'npc_owner');

    this.player = this.physics.add.sprite((spawn?.x ?? 320) + 8, (spawn?.y ?? 400) + 8, 'sang_factory');
    this.player.setOrigin(0.5, 0.85);
    this.player.body?.setSize(14, 10);
    this.player.body?.setOffset(5, 34);
    this.player.setCollideWorldBounds(true);

    if (wallsLayer) {
      this.physics.add.collider(this.player, wallsLayer);
    }

    const tien = this.add.sprite((tienObj?.x ?? 320) + 8, (tienObj?.y ?? 272) + 8, 'tien').setOrigin(0.5, 0.85);
    tien.setDepth(tien.y);

    this.ownerPos = { x: (ownerObj?.x ?? 320) + 8, y: (ownerObj?.y ?? 208) + 8 };
    const owner = this.add.sprite(this.ownerPos.x, this.ownerPos.y, 'owner').setOrigin(0.5, 0.85);
    owner.setDepth(owner.y);

    this.physics.world.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setZoom(1.38);
    this.cameras.main.startFollow(this.player, true, 0.14, 0.14);

    this.inputMgr = new InputManager(this);

    // Rule: short bus cutscene to Bến Lức first, then hand over walking control
    app.ui.showCutscene({
      titleVi: 'BẾN XE MIỀN TÂY → BẾN LỨC, LONG AN (2005)',
      bodyVi:
        'Sáng hôm sau, Sang xách ba lô lên chuyến xe khách sớm về Bến Lức. Tiến đón Sang ngay đầu đường nhựa dẫn vào cổng xưởng may của chú mình.',
      buttonLabelVi: 'Xuống xe tới cổng xưởng',
      onDone: () => {
        app.sound.playSceneSting('day');
        app.ui.showGameplayHud('MAP 2 · CỔNG XƯỞNG MAY BẾN LỨC', [
          '• Theo Tiến tới cổng gặp Chủ xưởng',
        ]);
        app.ui.setPrompt('WASD hoặc phím mũi tên để đi');
      },
    });
  }

  override update(_time: number, delta: number): void {
    const app = this.registry.get('app') as GameAppContext;
    const frame = this.inputMgr.poll();
    const dt = delta / 1000;

    if (frame.escPressed) {
      app.ui.handleEsc();
      return;
    }

    if (app.ui.isDialogueOpen()) {
      this.player.setVelocity(0, 0);
      if (frame.interactPressed) app.ui.advanceDialogue();
      return;
    }

    if (app.ui.isBlockingInput()) {
      this.player.setVelocity(0, 0);
      return;
    }

    const speed = frame.sprintHeld
      ? DEFAULT_BALANCE.player.sprintSpeedPxPerSec
      : DEFAULT_BALANCE.player.walkSpeedPxPerSec;

    const len = Math.hypot(frame.moveX, frame.moveY);
    if (len > 0) {
      if (!this.hasMoved) {
        this.hasMoved = true;
        // Rule: WASD hint hides as soon as Sang starts moving
        app.ui.setPrompt('');
      }
      this.player.setVelocity((frame.moveX / len) * speed, (frame.moveY / len) * speed);
      this.stepTimer += dt;
      if (this.stepTimer >= (frame.sprintHeld ? 0.24 : 0.36)) {
        this.stepTimer = 0;
        app.sound.playFootstep(frame.sprintHeld);
      }
    } else {
      this.player.setVelocity(0, 0);
    }
    this.player.setDepth(this.player.y);

    // Tiến occasionally calls out if Sang lags behind
    const distOwner = Phaser.Math.Distance.Between(this.player.x, this.player.y, this.ownerPos.x, this.ownerPos.y);
    if (!this.greetedOwner && distOwner > 64) {
      this.lagTimerSec += dt;
      if (this.lagTimerSec > 7.5) {
        this.lagTimerSec = 0;
        app.ui.showOverheadBubble('Tiến: «Đi lẹ lên Sang ơi, chú tao đứng đợi trước cổng kìa!»', 2800);
      }
    }

    if (!this.greetedOwner && distOwner <= 54) {
      app.ui.setPrompt('[E] Chào chủ xưởng');
      if (frame.interactPressed) {
        this.greetedOwner = true;
        app.ui.setPrompt('');
        app.ui.startDialogue(
          [
            {
              speaker: 'Tiến',
              text: 'Chú ơi, đây là Sang — bạn thân con mới tốt nghiệp PTIT ngành Quản trị Nhân sự nè chú!',
            },
            {
              speaker: 'Chủ xưởng (Tóc muối tiêu, đeo kính)',
              text: 'Chào cháu Sang! Xưởng này chú mới mua lại ít lâu, đang cần người lanh lợi lo quản lý anh chị em công nhân với kiểm kê kho, máy móc. Làm tốt cuối tháng chú thưởng thêm hậu hĩnh nha!',
            },
            {
              speaker: 'Sang',
              text: 'Dạ con cảm ơn chú tin tưởng! Con sẽ ráng làm đàng hoàng, kiểm kê rõ ràng từng khu một ạ.',
            },
            {
              speaker: 'Tiến',
              text: 'Rồi tao bàn giao bạn vàng lại cho chú nha. Tao tranh thủ bắt xe về lại thành phố đây, có gì gọi tao nghe Sang!',
            },
          ],
          () => {
            app.activeSave.chapter = 'map3_day1';
            app.hasUnsavedChanges = true;
            this.scene.start('map3_day');
          },
        );
      }
    } else if (this.hasMoved && !this.greetedOwner) {
      app.ui.setPrompt('');
    }
  }
}
