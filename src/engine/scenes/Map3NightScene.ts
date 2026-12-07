import Phaser from 'phaser';
import {
  createGhostRuntime,
  notifyGhostPlayerEnteredHiding,
  tickGhostAI,
  type GhostRuntime,
} from '../../core/ai.js';
import { DEFAULT_BALANCE } from '../../core/balance.js';
import {
  evaluateBadEnding,
  evaluateEscapeEnding,
  resolveBrokenWindowCutsceneEnd,
} from '../../core/endings.js';
import {
  canLeaveThroughExit,
  pickupDestinyNotebook,
  pickupMemoryFragment,
  unlockSideGate,
} from '../../core/puzzles.js';
import {
  createNightRuntime,
  enterHidingSpot,
  enterSafeZone,
  exitHidingSpot,
  getContextualHintVi,
  leaveSafeZone,
  pressTab,
  tickPlayerSanity,
  tickPlayerStamina,
  toggleFlashlight,
} from '../../core/state.js';
import type { FragmentId, NightRuntimeState } from '../../core/types.js';
import {
  findShortestRoomPath,
  type FactoryMapGraph,
} from '../../maps/graph.js';
import { parseFactoryMapGraphFromTmj } from '../../maps/tiled-loader.js';
import type { GameAppContext } from '../GameAppContext.js';
import { InputManager } from '../input/InputManager.js';

interface NamedBox {
  name: string;
  x: number;
  y: number;
  left: number;
  top: number;
  width: number;
  height: number;
}

export class Map3NightScene extends Phaser.Scene {
  private inputMgr!: InputManager;
  private player!: Phaser.Physics.Arcade.Sprite;
  private ghostSprite!: Phaser.GameObjects.Sprite;
  private wallsLayer: Phaser.Tilemaps.TilemapLayer | null = null;
  private graph!: FactoryMapGraph;
  private runtime!: NightRuntimeState;
  private ghost!: GhostRuntime;
  private boxes = new Map<string, NamedBox>();
  private fragmentSprites = new Map<FragmentId, Phaser.GameObjects.Rectangle>();
  private lightCanvasTex!: Phaser.Textures.CanvasTexture;

  private facingAngle = -Math.PI / 2;
  private ghostFacingAngle = Math.PI / 2;
  private stepTimer = 0;
  private breathTimer = 0;
  private heartbeatTimer = 0;
  private tutorialCutscenePlayed = false;
  private tutorialHideElapsedSec = 0;
  private endingTriggered = false;

  constructor() {
    super('map3_night');
  }

  init(): void {
    this.boxes.clear();
    this.fragmentSprites.clear();
    this.facingAngle = -Math.PI / 2;
    this.ghostFacingAngle = Math.PI / 2;
    this.stepTimer = 0;
    this.breathTimer = 0;
    this.heartbeatTimer = 0;
    this.tutorialCutscenePlayed = false;
    this.tutorialHideElapsedSec = 0;
    this.endingTriggered = false;
  }

