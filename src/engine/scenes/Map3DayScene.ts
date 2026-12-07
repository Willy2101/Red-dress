import Phaser from 'phaser';
import { DEFAULT_BALANCE } from '../../core/balance.js';
import type { GameAppContext } from '../GameAppContext.js';
import { InputManager } from '../input/InputManager.js';
import type { DialogueLine } from '../ui/UIOverlay.js';

interface NamedPoint {
  name: string;
  x: number;
  y: number;
  w: number;
  h: number;
}

export class Map3DayScene extends Phaser.Scene {
  private inputMgr!: InputManager;
  private player!: Phaser.Physics.Arcade.Sprite;
  private points = new Map<string, NamedPoint>();
  private npcSprites = new Map<string, Phaser.GameObjects.Sprite>();
  private day2Exclaimed = false;
  private day2DeliveredFood = false;
  private day3HandoverDone = false;
  private day3OutageTriggered = false;
  private stepTimer = 0;

  constructor() {
    super('map3_day');
  }

  init(): void {
    this.points.clear();
    this.npcSprites.clear();
    this.day2Exclaimed = false;
    this.day2DeliveredFood = false;
    this.day3HandoverDone = false;
    this.day3OutageTriggered = false;
    this.stepTimer = 0;
  }

  create(): void {
    const app = this.registry.get('app') as GameAppContext;
    if (
      app.activeSave.chapter !== 'map3_day1' &&
      app.activeSave.chapter !== 'map3_day2' &&
      app.activeSave.chapter !== 'map3_day3_afternoon'
    ) {
      app.activeSave.chapter = 'map3_day1';
    }

    const map = this.make.tilemap({ key: 'map3_factory' });
    const tileset = map.addTilesetImage('red_dress_tileset', 'red_dress_tileset');
    let wallsLayer: Phaser.Tilemaps.TilemapLayer | null = null;
    let propsLowLayer: Phaser.Tilemaps.TilemapLayer | null = null;
    if (tileset) {
      map.createLayer('floor', tileset, 0, 0);
      wallsLayer = map.createLayer('walls', tileset, 0, 0);
      propsLowLayer = map.createLayer('props_low', tileset, 0, 0);
      const propsHigh = map.createLayer('props_high', tileset, 0, 0);
      wallsLayer?.setCollisionByProperty({ collides: true });
      propsLowLayer?.setCollisionByProperty({ collides: true });
      propsHigh?.setDepth(900);
    }

    // Read ALL locations dynamically from Tiled object layers (Golden Rule #4: ZERO hardcoded coords!)
    const indexLayer = (layerName: string) => {
      const layer = map.getObjectLayer(layerName);
      if (!layer) return;
      for (const obj of layer.objects) {
        if (!obj.name) continue;
        this.points.set(obj.name, {
          name: obj.name,
          x: (obj.x ?? 0) + (obj.width ?? 16) / 2,
          y: (obj.y ?? 0) + (obj.height ?? 16) / 2,
          w: obj.width ?? 16,
          h: obj.height ?? 16,
        });
      }
    };
    indexLayer('zones');
    indexLayer('interactables');
    indexLayer('hiding_spots');
    indexLayer('npcs');

    // Render room sign labels read directly from Tiled room_zone properties (no minimap needed!)
    const zoneLayer = map.getObjectLayer('zones');
    if (zoneLayer) {
      for (const obj of zoneLayer.objects) {
        if (obj.type !== 'room_zone') continue;
        const props = obj.properties as Array<{ name: string; value: string }> | undefined;
        const label = props?.find((p) => p.name === 'labelVi')?.value;
        if (!label) continue;
        this.add
          .text((obj.x ?? 0) + (obj.width ?? 0) / 2, (obj.y ?? 0) + 12, label, {
            fontFamily: 'JetBrains Mono, monospace',
            fontSize: '8px',
            color: '#f3efe6',
            backgroundColor: '#111520cc',
            padding: { x: 4, y: 2 },
          })
          .setOrigin(0.5, 0)
          .setDepth(950);
      }
    }

    // Spawn Sang at Manager Room (Day 2/3) or Lobby (Day 1)
    const spawnKey = app.activeSave.chapter === 'map3_day1' ? 'spawn_sang_day1' : 'spawn_sang_manager';
    const spawn = this.points.get(spawnKey) ?? { x: 496, y: 624 };
    this.player = this.physics.add.sprite(spawn.x, spawn.y, 'sang_factory').setOrigin(0.5, 0.85);
    this.player.body?.setSize(12, 10);
    this.player.body?.setOffset(6, 34);
    this.player.setCollideWorldBounds(true);

    if (wallsLayer) this.physics.add.collider(this.player, wallsLayer);
    if (propsLowLayer) this.physics.add.collider(this.player, propsLowLayer);

    // Spawn NPCs from Tiled layer
    const spawnNpc = (key: string, texture: string) => {
      const pt = this.points.get(key);
      if (!pt) return;
      const sp = this.add.sprite(pt.x, pt.y, texture).setOrigin(0.5, 0.85);
      sp.setDepth(sp.y);
      this.npcSprites.set(key, sp);
    };
    spawnNpc('npc_chu_bay', app.activeSave.chapter === 'map3_day1' ? 'chu_bay_d1' : 'chu_bay_d2');
    spawnNpc('npc_chi_tu', 'chi_tu');
    spawnNpc('npc_co_ba', 'co_ba');
    spawnNpc('npc_sen_lei', 'sen_lei');
    spawnNpc('npc_su_an', 'su_an');
    spawnNpc('npc_worker_group', 'worker_group');

    this.physics.world.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setBounds(0, 0, map.widthInPixels, map.heightInPixels);
    this.cameras.main.setZoom(1.38);
    this.cameras.main.startFollow(this.player, true, 0.14, 0.14);

    this.inputMgr = new InputManager(this);
    this.setupDayOpening(app);
  }

