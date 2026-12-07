import { DEFAULT_BALANCE } from '../core/balance.js';
import type { BalanceConfig } from '../core/types.js';
import {
  distanceBetweenRoomsPx,
  findShortestRoomPath,
  type FactoryMapGraph,
  type RequiredHidingSpotId,
  type RequiredInteractableId,
} from './graph.js';

export interface MapValidationResult {
  valid: boolean;
  errors: string[];
  warnings: string[];
}

const REQUIRED_INTERACTABLES: readonly RequiredInteractableId[] = [
  'save_checklist_manager',
  'puzzle_combo_lock',
  'puzzle_breaker',
  'puzzle_safe',
  'door_main',
  'door_side_gate',
  'clue_frag_1',
  'clue_frag_2',
  'clue_frag_3',
  'clue_destiny_notebook',
  'clue_note_power_code',
  'clue_note_breaker_order',
];

const REQUIRED_HIDING_SPOTS: readonly RequiredHidingSpotId[] = [
  'hide_tutorial_locker',
  'hide_sewing_table',
  'hide_storage_cabinet',
  'hide_office_cabinet',
  'hide_restroom_stall',
];

export function validateFactoryMapGraph(
  graph: FactoryMapGraph,
  balance: BalanceConfig = DEFAULT_BALANCE,
): MapValidationResult {
  const errors: string[] = [];
  const warnings: string[] = [];

  const roomIds = Object.keys(graph.rooms);
  if (roomIds.length === 0) {
    return { valid: false, errors: ['Bản đồ rỗng — không có phòng nào.'], warnings };
  }

  // 1. Check symmetry of corridor edges and existence of neighbor rooms
  for (const room of Object.values(graph.rooms)) {
    for (const neighborId of room.neighbors) {
      const neighbor = graph.rooms[neighborId];
      if (!neighbor) {
        errors.push(`Phòng "${room.id}" nối tới phòng không tồn tại "${neighborId}".`);
      } else if (!neighbor.neighbors.includes(room.id)) {
        errors.push(`Hành lang nối "${room.id}" ↔ "${neighborId}" bị một chiều.`);
      }
    }
  }

  // 2. Check safe zone exists and has exactly 1 entrance
  const safeZones = Object.values(graph.rooms).filter((r) => r.isSafeZone);
  if (safeZones.length !== 1) {
    errors.push(`Cần đúng 1 Khu An Toàn (Phòng Quản lý), hiện có ${safeZones.length}.`);
  } else if (safeZones[0]!.neighbors.length !== 1) {
    warnings.push(`Khu An Toàn "${safeZones[0]!.id}" đang có ${safeZones[0]!.neighbors.length} cửa (khuyến nghị 1 cửa chốt trong).`);
  }

  // 3. Check all required interactables exist exactly once
  const interactableCounts = new Map<string, number>();
  for (const room of Object.values(graph.rooms)) {
    for (const id of room.interactables) {
      interactableCounts.set(id, (interactableCounts.get(id) ?? 0) + 1);
    }
  }
  for (const req of REQUIRED_INTERACTABLES) {
    const count = interactableCounts.get(req) ?? 0;
    if (count === 0) {
      errors.push(`Thiếu đối tượng bắt buộc trên bản đồ Tiled: "${req}".`);
    } else if (count > 1) {
      errors.push(`Đối tượng "${req}" bị trùng lặp (${count} lần) trên bản đồ.`);
    }
  }

  // 4. Check all required hiding spots exist
  const hidingSpotSet = new Set<string>();
  for (const room of Object.values(graph.rooms)) {
    for (const spot of room.hidingSpots) hidingSpotSet.add(spot);
  }
  for (const reqSpot of REQUIRED_HIDING_SPOTS) {
    if (!hidingSpotSet.has(reqSpot)) {
      errors.push(`Thiếu điểm nấp bắt buộc trên bản đồ Tiled: "${reqSpot}".`);
    }
  }

  // 5. Check full graph connectivity from lobby_guard (no unreachable wing)
  const anchorRoomId = graph.rooms.lobby_guard ? 'lobby_guard' : roomIds[0]!;
  for (const targetId of roomIds) {
    const path = findShortestRoomPath(graph, anchorRoomId, targetId);
    if (path === null) {
      errors.push(`Phòng/khu "${targetId}" bị cô lập — không thể đi tới từ "${anchorRoomId}".`);
    }
  }

  // 6. Check patrol routes validity & safe reload spawn distance from safe room
  if (graph.patrolRoutes.length < 2) {
    errors.push('Cần tối thiểu 2 tuyến đi tuần luân phiên cho Ma áo đỏ.');
  }
  for (let i = 0; i < graph.patrolRoutes.length; i++) {
    const route = graph.patrolRoutes[i]!;
    if (route.length < 2) {
      errors.push(`Tuyến tuần #${i + 1} quá ngắn (< 2 điểm).`);
    }
    for (const waypoint of route) {
      const node = graph.rooms[waypoint];
      if (!node) {
        errors.push(`Tuyến tuần #${i + 1} chứa phòng không tồn tại "${waypoint}".`);
      } else if (node.isSafeZone) {
        errors.push(`Tuyến tuần #${i + 1} đi xuyên vào Khu An Toàn "${waypoint}".`);
      }
    }
  }

  const reloadGhostNode = graph.rooms[graph.safeReloadGhostRoomId];
  if (!reloadGhostNode) {
    errors.push(`Điểm sinh ma khi tải lưu "${graph.safeReloadGhostRoomId}" không tồn tại.`);
  } else if (reloadGhostNode.isSafeZone) {
    errors.push('Điểm sinh ma khi tải lưu không được nằm trong Khu An Toàn.');
  } else if (safeZones[0]) {
    const dist = distanceBetweenRoomsPx(graph, safeZones[0].id, reloadGhostNode.id);
    if (dist < balance.ghost.safeReloadMinDistancePx) {
      errors.push(
        `Điểm sinh ma khi tải lưu quá sát cửa Khu An Toàn (${Math.round(dist)}px < ${balance.ghost.safeReloadMinDistancePx}px).`,
      );
    }
  }

  // 7. Check tutorial chase distance fits comfortably within full stamina sprint range
  const maxSprintDurationSec = balance.player.maxStamina / balance.player.staminaDrainPerSec;
  const maxSprintDistancePx = maxSprintDurationSec * balance.player.sprintSpeedPxPerSec;
  if (graph.tutorialWindowBreakDistancePx >= maxSprintDistancePx * 0.85) {
    errors.push(
      `Hành lang rượt tập quá dài (${graph.tutorialWindowBreakDistancePx}px) so với tầm chạy tối đa (${Math.round(maxSprintDistancePx)}px).`,
    );
  }

  return {
    valid: errors.length === 0,
    errors,
    warnings,
  };
}