  create(): void {
    const app = this.registry.get('app') as GameAppContext;
    app.activeSave.chapter = 'map3_night3';
    this.runtime = createNightRuntime(app.activeSave, { qaMode: app.qaMode });
    this.runtime.save = app.activeSave; // keep single authoritative reference for saves/UI
    app.ui.attachNightRuntime(this.runtime);

    // Parse real Tiled JSON into FactoryMapGraph (Golden Rule #4: ZERO hardcoded coords!)
    const cachedMap = this.cache.tilemap.get('map3_factory');
    this.graph = parseFactoryMapGraphFromTmj(cachedMap.data);

    const map = this.make.tilemap({ key: 'map3_factory' });
    const tileset = map.addTilesetImage('red_dress_tileset', 'red_dress_tileset');
    let propsLowLayer: Phaser.Tilemaps.TilemapLayer | null = null;
    if (tileset) {
      map.createLayer('floor', tileset, 0, 0);
      this.wallsLayer = map.createLayer('walls', tileset, 0, 0);
      propsLowLayer = map.createLayer('props_low', tileset, 0, 0);
      const propsHigh = map.createLayer('props_high', tileset, 0, 0);
      this.wallsLayer?.setCollisionByProperty({ collides: true });
      propsLowLayer?.setCollisionByProperty({ collides: true });
      propsHigh?.setDepth(820);
    }

    const indexLayer = (layerName: string) => {
      const layer = map.getObjectLayer(layerName);
      if (!layer) return;
      for (const obj of layer.objects) {
        if (!obj.name) continue;
        const w = obj.width ?? 16;
        const h = obj.height ?? 16;
        const left = obj.x ?? 0;
        const top = obj.y ?? 0;
        this.boxes.set(obj.name, {
          name: obj.name,
          x: left + w / 2,
          y: top + h / 2,
          left,
          top,
          width: w,
          height: h,
        });
      }
    };
    indexLayer('zones');
    indexLayer('interactables');
    indexLayer('hiding_spots');
    indexLayer('patrol_routes');
    indexLayer('npcs');

    // Room sign plaques so player navigates without minimap
    for (const room of Object.values(this.graph.rooms)) {
      const box = this.boxes.get(room.id);
      if (!box) continue;
      this.add
        .text(box.x, box.top + 10, room.labelVi, {
          fontFamily: 'JetBrains Mono, monospace',
          fontSize: '8px',
          color: '#cbd5e1',
          backgroundColor: '#07090ecc',
          padding: { x: 4, y: 2 },
        })
        .setOrigin(0.5, 0)
        .setDepth(830);
    }

    // Spawn visible paper markers for uncollected Memory Fragments
    const fragIds: readonly FragmentId[] = ['frag_1', 'frag_2', 'frag_3'];
    for (const fid of fragIds) {
      if (this.runtime.save.inventory.memoryFragmentsCollected.includes(fid)) continue;
      const box = this.boxes.get(`clue_${fid}`);
      if (!box) continue;
      const paper = this.add.rectangle(box.x, box.y, 10, 12, 0xfef9c3).setStrokeStyle(1, 0x991b1b);
      paper.setDepth(box.y - 4);
      this.fragmentSprites.set(fid, paper);
    }

    // Spawn Sang at Manager Room (Safe Zone)
    const spawn = this.boxes.get('spawn_sang_manager') ?? this.boxes.get('manager_room') ?? { x: 144, y: 608 };
    this.player = this.physics.add.sprite(spawn.x, spawn.y, 'sang_factory').setOrigin(0.5, 0.85);
    this.player.body?.setSize(12, 10);
    this.player.body?.setOffset(6, 34);
    this.player.setCollideWorldBounds(true);

    if (this.wallsLayer) this.physics.add.collider(this.player, this.wallsLayer);
    if (propsLowLayer) this.physics.add.collider(this.player, propsLowLayer);

    // Spawn Red Dress Ghost at safe reload spawn (outside Manager Room)
    const ghostStartRoomId = this.graph.safeReloadGhostRoomId;
    const ghostStartNode = this.graph.rooms[ghostStartRoomId];
    this.ghost = createGhostRuntime(ghostStartRoomId);
    this.ghostSprite = this.add
      .sprite(ghostStartNode?.xPx ?? 480, ghostStartNode?.yPx ?? 256, 'red_dress')
      .setOrigin(0.5, 0.85);
    this.ghostSprite.setDepth(this.ghostSprite.y);
    // Keep ghost hidden until broken window trigger if tutorial hasn't run yet
    if (!this.runtime.save.dayProgress.tutorialChaseCompleted) {
      this.ghostSprite.setVisible(false);
    } else {
      this.runtime.inTutorialChase = false;
      this.tutorialCutscenePlayed = true;
    }

    // Screen-space dynamic darkness + flashlight cone + powered rooms canvas texture (480x270)
    if (this.textures.exists('night_light_overlay')) {
      this.textures.remove('night_light_overlay');
    }
    const createdTex = this.textures.createCanvas('night_light_overlay', 480, 270);
    if (!createdTex) throw new Error('Không khởi tạo được lớp ánh sáng đêm.');
    this.lightCanvasTex = createdTex;
    this.add
      .image(0, 0, 'night_light_overlay')
      .setOrigin(0, 0)
      .setScrollFactor(0)
      .setDepth(860);

    this.physics.world.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setZoom(1.38);
    this.cameras.main.startFollow(this.player, true, 0.14, 0.14);

    this.inputMgr = new InputManager(this);
    app.sound.playSceneSting('horror');
    app.sound.startRainAmbience();
    this.refreshHud(app);

    if (!this.runtime.save.dayProgress.tutorialChaseCompleted) {
      app.ui.startDialogue([
        {
          speaker: 'Sang (Bật đèn pin)',
          text: 'Cúp điện thiệt rồi... Chú Bảy nói Phòng Điện ở cuối Hành lang Kính phía Tây Bắc. Mình ra kiểm tra thử coi sao.',
        },
      ]);
    }

    this.events.once('shutdown', () => {
      app.sound.stopRainAmbience();
      app.ui.attachNightRuntime(null);
    });
  }

