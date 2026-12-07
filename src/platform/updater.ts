import {
  ReleaseManifestSchema,
  type ReleaseManifest,
  type UpdaterState,
} from '../core/types.js';
import type { LocalStorageService } from './storage.js';

export type StartupUpdateDecision =
  | {
      status: 'allow_enter_game';
      buttonsVi: readonly [];
      messageVi: string;
    }
  | {
      status: 'blocked_offline';
      buttonsVi: readonly ['Kiểm tra lại', 'Thoát game'];
      messageVi: string;
    }
  | {
      status: 'manifest_error_allow_current';
      buttonsVi: readonly ['Chơi bản hiện tại', 'Thử kiểm tra lại'];
      messageVi: string;
    }
  | {
      status: 'update_required';
      targetVersion: string;
      downloadUrl: string;
      sha256: string;
      buttonsVi: readonly ['Cập nhật ngay', 'Thoát game'];
      messageVi: string;
    }
  | {
      status: 'blocked_update_retry';
      targetVersion: string;
      buttonsVi: readonly ['Thử cập nhật lại', 'Thoát game'];
      messageVi: string;
    };

export interface StartupCheckInput {
  isOnline: boolean;
  manifestResult: { ok: true; rawManifest: unknown } | { ok: false; errorMessage: string };
  nowIso?: string;
}

export function compareSemver(a: string, b: string): number {
  const pa = a.split('.').map((n) => Number.parseInt(n, 10) || 0);
  const pb = b.split('.').map((n) => Number.parseInt(n, 10) || 0);
  const len = Math.max(pa.length, pb.length);
  for (let i = 0; i < len; i++) {
    const diff = (pa[i] ?? 0) - (pb[i] ?? 0);
    if (diff !== 0) return diff > 0 ? 1 : -1;
  }
  return 0;
}

export function evaluateStartupUpdate(
  storage: LocalStorageService,
  installedVersion: string,
  input: StartupCheckInput,
): StartupUpdateDecision {
  const state: UpdaterState = storage.loadUpdaterState(installedVersion);
  state.installedVersion = installedVersion;

  // Case 1: Machine is offline on startup
  if (!input.isOnline) {
    if (state.stickyRequiredVersion !== null) {
      return {
        status: 'blocked_update_retry',
        targetVersion: state.stickyRequiredVersion,
        buttonsVi: ['Thử cập nhật lại', 'Thoát game'],
        messageVi:
          'Game cần hoàn tất bản cập nhật bắt buộc đã phát hiện trước đó. Hãy kết nối mạng và thử cập nhật lại.',
      };
    }
    return {
      status: 'blocked_offline',
      buttonsVi: ['Kiểm tra lại', 'Thoát game'],
      messageVi: 'Cần kết nối Internet lúc mở game để kiểm tra phiên bản mới.',
    };
  }

  // Case 2 & 5: Online, but manifest endpoint failed
  if (!input.manifestResult.ok) {
    if (state.stickyRequiredVersion !== null) {
      // Sticky block stays locked until a successful manifest check confirms recall/allowed
      return {
        status: 'blocked_update_retry',
        targetVersion: state.stickyRequiredVersion,
        buttonsVi: ['Thử cập nhật lại', 'Thoát game'],
        messageVi:
          'Chưa thể kết nối lại nơi kiểm tra cập nhật trong khi đã có bản cập nhật bắt buộc.',
      };
    }
    return {
      status: 'manifest_error_allow_current',
      buttonsVi: ['Chơi bản hiện tại', 'Thử kiểm tra lại'],
      messageVi:
        'Không thể kiểm tra bản cập nhật lúc này. Bạn có thể thử lại hoặc tiếp tục chơi bản hiện tại.',
    };
  }

  let manifest: ReleaseManifest;
  try {
    manifest = ReleaseManifestSchema.parse(input.manifestResult.rawManifest);
  } catch {
    if (state.stickyRequiredVersion !== null) {
      return {
        status: 'blocked_update_retry',
        targetVersion: state.stickyRequiredVersion,
        buttonsVi: ['Thử cập nhật lại', 'Thoát game'],
        messageVi: 'Dữ liệu phiên bản không hợp lệ trong khi đang chờ bản cập nhật bắt buộc.',
      };
    }
    return {
      status: 'manifest_error_allow_current',
      buttonsVi: ['Chơi bản hiện tại', 'Thử kiểm tra lại'],
      messageVi: 'Dữ liệu kiểm tra cập nhật tạm thời lỗi. Bạn có thể chơi bản hiện tại hoặc thử lại.',
    };
  }

  state.lastSuccessfulManifestAt = input.nowIso ?? new Date().toISOString();

  const installedIsAllowed =
    manifest.allowedVersions.includes(installedVersion) &&
    !manifest.recalledVersions.includes(installedVersion);
  const hasNewerVersion = compareSemver(manifest.latestVersion, installedVersion) > 0;

  // Case 6: Recall rollback confirmed — installed version is allowed and no newer version required
  if (installedIsAllowed && !hasNewerVersion) {
    state.stickyRequiredVersion = null;
    storage.saveUpdaterState(state);
    return {
      status: 'allow_enter_game',
      buttonsVi: [],
      messageVi: 'Phiên bản hiện tại đã hợp lệ — sẵn sàng vào RED-DRESS.',
    };
  }

  // Case 3: Mandatory 1-click update required (newer version or current recalled)
  state.stickyRequiredVersion = manifest.latestVersion;
  storage.saveUpdaterState(state);
  return {
    status: 'update_required',
    targetVersion: manifest.latestVersion,
    downloadUrl: manifest.downloadUrl,
    sha256: manifest.sha256,
    buttonsVi: ['Cập nhật ngay', 'Thoát game'],
    messageVi: `Đã có phiên bản ${manifest.latestVersion}. Bấm cập nhật 1 lần để tiếp tục (file lưu của bạn được giữ nguyên).`,
  };
}

export function applyUpdateOutcome(
  storage: LocalStorageService,
  installedVersion: string,
  targetVersion: string,
  succeeded: boolean,
): StartupUpdateDecision {
  const state = storage.loadUpdaterState(installedVersion);
  if (succeeded) {
    state.installedVersion = targetVersion;
    state.stickyRequiredVersion = null;
    storage.saveUpdaterState(state);
    return {
      status: 'allow_enter_game',
      buttonsVi: [],
      messageVi: `Đã cập nhật thành công lên phiên bản ${targetVersion}.`,
    };
  }

  // Case 4: Failed update preserves installed version & save files, keeps sticky block
  state.installedVersion = installedVersion;
  state.stickyRequiredVersion = targetVersion;
  storage.saveUpdaterState(state);
  return {
    status: 'blocked_update_retry',
    targetVersion,
    buttonsVi: ['Thử cập nhật lại', 'Thoát game'],
    messageVi:
      'Cập nhật thất bại. Phiên bản đang cài và dữ liệu lưu của bạn vẫn nguyên vẹn — hãy thử cập nhật lại.',
  };
}
