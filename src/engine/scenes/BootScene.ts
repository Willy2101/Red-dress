import Phaser from 'phaser';

export class BootScene extends Phaser.Scene {
  constructor() {
    super('boot');
  }

  preload(): void {
    // Tileset & 3 real Tiled JSON maps
    this.load.image('red_dress_tileset', '/assets/maps/red_dress_tileset.png');
    this.load.tilemapTiledJSON('map1_ptit', '/assets/maps/map1_ptit.tmj');
    this.load.tilemapTiledJSON('map2_gate', '/assets/maps/map2_gate.tmj');
    this.load.tilemapTiledJSON('map3_factory', '/assets/maps/map3_factory.tmj');

    // Existing PTIT background asset
    this.load.image('ptit_bg', '/assets/maps/map1_ptit_bg_layer1.png');

    // All 12 crisp 24x48 character sprites (matching Figma Model Kit)
    const sprites = [
      'sang_ptit',
      'sang_factory',
      'tien',
      'owner',
      'chu_bay_d1',
      'chu_bay_d2',
      'chi_tu',
      'co_ba',
      'sen_lei',
      'su_an',
      'worker_group',
      'red_dress',
    ];
    for (const key of sprites) {
      this.load.image(key, `/assets/sprites/${key}.png`);
    }
  }

  create(): void {
    this.scene.start('title');
  }
}