  private refreshHud(app: GameAppContext): void {
    const objectives: string[] = [];
    if (!this.runtime.save.dayProgress.tutorialChaseCompleted) {
      objectives.push(
        this.tutorialCutscenePlayed
          ? '• CHẠY! (Giữ Shift) tới khúc cua và bấm [E] nấp vào tủ!'
          : '• Đi dọc Hành lang Kính lên kiểm tra Phòng Điện (Tây Bắc)',
      );
    } else {
      if (!this.runtime.save.puzzles.breakerSolved) {
        objectives.push('• Cấp điện lại ở Phòng Điện (Khóa số & Cầu dao)');
      } else {
        objectives.push('✓ Điện đã cấp — Cửa chính đã mở chốt (bấm Rời xưởng để thoát)');
      }
      objectives.push('• Tìm đường thoát an toàn (Phòng Quản lý là Khu An Toàn để lưu)');
    }
    app.syncUiContext(getContextualHintVi(this.runtime));
    app.ui.showGameplayHud('ĐÊM NGÀY 3 · SINH TỒN', objectives, true);
  }

  private detectCurrentRoomId(x: number, y: number): string {
    for (const room of Object.values(this.graph.rooms)) {
      const box = this.boxes.get(room.id);
      if (!box) continue;
      if (x >= box.left && x <= box.left + box.width && y >= box.top && y <= box.top + box.height) {
        return room.id;
      }
    }
    return this.runtime.currentRoomId;
  }

  private hasWallLineOfSight(x1: number, y1: number, x2: number, y2: number): boolean {
    if (!this.wallsLayer) return true;
    const dist = Phaser.Math.Distance.Between(x1, y1, x2, y2);
    const steps = Math.max(1, Math.ceil(dist / 10));
    for (let i = 1; i < steps; i++) {
      const t = i / steps;
      const sx = x1 + (x2 - x1) * t;
      const sy = y1 + (y2 - y1) * t;
      const tile = this.wallsLayer.getTileAtWorldXY(sx, sy);
      if (tile && tile.collides) return false;
    }
    return true;
  }

  private triggerBrokenWindowEvent(app: GameAppContext): void {
    this.tutorialCutscenePlayed = true;
    this.player.setVelocity(0, 0);
    app.sound.playGlassShatterAndScream();
    this.cameras.main.shake(380, 0.014);

    // Place broken glass visual & Ma áo đỏ ahead in Glass Corridor
    const winBox = this.boxes.get('zone_tutorial_window_break');
    if (winBox) {
      this.ghostSprite.setPosition(winBox.x, winBox.y - 34);
      this.ghostSprite.setVisible(true);
    }

    const startTutorialChase = () => {
      app.recordSeenCutscene('night3_window_break');
      resolveBrokenWindowCutsceneEnd(this.runtime);
      this.ghost.state = 'chase';
      this.refreshHud(app);
      app.ui.showToast('CHẠY! Giữ [Shift] chạy xuống khúc cua bên phải và nấp vào tủ!', 3600);
    };

    app.ui.showCutscene({
      cutsceneId: 'night3_window_break',
      titleVi: 'CHOANG!! — CỬA KÍNH VỠ TAN',
      bodyVi:
        'Giữa cơn mưa giông và tia chớp, cửa kính Hành lang Kính vỡ tung! Một bóng người mặc áo đỏ tóc đen dài nhảy thẳng vào hành lang phía trước và thét lên chói tai!',
      spriteUrl: '/assets/sprites/red_dress.png',
      buttonLabelVi: 'CHẠY NGAY! [Shift]',
      isJumpscare: true,
      onDone: startTutorialChase,
    });
  }

  private triggerBadEnding(app: GameAppContext, cause: 'caught' | 'sanity_zero'): void {
    if (this.endingTriggered) return;
    this.endingTriggered = true;
    this.player.setVelocity(0, 0);
    app.sound.stopRainAmbience();
    const outcome = evaluateBadEnding(cause);
    app.recordUnlockedEnding(outcome.endingId);
    app.ui.showEndingSequence(outcome, () => app.returnToTitle());
  }

  private triggerEscapeEnding(app: GameAppContext, exitDoor: 'main_door' | 'side_gate'): void {
    if (this.endingTriggered) return;
    this.endingTriggered = true;
    this.player.setVelocity(0, 0);
    app.sound.stopRainAmbience();
    const outcome = evaluateEscapeEnding(this.runtime, exitDoor);
    app.recordUnlockedEnding(outcome.endingId);
    app.ui.showEndingSequence(outcome, () => app.returnToTitle());
  }