  private setupDayOpening(app: GameAppContext): void {
    const ch = app.activeSave.chapter;
    if (ch === 'map3_day1') {
      app.sound.playSceneSting('day');
      this.refreshHud(app);
      app.ui.startDialogue([
        {
          speaker: 'Chú Bảy (Bảo vệ — Ngày 1 khỏe mạnh)',
          text: 'Chào cháu Sang mới vô làm! Cháu cầm cuốn Danh sách hàng hóa này (bấm Tab xem bất cứ lúc nào). Hôm nay cháu tự đi kiểm kê đủ Khu Máy may với Kho Vải rồi ra cổng chào chú tan ca nghe!',
        },
      ]);
    } else if (ch === 'map3_day2') {
      this.npcSprites.get('npc_chu_bay')?.setTexture('chu_bay_d2');
      app.ui.showCutscene({
        titleVi: 'NGÀY 2 · PHÒNG QUẢN LÝ',
        bodyVi: 'Sáng Ngày 2, Sang ký sổ đầu ca tại bàn Phòng Quản lý rồi chuẩn bị ra Sảnh vào chào Chú Bảy.',
        buttonLabelVi: 'Bắt đầu ca làm Ngày 2',
        onDone: () => {
          app.sound.playSceneSting('dusk');
          this.refreshHud(app);
        },
      });
    } else if (ch === 'map3_day3_afternoon') {
      this.npcSprites.get('npc_chu_bay')?.setTexture('chu_bay_d2');
      app.sound.playSceneSting('dusk');
      this.refreshHud(app);
      if (!this.day3HandoverDone) {
        this.day3HandoverDone = true;
        app.activeSave.notebookEntries = [
          'Phòng Điện nằm ở cuối Hành lang Kính (góc Tây Bắc), có khóa số & cầu dao.',
          'Tờ hướng dẫn mở khóa điện để ở Chốt Chú Bảy; sơ đồ thứ tự cầu dao treo ở Khu Máy may.',
          'Chú Bảy dặn: ánh đèn mạnh dễ làm lộ vị trí người trong đêm — nhớ đề phòng.',
        ];
        app.hasUnsavedChanges = true;
        app.ui.startDialogue([
          {
            speaker: 'Chú Bảy (Xin nghỉ ổn định tinh thần)',
            text: 'Sang ơi, chú còn run tay quá chắc xin phép nghỉ một bữa... Cháu chịu khó trực giùm chú ca đêm nay nghe. Xưởng này hồi xưa từng có «tai nạn», chú cũng không rành đầu đuôi, chỉ nhớ cúp điện thì ra Phòng Điện góc Tây Bắc kiểm tra.',
          },
          {
            speaker: 'Chú Bảy',
            text: 'Hướng dẫn khóa điện chú để ở bàn chốt, còn sơ đồ cầu dao treo bên Khu Máy may. Nhớ kỹ nha cháu: ban đêm đừng đứng lộ dưới ánh đèn quá lâu... Chú ghi hết vô Sổ tay cho cháu xem lại bằng Tab rồi đó.',
          },
        ]);
      }
    }
  }

