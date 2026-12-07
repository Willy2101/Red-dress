export type RequiredInteractableId =
  | 'save_checklist_manager'
  | 'puzzle_combo_lock'
  | 'puzzle_breaker'
  | 'puzzle_safe'
  | 'door_main'
  | 'door_side_gate'
  | 'clue_frag_1'
  | 'clue_frag_2'
  | 'clue_frag_3'
  | 'clue_destiny_notebook'
  | 'clue_note_power_code'
  | 'clue_note_breaker_order';

export type RequiredHidingSpotId =
  | 'hide_tutorial_locker'
  | 'hide_sewing_table'
  | 'hide_storage_cabinet'
  | 'hide_office_cabinet'
  | 'hide_restroom_stall';

export interface RoomNode {
  id: string;
  labelVi: string;
  xPx: number;
  yPx: number;
  isSafeZone: boolean;
  isPoweredLightZone: boolean;
  neighbors: string[];
  interactables: RequiredInteractableId[];
  hidingSpots: RequiredHidingSpotId[];
}

export interface FactoryMapGraph {
  mapId: 'map3_factory';
  widthTiles: number;
  heightTiles: number;
  tileSizePx: number;
  rooms: Record<string, RoomNode>;
  patrolRoutes: readonly (readonly string[])[];
  safeReloadGhostRoomId: string;
  tutorialWindowBreakDistancePx: number;
}

/**
 * Approved branching-corridor blueprint for Map 3 (Xưởng may Bến Lức)
 * Mirrors DESIGN.md section 4 & DATA_MODEL.md section 3.
 * In Chặng 2, loader.ts will construct this exact FactoryMapGraph directly from map3_factory.tmx.
 */