  private updateGhostMovement(dt: number, herdingRoomId: string | null): void {
    if (!this.ghostSprite.visible) return;

    const speed =
      this.ghost.state === 'chase'
        ? DEFAULT_BALANCE.ghost.chaseSpeedPxPerSec
        : this.ghost.state === 'hesitate'
          ? 0
          : DEFAULT_BALANCE.ghost.patrolSpeedPxPerSec;

    if (speed <= 0) return;

    let targetX = this.ghostSprite.x;
    let targetY = this.ghostSprite.y;

    if (this.runtime.inTutorialChase) {
      // In tutorial chase, ghost steadily walks down Glass Corridor past the locker
      const locker = this.boxes.get('hide_tutorial_locker');
      if (this.runtime.isHiding) {
        this.tutorialHideElapsedSec += dt;
        // Walk south past the turn toward SW junction so player hears footsteps pass
        const sw = this.graph.rooms.south_west_junction;
        targetX = sw?.xPx ?? 256;
        targetY = sw?.yPx ?? 600;
      } else if (locker) {
        // Follow player down Glass Corridor without catching them during tutorial
        targetX = this.player.x;
        targetY = Math.min(this.player.y - 28, locker.y);
      }
    } else if (this.ghost.state === 'chase') {
      // Real chase: pursue player, with gentle flanking bias when herding toward uncollected fragment/notebook
      targetX = this.player.x;
      targetY = this.player.y;
      if (herdingRoomId && this.graph.rooms[herdingRoomId]) {
        const herdRoom = this.graph.rooms[herdingRoomId]!;
        const dx = this.player.x - herdRoom.xPx;
        const dy = this.player.y - herdRoom.yPx;
        const mag = Math.hypot(dx, dy);
        if (mag > 40) {
          targetX += (dx / mag) * 24;
          targetY += (dy / mag) * 24;
        }
      }
    } else if (this.ghost.state === 'search' && this.ghost.lastSeenRoomId) {
      const targetNode = this.graph.rooms[this.ghost.lastSeenRoomId];
      if (targetNode) {
        targetX = targetNode.xPx;
        targetY = targetNode.yPx;
      }
    } else {
      // Patrol along Tiled patrolRoutes
      const route = this.graph.patrolRoutes[this.ghost.routeIndex % this.graph.patrolRoutes.length];
      if (route && route.length > 0) {
        const destRoomId = route[this.ghost.waypointIndex % route.length]!;
        const currentGhostRoom = this.detectCurrentRoomId(this.ghostSprite.x, this.ghostSprite.y);
        const path = findShortestRoomPath(this.graph, currentGhostRoom, destRoomId);
        const nextStepId = path && path.length > 1 ? path[1]! : destRoomId;
        const nextNode = this.graph.rooms[nextStepId];
        if (nextNode) {
          targetX = nextNode.xPx;
          targetY = nextNode.yPx;
          if (Phaser.Math.Distance.Between(this.ghostSprite.x, this.ghostSprite.y, targetX, targetY) < 18) {
            if (nextStepId === destRoomId) {
              this.ghost.waypointIndex++;
              if (this.ghost.waypointIndex >= route.length) {
                this.ghost.waypointIndex = 0;
                this.ghost.routeIndex = (this.ghost.routeIndex + 1) % this.graph.patrolRoutes.length;
              }
            }
          }
        }
      }
    }

    const dx = targetX - this.ghostSprite.x;
    const dy = targetY - this.ghostSprite.y;
    const dist = Math.hypot(dx, dy);
    if (dist > 2) {
      const step = Math.min(dist, speed * dt);
      this.ghostSprite.x += (dx / dist) * step;
      this.ghostSprite.y += (dy / dist) * step;
      this.ghostFacingAngle = Math.atan2(dy, dx);
    }
    this.ghostSprite.setDepth(this.ghostSprite.y);
  }