  private refreshHud(app: GameAppContext): void {
    const ch = app.activeSave.chapter;
    const p = app.activeSave.dayProgress;

    if (ch === 'map3_day1') {
      const lines = [
        `${p.day1CheckedSewing ? '✓' : '○'} Kiểm kê Khu Máy may chính`,
        `${p.day1CheckedStorage ? '✓' : '○'} Kiểm kê Kho Vải & Thành phẩm`,
      ];
      if (p.day1CheckedSewing && p.day1CheckedStorage) {
        lines.push('• Lưu Danh sách (Phòng Quản lý) rồi ra cổng gặp Chú Bảy «Tan ca»');
      }
      app.syncUiContext(
        p.day1CheckedSewing && p.day1CheckedStorage
          ? 'Bạn đã kiểm kê đủ 2 khu! Hãy ghé Phòng Quản lý lưu Danh sách rồi ra Chốt Chú Bảy bấm Tan ca.'
          : 'Đi theo biển tên phòng tới Khu Máy may (giữa xưởng) và Kho Vải (Đông Nam) bấm E để kiểm kê.',
      );
      app.ui.showGameplayHud('MAP 3 · NGÀY 1 (XƯỞNG MAY BẾN LỨC)', lines);
    } else if (ch === 'map3_day2') {
      const lines: string[] = [];
      if (!p.day2MetChuBay) {
        lines.push('• Ra Sảnh vào gặp Chú Bảy');
      } else if (!p.day2Eavesdropped) {
        lines.push('• Về lại chỗ làm (đi ngang lối Kho Vải phía Đông Nam)');
      } else {
        lines.push('✓ Đã xong Ngày 2 — chọn Lưu game hoặc Sang Ngày 3');
      }
      app.syncUiContext('Đi ra Sảnh vào gặp Chú Bảy, sau đó đi ngang hành lang gần Kho Vải về khu làm việc.');
      app.ui.showGameplayHud('MAP 3 · NGÀY 2 (ĐIỀM BÁO)', lines);
    } else {
      const lines = !p.day3PreOutageChecked
        ? ['• Kiểm một điểm hàng chiều tại Kho Vải (Đông Nam)']
        : ['• Bắt buộc lưu Danh sách hàng hóa tại Phòng Quản lý trước khi trời tối'];
      app.syncUiContext(
        !p.day3PreOutageChecked
          ? 'Đi sang Kho Vải (Đông Nam) kiểm điểm hàng buổi chiều.'
          : 'Về Phòng Quản lý (góc Tây Nam) bấm E vào bàn lưu Danh sách hàng hóa trước khi cúp điện.',
      );
      app.ui.showGameplayHud('MAP 3 · CHIỀU NGÀY 3 (TRƯỚC KHI CÚP ĐIỆN)', lines);
    }
  }

  private nearPoint(key: string, radius = 44): boolean {
    const pt = this.points.get(key);
    if (!pt) return false;
    return Phaser.Math.Distance.Between(this.player.x, this.player.y, pt.x, pt.y) <= radius;
  }

  private triggerDay2Eavesdrop(app: GameAppContext): void {
    app.activeSave.dayProgress.day2Eavesdropped = true;
    app.hasUnsavedChanges = true;
    this.player.setVelocity(0, 0);
    app.ui.setPrompt('');
    app.ui.startDialogue(
      [
        {
          speaker: 'Công nhân mới 1 (Nói khẽ)',
          text: 'Ê mấy bà nghe chưa? Hồi tối thằng Hùng về trễ ngoài hẻm thấy một bà mặc áo đỏ ngồi cúi gầm như đang ăn thứ gì đó, mặt dính thứ giống máu đỏ lòm...',
        },
        {
          speaker: 'Công nhân mới 2',
          text: 'Trời đất ơi nghe nổi da gà! Nó nói bên cạnh còn thấy nguyên cái bóng có dáng người nằm dưới đất trong ánh đèn mờ nữa đó!',
        },
        {
          speaker: 'Sang (Tự nhủ trong lòng)',
          text: 'Chắc trời tối tụi họ nhìn nhầm thôi... Mà sao trùng hợp với chuyện Chú Bảy kể vậy trời...',
        },
      ],
      () => {
        this.refreshHud(app);
        app.ui.showChoiceModal({
          titleVi: 'DANH SÁCH BÁO XONG NGÀY 2',
          bodyVi: 'Bạn đã hoàn tất diễn biến Ngày 2. Hãy chọn lưu tiến độ hoặc chuyển thẳng sang Ngày 3:',
          choices: [
            {
              labelVi: 'Lưu game',
              onPick: () => {
                app.activeSave.checkpointId = 'day2_complete';
                app.activeSave.savePointId = 'save_checklist_manager';
                app.saveProgressWithConfirm(() => this.askAdvanceToDay3(app));
              },
            },
            {
              labelVi: 'Sang Ngày 3',
              primary: true,
              onPick: () => this.advanceToDay3(app),
            },
          ],
        });
      },
    );
  }