export function createApprovedBranchingMap3Graph(): FactoryMapGraph {
  const rooms: Record<string, RoomNode> = {
    lobby_guard: {
      id: 'lobby_guard',
      labelVi: 'Sảnh vào & Chốt Chú Bảy',
      xPx: 448,
      yPx: 624,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['south_west_junction', 'center_corridor', 'fabric_storage'],
      interactables: ['door_main', 'clue_note_power_code'],
      hidingSpots: [],
    },
    south_west_junction: {
      id: 'south_west_junction',
      labelVi: 'Ngã ba Tây Nam',
      xPx: 256,
      yPx: 624,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['lobby_guard', 'manager_room', 'glass_corridor'],
      interactables: [],
      hidingSpots: [],
    },
    manager_room: {
      id: 'manager_room',
      labelVi: 'Phòng Quản lý (Khu An Toàn)',
      xPx: 128,
      yPx: 640,
      isSafeZone: true,
      isPoweredLightZone: false,
      neighbors: ['south_west_junction'],
      interactables: ['save_checklist_manager'],
      hidingSpots: [],
    },
    glass_corridor: {
      id: 'glass_corridor',
      labelVi: 'Hành lang Kính (Đường rượt tập)',
      xPx: 224,
      yPx: 384,
      isSafeZone: false,
      isPoweredLightZone: false,
      neighbors: ['south_west_junction', 'sewing_hall', 'electrical_room'],
      interactables: [],
      hidingSpots: ['hide_tutorial_locker'],
    },
    electrical_room: {
      id: 'electrical_room',
      labelVi: 'Phòng Điện (Tây Bắc)',
      xPx: 192,
      yPx: 176,
      isSafeZone: false,
      isPoweredLightZone: false,
      neighbors: ['glass_corridor', 'north_aux_corridor'],
      interactables: ['puzzle_combo_lock', 'puzzle_breaker'],
      hidingSpots: [],
    },
    north_aux_corridor: {
      id: 'north_aux_corridor',
      labelVi: 'Hành lang phụ Bắc',
      xPx: 336,
      yPx: 160,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['electrical_room', 'owner_office'],
      interactables: [],
      hidingSpots: [],
    },
    owner_office: {
      id: 'owner_office',
      labelVi: 'Phòng Chủ xưởng (Bắc)',
      xPx: 480,
      yPx: 144,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['north_aux_corridor', 'north_corridor'],
      interactables: ['puzzle_safe', 'clue_frag_3'],
      hidingSpots: ['hide_office_cabinet'],
    },
    north_corridor: {
      id: 'north_corridor',
      labelVi: 'Hành lang Bắc',
      xPx: 480,
      yPx: 256,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['owner_office', 'sewing_hall'],
      interactables: [],
      hidingSpots: [],
    },
    sewing_hall: {
      id: 'sewing_hall',
      labelVi: 'Khu Máy may chính (Trung tâm)',
      xPx: 464,
      yPx: 384,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['glass_corridor', 'north_corridor', 'east_corridor', 'center_corridor'],
      interactables: ['clue_frag_1', 'clue_note_breaker_order'],
      hidingSpots: ['hide_sewing_table'],
    },
    center_corridor: {
      id: 'center_corridor',
      labelVi: 'Hành lang giữa',
      xPx: 464,
      yPx: 512,
      isSafeZone: false,
      isPoweredLightZone: true,
      neighbors: ['sewing_hall', 'lobby_guard'],
      interactables: [],
      hidingSpots: [],
    },
    east_corridor: {
      id: 'east_corridor',
      labelVi: 'Hành lang Đông',
      xPx: 656,
      yPx: 384,
      isSafeZone: false,
      isPoweredLightZone: false,
      neighbors: ['sewing_hall', 'fabric_storage', 'northeast_corridor'],
      interactables: [],
      hidingSpots: [],
    },
    fabric_storage: {
      id: 'fabric_storage',
      labelVi: 'Kho Vải & Thành phẩm (Đông Nam)',
      xPx: 720,
      yPx: 544,
      isSafeZone: false,
      isPoweredLightZone: false,
      neighbors: ['east_corridor', 'lobby_guard'],
      interactables: ['clue_frag_2'],
      hidingSpots: ['hide_storage_cabinet'],
    },
    northeast_corridor: {
      id: 'northeast_corridor',
      labelVi: 'Hành lang Đông Bắc',
      xPx: 752,
      yPx: 272,
      isSafeZone: false,
      isPoweredLightZone: false,
      neighbors: ['east_corridor', 'restroom_old_storage'],
      interactables: [],
      hidingSpots: [],
    },
    restroom_old_storage: {
      id: 'restroom_old_storage',
      labelVi: 'Khu Vệ sinh & Đồ cũ (Đông Bắc)',
      xPx: 768,
      yPx: 144,
      isSafeZone: false,
      isPoweredLightZone: false,
      neighbors: ['northeast_corridor'],
      interactables: ['clue_destiny_notebook', 'door_side_gate'],
      hidingSpots: ['hide_restroom_stall'],
    },
  };

  return {
    mapId: 'map3_factory',
    widthTiles: 60,
    heightTiles: 45,
    tileSizePx: 16,
    rooms,
    patrolRoutes: [
      ['north_corridor', 'sewing_hall', 'center_corridor', 'sewing_hall'],
      ['glass_corridor', 'electrical_room', 'north_aux_corridor', 'owner_office', 'north_corridor'],
      ['sewing_hall', 'east_corridor', 'fabric_storage', 'lobby_guard', 'center_corridor'],
    ],
    safeReloadGhostRoomId: 'north_corridor',
    tutorialWindowBreakDistancePx: 192,
  };
}

export function distanceBetweenRoomsPx(
  graph: FactoryMapGraph,
  roomAId: string,
  roomBId: string,
): number {
  const a = graph.rooms[roomAId];
  const b = graph.rooms[roomBId];
  if (!a || !b) {
    throw new Error(`Không tìm thấy phòng: ${roomAId} hoặc ${roomBId}`);
  }
  return Math.hypot(a.xPx - b.xPx, a.yPx - b.yPx);
}

export function findShortestRoomPath(
  graph: FactoryMapGraph,
  startId: string,
  goalId: string,
): string[] | null {
  if (startId === goalId) return [startId];
  if (!graph.rooms[startId] || !graph.rooms[goalId]) return null;

  const visited = new Set<string>([startId]);
  const queue: string[][] = [[startId]];

  while (queue.length > 0) {
    const path = queue.shift()!;
    const current = path[path.length - 1]!;
    const node = graph.rooms[current];
    if (!node) continue;

    for (const nextId of node.neighbors) {
      if (visited.has(nextId)) continue;
      const nextPath = [...path, nextId];
      if (nextId === goalId) return nextPath;
      visited.add(nextId);
      queue.push(nextPath);
    }
  }
  return null;
}

export function findRoomContainingInteractable(
  graph: FactoryMapGraph,
  interactableId: RequiredInteractableId,
): string | null {
  for (const room of Object.values(graph.rooms)) {
    if (room.interactables.includes(interactableId)) {
      return room.id;
    }
  }
  return null;
}
