import type { KeyValueFileStore } from './storage.js';

const KEY_PREFIX = 'red_dress_2005::';

export class BrowserFileStore implements KeyValueFileStore {
  read(filename: string): string | null {
    try {
      return window.localStorage.getItem(KEY_PREFIX + filename);
    } catch {
      return null;
    }
  }

  write(filename: string, content: string): void {
    try {
      window.localStorage.setItem(KEY_PREFIX + filename, content);
    } catch {
      // Storage unavailable
    }
  }

  delete(filename: string): void {
    try {
      window.localStorage.removeItem(KEY_PREFIX + filename);
    } catch {
      // Storage unavailable
    }
  }
}