  private askAdvanceToDay3(app: GameAppContext): void {
    app.ui.showChoiceModal({
      titleVi: 'ĐÃ LƯU NGÀY 2',
      bodyVi: 'Tiến độ đã ghi vào Danh sách hàng hóa. Bạn sẵn sàng sang Ngày 3 chưa?',
      choices: [
        { labelVi: 'Sang Ngày 3', primary: true, onPick: () => this.advanceToDay3(app) },
      ],
    });
  }

  private advanceToDay3(app: GameAppContext): void {
    app.activeSave.chapter = 'map3_day3_afternoon';
    app.hasUnsavedChanges = true;
    this.scene.restart();
  }

  override update(_time: number, delta: number): void {
    const app = this.registry.get('app') as GameAppContext;
    const frame = this.inputMgr.poll();
    const dt = delta / 1000;

    if (frame.escPressed) {
      app.ui.handleEsc();
      return;
    }
    if (frame.tabPressed) {
      app.ui.toggleTabModal();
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

    // 4-direction movement + Y-sorting
    const speed = frame.sprintHeld
      ? DEFAULT_BALANCE.player.sprintSpeedPxPerSec
      : DEFAULT_BALANCE.player.walkSpeedPxPerSec;
    const len = Math.hypot(frame.moveX, frame.moveY);
    if (len > 0) {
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

    const ch = app.activeSave.chapter;
    const prog = app.activeSave.dayProgress;

    // Day 2 iconic overhead exclamation bubble when exploring corridor
    if (ch === 'map3_day2' && !this.day2Exclaimed && this.nearPoint('south_west_junction', 48)) {
      this.day2Exclaimed = true;
      app.ui.showOverheadBubble('«XƯỞNG GÌ MÀ RỘNG DỮ THẰNNN!!??»', 3600);
    }

    // Day 2 automatic eavesdrop trigger when passing worker group near Fabric Storage
    if (
      ch === 'map3_day2' &&
      this.day2DeliveredFood &&
      !prog.day2Eavesdropped &&
      this.nearPoint('zone_eavesdrop_day2', 46)
    ) {
      this.triggerDay2Eavesdrop(app);
      return;
    }

    // Context-sensitive interactions (E)
    const promptAction = this.findNearestAction(app);
    app.ui.setPrompt(promptAction ? promptAction.promptVi : '');
    if (promptAction && frame.interactPressed) {
      promptAction.run();
    }
  }

  private findNearestAction(app: GameAppContext): { promptVi: string; run: () => void } | null {
    const ch = app.activeSave.chapter;
    const p = app.activeSave.dayProgress;

    // 1. Day 1 Mandatory Audits (free order!)
    if (ch === 'map3_day1' && !p.day1CheckedSewing && this.nearPoint('audit_sewing_hall', 46)) {
      return {
        promptVi: '[E] Kiểm kê Khu Máy may chính',
        run: () => {
          p.day1CheckedSewing = true;
          app.hasUnsavedChanges = true;
          app.sound.playChime();
          this.refreshHud(app);
          const doneBoth = p.day1CheckedSewing && p.day1CheckedStorage;
          app.ui.startDialogue([
            {
              speaker: 'Sang',
              text: doneBoth
                ? 'Xong hết Khu Máy may lẫn Kho Vải rồi! Giờ mình ghé Phòng Quản lý thử ghi lưu Danh sách hàng hóa rồi ra cổng chào Chú Bảy tan ca thôi.'
                : 'Đã kiểm kê xong 2 dãy máy may! Giờ sang Kho Vải phía Đông Nam kiểm nốt hạng mục còn lại.',
            },
          ]);
        },
      };
    }
    if (ch === 'map3_day1' && !p.day1CheckedStorage && this.nearPoint('audit_fabric_storage', 46)) {
      return {
        promptVi: '[E] Kiểm kê Kho Vải & Thành phẩm',
        run: () => {
          p.day1CheckedStorage = true;
          app.hasUnsavedChanges = true;
          app.sound.playChime();
          this.refreshHud(app);
          const doneBoth = p.day1CheckedSewing && p.day1CheckedStorage;
          app.ui.startDialogue([
            {
              speaker: 'Sang',
              text: doneBoth
                ? 'Đủ cả hai khu kho với máy may rồi! Giờ ghé bàn Phòng Quản lý lưu Danh sách hàng hóa rồi ra cổng gặp Chú Bảy tan ca.'
                : 'Kho vải kiểm kê xong xuôi! Còn Khu Máy may ở giữa xưởng nữa thôi.',
            },
          ]);
        },
      };
    }

    // 2. Day 3 Afternoon Audit in Fabric Storage
    if (ch === 'map3_day3_afternoon' && !p.day3PreOutageChecked && this.nearPoint('audit_fabric_storage', 48)) {
      return {
        promptVi: '[E] Kiểm điểm hàng chiều Ngày 3',
        run: () => {
          p.day3PreOutageChecked = true;
          app.hasUnsavedChanges = true;
          app.sound.playChime();
          this.refreshHud(app);
          app.ui.startDialogue([
            {
              speaker: 'Sang',
              text: 'Trời bắt đầu tối sầm với nổi gió rồi... Về Phòng Quản lý lưu Danh sách hàng hóa lại cái đã trước khi trực ca đêm.',
            },
          ]);
        },
      };
    }

    // 3. Manager Desk — Danh sách hàng hóa Save Point
    if (this.nearPoint('save_checklist_manager', 44)) {
      if (ch === 'map3_day3_afternoon' && p.day3PreOutageChecked && !this.day3OutageTriggered) {
        return {
          promptVi: '[E] Lưu bắt buộc Danh sách hàng hóa (Trước khi cúp điện)',
          run: () => {
            app.activeSave.checkpointId = 'day3_pre_outage_saved';
            app.activeSave.savePointId = 'save_checklist_manager';
            app.saveProgressWithConfirm((saved) => {
              if (!saved) return;
              this.day3OutageTriggered = true;
              app.activeSave.chapter = 'map3_night3';
              app.sound.playSceneSting('horror');
              app.ui.showCutscene({
                titleVi: 'CÚP ĐIỆN — ĐÊM NGÀY 3 BẮT ĐẦU',
                bodyVi:
                  'BỤP! Toàn bộ đèn xưởng chợt tắt ngấm giữa cơn mưa gió. Sang bật đèn pin hướng về Hành lang Kính kiểm tra Phòng Điện...',
                buttonLabelVi: 'Bật đèn pin bước ra hành lang',
                onDone: () => this.scene.start('map3_night'),
              });
            });
          },
        };
      }
      return {
        promptVi: '[E] Lưu tiến độ qua Danh sách hàng hóa',
        run: () => {
          app.activeSave.savePointId = 'save_checklist_manager';
          app.saveProgressWithConfirm();
        },
      };
    }

    // 4. Chú Bảy interactions (Day 1 Tan ca, Day 2 Story + Flashback Jumpscare + Food Cutscene)
    if (this.nearPoint('npc_chu_bay', 44)) {
      if (ch === 'map3_day1' && p.day1CheckedSewing && p.day1CheckedStorage) {
        return {
          promptVi: '[E] Chào Chú Bảy — Tan ca Ngày 1',
          run: () => {
            app.ui.startDialogue(
              [
                { speaker: 'Sang', text: 'Chú Bảy ơi con kiểm kê đủ hai khu rồi, con xin phép tan ca về nha chú!' },
                { speaker: 'Chú Bảy', text: 'Ừa giỏi quá! Về nghỉ sớm mai vô xưởng tiếp nghe cháu!' },
              ],
              () => {
                app.activeSave.chapter = 'map3_day2';
                app.hasUnsavedChanges = true;
                this.scene.restart();
              },
            );
          },
        };
      }
      if (ch === 'map3_day2' && !p.day2MetChuBay) {
        return {
          promptVi: '[E] Hỏi thăm Chú Bảy',
          run: () => {
            p.day2MetChuBay = true;
            app.hasUnsavedChanges = true;
            app.ui.startDialogue(
              [
                { speaker: 'Sang', text: 'Trời ơi Chú Bảy! Sao hôm nay mặt chú tái nhợt, mắt thâm quầng hết vậy chú?!' },
                {
                  speaker: 'Chú Bảy (Giọng run run)',
                  text: 'Chiều qua cháu vừa tan ca thì có một bà mặc bộ đồ đỏ tới xin việc... Chú thấy ớn lạnh sao đó nên nói xưởng tuyển đủ rồi. Ai dè bả ngẩng lên để lộ cái mặt...',
                },
              ],
              () => {
                app.sound.playJumpscareSting();
                app.ui.showCutscene({
                  titleVi: 'HỒI TƯỞNG CỦA CHÚ BẢY',
                  bodyVi: 'Dưới bóng đèn cổng lập lòe, gương mặt khó nhận nét người sau làn tóc đen dài áp sát lại...',
                  isJumpscare: true,
                  spriteUrl: '/assets/sprites/red_dress.png',
                  autoAdvanceMs: 2200,
                  onDone: () => {
                    app.ui.showCutscene({
                      titleVi: 'SANG MUA ĐỒ ĂN CHO CHÚ BẢY',
                      bodyVi:
                        'Thấy chú Bảy vẫn còn hoàn hồn sau cú ngất tối qua, Sang chạy ra mua phần đồ ăn nóng mang về cho chú rồi để chú ngồi nghỉ tại chốt.',
                      buttonLabelVi: 'Quay lại chỗ làm',
                      onDone: () => {
                        this.day2DeliveredFood = true;
                        this.refreshHud(app);
                      },
                    });
                  },
                });
              },
            );
          },
        };
      }
      return {
        promptVi: '[E] Nói chuyện với Chú Bảy',
        run: () => {
          app.ui.startDialogue([
            {
              speaker: 'Chú Bảy',
              text:
                ch === 'map3_day1'
                  ? 'Cháu nhớ kiểm đủ cả Khu Máy may lẫn Kho Vải rồi hẵng ra đây tan ca nghe!'
                  : 'Cháu cứ vô trong làm việc đi, chú ngồi đây thở chút là đỡ liền...',
            },
          ]);
        },
      };
    }

    // 5. Optional Daytime NPCs (Repeatable E; NEVER auto-logged as mandatory notebook clues!)
    const optionalNpc = (key: string, label: string, lines: DialogueLine[]) => {
      if (!this.nearPoint(key, 42)) return null;
      return {
        promptVi: `[E] Trò chuyện với ${label}`,
        run: () => app.ui.startDialogue(lines),
      };
    };

    return (
      optionalNpc('npc_chi_tu', 'Chị Tư (Tổ trưởng)', [
        {
          speaker: 'Chị Tư (Áo xanh ngọc, tóc búi)',
          text: 'Chào quản lý mới nha! Tụi chị bên tổ may làm quen tay hết rồi, có điều xưởng cũ hay cúp điện ngang hông lắm, cháu nhớ ngó bảng sơ đồ điện treo trên tường sẵn đi.',
        },
      ]) ??
      optionalNpc('npc_co_ba', 'Cô Ba (Vệ sinh)', [
        {
          speaker: 'Cô Ba (Áo bà ba màu mận)',
          text: 'Cháu Sang nè, mấy bữa nay cô quét dọc góc tủ cũ cứ thấy vương mấy sợi chỉ đỏ sẫm lạ lắm... Mà tổ may tuần này đâu có cắt vải màu đỏ đó đâu ta?',
        },
      ]) ??
      optionalNpc('npc_sen_lei', 'Anh Sen Lei', [
        {
          speaker: 'Anh Sen Lei',
          text: 'Chào cậu quản lý! Vợ chồng tui làm may lâu năm rồi, xưởng này hồi đổi chủ mới thấy yên ổn làm ăn được lắm.',
        },
      ]) ??
      optionalNpc('npc_su_an', 'Chị Su Ân', [
        {
          speaker: 'Chị Su Ân (Cài trâm)',
          text: 'Trời Bến Lức mùa này chiều hay mưa lớn lắm cậu Sang, nhớ giữ sức khỏe nghe.',
        },
      ])
    );
  }
}