  private renderDarknessAndFlashlight(): void {
    const ctx = this.lightCanvasTex.getContext();
    const cam = this.cameras.main;
    const w = 480;
    const h = 270;

    ctx.globalCompositeOperation = 'source-over';
    ctx.clearRect(0, 0, w, h);
    // Dim ambient night veil — even with flashlight OFF, Sang dimly sees nearby floor/walls!
    ctx.fillStyle = this.runtime.isHiding ? 'rgba(3, 5, 10, 0.94)' : 'rgba(5, 8, 16, 0.85)';
    ctx.fillRect(0, 0, w, h);

    // Helper: convert world coords into 480x270 screen coords accounting for camera zoom
    const toScreen = (wx: number, wy: number) => ({
      sx: (wx - cam.worldView.x) * cam.zoom,
      sy: (wy - cam.worldView.y) * cam.zoom,
    });

    ctx.globalCompositeOperation = 'destination-out';

    // 1. Powered rooms when factory power is enabled (only isPoweredLightZone rooms light up!)
    if (this.runtime.save.puzzles.powerEnabled) {
      for (const room of Object.values(this.graph.rooms)) {
        if (!room.isPoweredLightZone) continue;
        const box = this.boxes.get(room.id);
        if (!box) continue;
        const tl = toScreen(box.left, box.top);
        const rw = box.width * cam.zoom;
        const rh = box.height * cam.zoom;
        ctx.fillStyle = 'rgba(0, 0, 0, 0.62)';
        ctx.fillRect(tl.sx, tl.sy, rw, rh);
      }
    }

    // 2. Soft glow near Sang's feet (always visible even when flashlight is off)
    const pScreen = toScreen(this.player.x, this.player.y - 12);
    const feetGrad = ctx.createRadialGradient(pScreen.sx, pScreen.sy, 6, pScreen.sx, pScreen.sy, 46);
    feetGrad.addColorStop(0, 'rgba(0, 0, 0, 0.62)');
    feetGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');
    ctx.fillStyle = feetGrad;
    ctx.beginPath();
    ctx.arc(pScreen.sx, pScreen.sy, 46, 0, Math.PI * 2);
    ctx.fill();

    // 3. Directional Flashlight Cone (F toggle; auto-off while hiding)
    if (this.runtime.flashlightOn && !this.runtime.isHiding) {
      const coneLen = 155;
      const spread = 0.44;
      const tipX = pScreen.sx + Math.cos(this.facingAngle) * coneLen;
      const tipY = pScreen.sy + Math.sin(this.facingAngle) * coneLen;
      const coneGrad = ctx.createRadialGradient(pScreen.sx, pScreen.sy, 8, pScreen.sx, pScreen.sy, coneLen);
      coneGrad.addColorStop(0, 'rgba(0, 0, 0, 0.96)');
      coneGrad.addColorStop(0.75, 'rgba(0, 0, 0, 0.72)');
      coneGrad.addColorStop(1, 'rgba(0, 0, 0, 0)');

      ctx.fillStyle = coneGrad;
      ctx.beginPath();
      ctx.moveTo(pScreen.sx, pScreen.sy);
      ctx.arc(pScreen.sx, pScreen.sy, coneLen, this.facingAngle - spread, this.facingAngle + spread);
      ctx.lineTo(tipX, tipY);
      ctx.closePath();
      ctx.fill();
    }

    this.lightCanvasTex.refresh();
  }

  private nearBox(name: string, radius = 42): boolean {
    const b = this.boxes.get(name);
    if (!b) return false;
    return Phaser.Math.Distance.Between(this.player.x, this.player.y, b.x, b.y) <= radius;
  }

