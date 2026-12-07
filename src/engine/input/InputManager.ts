import Phaser from 'phaser';

export interface VirtualPadAdapter {
  getAxis(): { x: number; y: number };
  isSprintHeld(): boolean;
}

export interface InputFrame {
  moveX: number;
  moveY: number;
  sprintHeld: boolean;
  interactPressed: boolean;
  flashlightPressed: boolean;
  tabPressed: boolean;
  escPressed: boolean;
}

/**
 * PC-first InputManager (Windows 11 v1: 100% keyboard, ZERO on-screen touch buttons).
 * Exposes a clean VirtualPadAdapter seam so mobile touch controls can be attached
 * in a future mobile build without changing gameplay scenes (ADR-006).
 */
export class InputManager {
  private readonly keys: {
    w: Phaser.Input.Keyboard.Key;
    a: Phaser.Input.Keyboard.Key;
    s: Phaser.Input.Keyboard.Key;
    d: Phaser.Input.Keyboard.Key;
    up: Phaser.Input.Keyboard.Key;
    down: Phaser.Input.Keyboard.Key;
    left: Phaser.Input.Keyboard.Key;
    right: Phaser.Input.Keyboard.Key;
    shift: Phaser.Input.Keyboard.Key;
    e: Phaser.Input.Keyboard.Key;
    f: Phaser.Input.Keyboard.Key;
    tab: Phaser.Input.Keyboard.Key;
    esc: Phaser.Input.Keyboard.Key;
  };
  private virtualAdapter: VirtualPadAdapter | null = null;

  constructor(scene: Phaser.Scene) {
    const kb = scene.input.keyboard;
    if (!kb) {
      throw new Error('Phaser keyboard plugin không sẵn sàng.');
    }
    this.keys = {
      w: kb.addKey(Phaser.Input.Keyboard.KeyCodes.W, false),
      a: kb.addKey(Phaser.Input.Keyboard.KeyCodes.A, false),
      s: kb.addKey(Phaser.Input.Keyboard.KeyCodes.S, false),
      d: kb.addKey(Phaser.Input.Keyboard.KeyCodes.D, false),
      up: kb.addKey(Phaser.Input.Keyboard.KeyCodes.UP, false),
      down: kb.addKey(Phaser.Input.Keyboard.KeyCodes.DOWN, false),
      left: kb.addKey(Phaser.Input.Keyboard.KeyCodes.LEFT, false),
      right: kb.addKey(Phaser.Input.Keyboard.KeyCodes.RIGHT, false),
      shift: kb.addKey(Phaser.Input.Keyboard.KeyCodes.SHIFT, false),
      e: kb.addKey(Phaser.Input.Keyboard.KeyCodes.E, false),
      f: kb.addKey(Phaser.Input.Keyboard.KeyCodes.F, false),
      tab: kb.addKey(Phaser.Input.Keyboard.KeyCodes.TAB, true),
      esc: kb.addKey(Phaser.Input.Keyboard.KeyCodes.ESC, false),
    };
  }

  attachMobileAdapter(adapter: VirtualPadAdapter | null): void {
    this.virtualAdapter = adapter;
  }

  poll(): InputFrame {
    let moveX = (this.keys.d.isDown || this.keys.right.isDown ? 1 : 0) -
      (this.keys.a.isDown || this.keys.left.isDown ? 1 : 0);
    let moveY = (this.keys.s.isDown || this.keys.down.isDown ? 1 : 0) -
      (this.keys.w.isDown || this.keys.up.isDown ? 1 : 0);

    if (moveX === 0 && moveY === 0 && this.virtualAdapter) {
      const axis = this.virtualAdapter.getAxis();
      moveX = axis.x;
      moveY = axis.y;
    }

    return {
      moveX,
      moveY,
      sprintHeld: this.keys.shift.isDown || (this.virtualAdapter?.isSprintHeld() ?? false),
      interactPressed: Phaser.Input.Keyboard.JustDown(this.keys.e),
      flashlightPressed: Phaser.Input.Keyboard.JustDown(this.keys.f),
      tabPressed: Phaser.Input.Keyboard.JustDown(this.keys.tab),
      escPressed: Phaser.Input.Keyboard.JustDown(this.keys.esc),
    };
  }
}
