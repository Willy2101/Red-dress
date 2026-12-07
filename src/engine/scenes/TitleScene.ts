import Phaser from 'phaser';
import type { GameAppContext } from '../GameAppContext.js';

export class TitleScene extends Phaser.Scene {
  constructor() {
    super('title');
  }

  create(): void {
    const app = this.registry.get('app') as GameAppContext;
    this.cameras.main.setBackgroundColor('#07090e');

    // Subtle atmospheric ghost silhouette behind Title UI
    const ghost = this.add.image(240, 155, 'red_dress').setScale(2.8).setAlpha(0.16);
    this.tweens.add({
      targets: ghost,
      alpha: 0.28,
      y: 150,
      duration: 2400,
      yoyo: true,
      repeat: -1,
      ease: 'Sine.easeInOut',
    });

    app.syncUiContext();
    app.ui.showTitleMenu();
    app.sound.startTitleBgm();
  }
}