  private findNearestAction(app: GameAppContext): { promptVi: string; run: () => void } | null {
    // Hiding toggle takes top priority when currently hidden
    if (this.runtime.isHiding) {
      return {
        promptVi: '[E] Bước ra khỏi chỗ nấp',
        run: () => {
          const passed = !this.runtime.inTutorialChase || this.tutorialHideElapsedSec >= 2.6;
          const res = exitHidingSpot(this.runtime, passed);
          if (!res.allowed && res.messageVi) {
            app.ui.showToast(res.messageVi, 2400);
            return;
          }
          this.player.setVisible(true);
          app.sound.playSwitchClick(true);
          app.hasUnsavedChanges = this.runtime.hasUnsavedChanges;
          if (!this.runtime.inTutorialChase) {
            this.ghost.state = 'patrol';
            this.refreshHud(app);
          }
        },
      };
    }

    // 1. Hiding spots (all 5 from Tiled hiding_spots layer)
    const hidingKeys = [
      'hide_tutorial_locker',
      'hide_sewing_table',
      'hide_storage_cabinet',
      'hide_office_cabinet',
      'hide_restroom_stall',
    ];
    for (const hKey of hidingKeys) {
      if (this.nearBox(hKey, 36)) {
        return {
          promptVi: '[E] Nấp vào bên trong (đèn pin sẽ tự tắt)',
          run: () => {
            const ghostSaw =
              this.ghostSprite.visible &&
              !this.runtime.inTutorialChase &&
              this.hasWallLineOfSight(this.ghostSprite.x, this.ghostSprite.y, this.player.x, this.player.y) &&
              Phaser.Math.Distance.Between(this.ghostSprite.x, this.ghostSprite.y, this.player.x, this.player.y) <=
                DEFAULT_BALANCE.ghost.visionRangeLitPx;
            enterHidingSpot(this.runtime, hKey);
            notifyGhostPlayerEnteredHiding(this.ghost, hKey, ghostSaw);
            this.player.setVelocity(0, 0);
            this.player.setVisible(false);
            app.sound.playSwitchClick(true);
          },
        };
      }
    }

    // 2. Memory Fragments (can be picked up EVEN WHILE BEING CHASED!)
    const frags: readonly FragmentId[] = ['frag_1', 'frag_2', 'frag_3'];
    for (const fid of frags) {
      if (!this.runtime.save.inventory.memoryFragmentsCollected.includes(fid) && this.nearBox(`clue_${fid}`, 38)) {
        return {
          promptVi: '[E] Nhặt mẩu giấy cũ',
          run: () => {
            const res = pickupMemoryFragment(this.runtime, fid);
            if (res.ok) {
              this.fragmentSprites.get(fid)?.destroy();
              this.fragmentSprites.delete(fid);
              app.sound.playPickup();
              app.hasUnsavedChanges = true;
              if (res.toastVi) app.ui.showToast(`Đã nhặt: ${res.toastVi}`);
            }
          },
        };
      }
    }

    // 3. Destiny Notebook (fixed spot — Cô Ba cabinet, ONLY obtainable after assembling all 3 fragments!)
    if (this.nearBox('clue_destiny_notebook', 40)) {
      return {
        promptVi: '[E] Kiểm tra tủ đồ cũ của Cô Ba',
        run: () => {
          const res = pickupDestinyNotebook(this.runtime);
          if (res.ok) {
            app.sound.playPickup();
            app.hasUnsavedChanges = true;
            app.ui.showToast('Đã tìm thấy: Cuốn sổ định mệnh! (Mở Tab để đọc)');
          } else {
            app.ui.showToast(res.messageVi);
          }
        },
      };
    }

    // 4. Mandatory Clues (Power lock note & Breaker schematic)
    if (this.nearBox('clue_note_power_code', 40)) {
      return {
        promptVi: '[E] Đọc tờ hướng dẫn khóa điện ở Chốt Chú Bảy',
        run: () => {
          app.ui.startDialogue([
            {
              speaker: 'Tờ hướng dẫn vận hành điện',
              text: '«Tủ cầu dao Phòng Điện khóa bằng mã 3 số quen thuộc ngày trực khẩn cấp: 1 – 1 – 2. Khi cúp điện, chốt điện Cửa chính tự khóa cho tới khi cấp nguồn lại.»',
            },
          ]);
        },
      };
    }
    if (this.nearBox('clue_note_breaker_order', 40)) {
      return {
        promptVi: '[E] Xem biển sơ đồ cầu dao Khu Máy may',
        run: () => {
          app.ui.startDialogue([
            {
              speaker: 'Biển sơ đồ điện xưởng may',
              text: '«Thứ tự gạt cầu dao an toàn tránh chập cháy: cần III → cần V → cần VIII. Khi có điện, Phòng Chủ xưởng và các hành lang chính sẽ sáng.»',
            },
          ]);
        },
      };
    }

    // 5. Puzzles (Ghost KEEPS moving in background!)
    if (this.nearBox('puzzle_combo_lock', 36) && !this.runtime.save.puzzles.comboLockSolved) {
      return {
        promptVi: '[E] Mở Khóa số tủ điện',
        run: () => app.ui.openPuzzlePanel('puzzle_combo'),
      };
    }
    if (this.nearBox('puzzle_breaker', 40)) {
      return {
        promptVi: this.runtime.save.puzzles.comboLockSolved
          ? '[E] Thao tác Bảng Cầu dao / Công tắc điện'
          : '[E] Mở Khóa số tủ điện trước khi gạt cầu dao',
        run: () =>
          app.ui.openPuzzlePanel(
            this.runtime.save.puzzles.comboLockSolved ? 'puzzle_breaker' : 'puzzle_combo',
          ),
      };
    }
    if (this.nearBox('puzzle_safe', 42)) {
      return {
        promptVi: '[E] Kiểm tra Két điện tử Phòng Chủ xưởng',
        run: () => app.ui.openPuzzlePanel('puzzle_safe'),
      };
    }

    // 6. Mid-Night Safe Room Save Point
    if (this.nearBox('save_checklist_manager', 42)) {
      return {
        promptVi: '[E] Lưu giữa đêm qua Danh sách hàng hóa (Khu An Toàn)',
        run: () => {
          this.runtime.save.checkpointId = 'night3_safe_room';
          this.runtime.save.savePointId = 'save_checklist_manager';
          app.saveProgressWithConfirm((saved) => {
            if (saved) this.runtime.hasUnsavedChanges = false;
          });
        },
      };
    }

    // 7. Exits — unlocking does NOT auto-end; explicit «Rời xưởng» works even while chased!
    if (this.nearBox('door_main', 46)) {
      if (this.runtime.save.doors.mainDoorUnlocked) {
        return {
          promptVi: '[E] Rời xưởng (qua Cửa chính)',
          run: () => {
            const check = canLeaveThroughExit(this.runtime, 'main_door');
            if (check.ok) this.triggerEscapeEnding(app, 'main_door');
            else app.ui.showToast(check.messageVi);
          },
        };
      }
      return {
        promptVi: '[E] Thử mở Cửa chính',
        run: () =>
          app.ui.showToast(
            'Cửa chính đang bị chốt điện khóa chặt — cần kiểm tra Phòng Điện (Tây Bắc) để cấp điện lại!',
          ),
      };
    }

    if (this.nearBox('door_side_gate', 46)) {
      if (this.runtime.save.doors.sideGateUnlocked) {
        return {
          promptVi: '[E] Rời xưởng (qua Cổng phụ)',
          run: () => {
            const check = canLeaveThroughExit(this.runtime, 'side_gate');
            if (check.ok) this.triggerEscapeEnding(app, 'side_gate');
            else app.ui.showToast(check.messageVi);
          },
        };
      }
      return {
        promptVi: this.runtime.save.inventory.hasSideGateKey
          ? '[E] Mở khóa Cổng phụ bằng Chìa khóa két'
          : '[E] Kiểm tra Cổng phụ',
        run: () => {
          const res = unlockSideGate(this.runtime);
          app.ui.showToast(res.messageVi);
          if (res.ok) app.sound.playChime();
        },
      };
    }

    return null;
  }

