import { z } from 'zod';
import type {
  FactoryMapGraph,
  RequiredHidingSpotId,
  RequiredInteractableId,
  RoomNode,
} from './graph.js';

const TiledPropertySchema = z.object({
  name: z.string(),
  type: z.string().optional(),
  value: z.union([z.string(), z.boolean(), z.number()]),
});

const TiledObjectSchema = z.object({
  id: z.number(),
  name: z.string(),
  type: z.string().optional(),
  x: z.number(),
  y: z.number(),
  width: z.number().default(0),
  height: z.number().default(0),
  properties: z.array(TiledPropertySchema).optional(),
});

const TiledLayerSchema = z.object({
  name: z.string(),
  type: z.string(),
  objects: z.array(TiledObjectSchema).optional(),
});

const TiledMapJsonSchema = z.object({
  width: z.number().int().positive(),
  height: z.number().int().positive(),
  tilewidth: z.number().int().positive(),
  tileheight: z.number().int().positive(),
  layers: z.array(TiledLayerSchema),
});

function getProp(
  props: Array<{ name: string; value: string | boolean | number }> | undefined,
  key: string,
): string | boolean | number | undefined {
  return props?.find((p) => p.name === key)?.value;
}

const VALID_INTERACTABLES = new Set<string>([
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
]);

const VALID_HIDING_SPOTS = new Set<string>([
  'hide_tutorial_locker',
  'hide_sewing_table',
  'hide_storage_cabinet',
  'hide_office_cabinet',
  'hide_restroom_stall',
]);

/**
 * Builds a FactoryMapGraph directly from a real Tiled .tmj JSON object.
 * Used both at runtime and in Tier-2 automated reachability simulation so
 * user edits inside Tiled are validated directly.
 */
export function parseFactoryMapGraphFromTmj(rawTmj: unknown): FactoryMapGraph {
  const tmj = TiledMapJsonSchema.parse(rawTmj);
  const findObjects = (layerName: string) =>
    tmj.layers.find((l) => l.type === 'objectgroup' && l.name === layerName)?.objects ?? [];

  const rooms: Record<string, RoomNode> = {};
  let tutorialWindowBreakDistancePx = 192;

  for (const obj of findObjects('zones')) {
    if (obj.name === 'zone_tutorial_window_break') {
      const dist = getProp(obj.properties, 'distanceToLockerPx');
      if (typeof dist === 'number') tutorialWindowBreakDistancePx = dist;
      continue;
    }
    if (obj.type !== 'room_zone') continue;

    const neighborsRaw = String(getProp(obj.properties, 'neighbors') ?? '');
    const neighbors = neighborsRaw
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    rooms[obj.name] = {
      id: obj.name,
      labelVi: String(getProp(obj.properties, 'labelVi') ?? obj.name),
      xPx: Math.round(obj.x + obj.width / 2),
      yPx: Math.round(obj.y + obj.height / 2),
      isSafeZone: Boolean(getProp(obj.properties, 'isSafeZone') ?? false),
      isPoweredLightZone: Boolean(getProp(obj.properties, 'isPoweredLightZone') ?? false),
      neighbors,
      interactables: [],
      hidingSpots: [],
    };
  }

  for (const obj of findObjects('interactables')) {
    if (!VALID_INTERACTABLES.has(obj.name)) continue;
    const roomId = String(getProp(obj.properties, 'roomId') ?? '');
    const room = rooms[roomId];
    if (room) {
      room.interactables.push(obj.name as RequiredInteractableId);
    }
  }

  for (const obj of findObjects('hiding_spots')) {
    if (!VALID_HIDING_SPOTS.has(obj.name)) continue;
    const roomId = String(getProp(obj.properties, 'roomId') ?? '');
    const room = rooms[roomId];
    if (room) {
      room.hidingSpots.push(obj.name as RequiredHidingSpotId);
    }
  }

  const patrolRoutes: string[][] = [];
  let safeReloadGhostRoomId = 'north_corridor';

  for (const obj of findObjects('patrol_routes')) {
    if (obj.name === 'ghost_safe_reload_spawn') {
      safeReloadGhostRoomId = String(getProp(obj.properties, 'roomId') ?? safeReloadGhostRoomId);
    } else if (obj.type === 'patrol_route') {
      const routeRooms = String(getProp(obj.properties, 'rooms') ?? '')
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
      patrolRoutes.push(routeRooms);
    }
  }

  return {
    mapId: 'map3_factory',
    widthTiles: tmj.width,
    heightTiles: tmj.height,
    tileSizePx: tmj.tilewidth,
    rooms,
    patrolRoutes,
    safeReloadGhostRoomId,
    tutorialWindowBreakDistancePx,
  };
}