  override update(_time: number, delta: number): void {
    const app = this.registry.get('app') as GameAppContext;
    if (this.endingTriggered) return;

    const frame = this.inputMgr.poll();
    const dt = Math.min(delta / 1000, 0.05);

    if (frame.escPressed) {
      app.ui.handleEsc();
      return;
    }

    if (frame.tabPressed) {
      if (this.runtime.isTabOpen) {
        this.runtime.isTabOpen = false;
        app.ui.toggleTabModal();
      } else {
        const res = pressTab(this.runtime);
        app.ui.toggleTabModal(res.opened ? undefined : res.noticeVi);
      }
      return;
    }

    if (app.ui.isDialogueOpen()) {
      this.player.setVelocity(0, 0);
      if (frame.interactPressed) app.ui.advanceDialogue();
      this.renderDarknessAndFlashlight();
      return;
    }

    if (app.ui.shouldPauseWorldSimulation()) {
      this.player.setVelocity(0, 0);
      this.renderDarknessAndFlashlight();
      return;
    }

    // Flashlight toggle (F)
    if (frame.flashlightPressed && !app.ui.isBlockingMovement()) {
      toggleFlashlight(this.runtime);
      app.sound.playSwitchClick(true);
    }

    // Player movement & real Night stamina
    let isSprinting = false;
    let showStamina = false;
    if (!this.runtime.isHiding && !app.ui.isBlockingMovement()) {
      const len = Math.hypot(frame.moveX, frame.moveY);
      const isMoving = len > 0;
      const moveTick = tickPlayerStamina(this.runtime, {
        isMoving,
        shiftHeld: frame.sprintHeld,
        dtSec: dt,
      });
      isSprinting = moveTick.isSprinting;
      showStamina = moveTick.showStaminaBar;

      if (isMoving) {
        this.player.setVelocity(
          (frame.moveX / len) * moveTick.effectiveSpeedPxPerSec,
          (frame.moveY / len) * moveTick.effectiveSpeedPxPerSec,
        );
        this.facingAngle = Math.atan2(frame.moveY, frame.moveX);
        this.stepTimer += dt;
        if (this.stepTimer >= (isSprinting ? 0.22 : 0.36)) {
          this.stepTimer = 0;
          app.sound.playFootstep(isSprinting);
        }
      } else {
        this.player.setVelocity(0, 0);
      }

      if (moveTick.playHeavyBreathing) {
        this.breathTimer += dt;
        if (this.breathTimer >= 1.1) {
          this.breathTimer = 0;
          app.sound.playHeavyBreath();
        }
      }
    } else {
      this.player.setVelocity(0, 0);
      const idleTick = tickPlayerStamina(this.runtime, {
        isMoving: false,
        shiftHeld: false,
        dtSec: dt,
      });
      showStamina = idleTick.showStaminaBar;
    }
    this.player.setDepth(this.player.y);

    // Room & Safe Zone tracking
    const roomId = this.detectCurrentRoomId(this.player.x, this.player.y);
    const roomNode = this.graph.rooms[roomId];
    if (roomNode?.isSafeZone && !this.runtime.inSafeZone) {
      const cut = enterSafeZone(this.runtime);
      if (cut.chaseCut) app.ui.showToast('Đã vào Phòng Quản lý (Khu An Toàn) — Ma áo đỏ đã bỏ đi.');
    } else if (!roomNode?.isSafeZone && this.runtime.inSafeZone) {
      leaveSafeZone(this.runtime, roomId);
    } else {
      this.runtime.currentRoomId = roomId;
    }

    // Directional rain volume (louder near broken window in Glass Corridor)
    const winBox = this.boxes.get('zone_tutorial_window_break');
    if (winBox) {
      const dWin = Phaser.Math.Distance.Between(this.player.x, this.player.y, winBox.x, winBox.y);
      app.sound.setRainIntensity(1 - Math.min(1, dWin / 460));
    }

    // Trigger broken-window tutorial event when reaching north Glass Corridor
    if (!this.tutorialCutscenePlayed && this.nearBox('zone_tutorial_window_break', 44)) {
      this.triggerBrokenWindowEvent(app);
      return;
    }

    // Ghost AI perception & movement (runs EVEN when puzzle panel is open!)
    let heartbeatIntensity = 0;
    let sanityDraining = false;

    if (this.ghostSprite.visible) {
      const distGhost = Phaser.Math.Distance.Between(
        this.ghostSprite.x,
        this.ghostSprite.y,
        this.player.x,
        this.player.y,
      );
      const angleToPlayer = Math.atan2(
        this.player.y - this.ghostSprite.y,
        this.player.x - this.ghostSprite.x,
      );
      const angleDiff = Math.abs(Phaser.Math.Angle.Wrap(angleToPlayer - this.ghostFacingAngle));
      const inCone = angleDiff <= Math.PI * 0.42;
      const los = this.hasWallLineOfSight(
        this.ghostSprite.x,
        this.ghostSprite.y,
        this.player.x,
        this.player.y,
      );

      const aiRes = tickGhostAI(this.ghost, this.runtime, {
        distanceToPlayerPx: distGhost,
        hasLineOfSight: los,
        playerInVisionCone: inCone,
        playerInPoweredLight: Boolean(
          this.runtime.save.puzzles.powerEnabled && roomNode?.isPoweredLightZone,
        ),
        playerIsSprinting: isSprinting,
        playerRoomId: roomId,
        dtSec: dt,
      });

      heartbeatIntensity = aiRes.heartbeatIntensity;
      this.updateGhostMovement(dt, aiRes.herdingTargetRoomId);

      // Proximity heartbeat SFX
      if (heartbeatIntensity > 0.06) {
        const beatInterval = Math.max(0.36, 1.15 - heartbeatIntensity * 0.78);
        this.heartbeatTimer += dt;
        if (this.heartbeatTimer >= beatInterval) {
          this.heartbeatTimer = 0;
          app.sound.playHeartbeat(heartbeatIntensity);
        }
      }

      // Sanity drain / recover
      const sanityRes = tickPlayerSanity(this.runtime, aiRes.state, dt);
      sanityDraining = sanityRes.highlightSanityBar;

      if (aiRes.caughtPlayer) {
        this.triggerBadEnding(app, 'caught');
        return;
      }
      if (sanityRes.sanityZeroTriggered) {
        this.triggerBadEnding(app, 'sanity_zero');
        return;
      }
    }

    // Update Night HUD meters (Sanity, Stamina, Heartbeat Red Vignette)
    app.ui.updateNightMeters({
      enabled: true,
      sanity: this.runtime.sanity,
      sanityDraining,
      stamina: this.runtime.stamina,
      showStamina,
      heartbeatIntensity,
      flashlightOn: this.runtime.flashlightOn,
    });

    // Interactions (E) — only when no puzzle panel is open
    if (!app.ui.isPuzzlePanelOpen()) {
      const action = this.findNearestAction(app);
      app.ui.setPrompt(action ? action.promptVi : '');
      if (action && frame.interactPressed) {
        action.run();
      }
    }

    this.renderDarknessAndFlashlight();
  }
}
