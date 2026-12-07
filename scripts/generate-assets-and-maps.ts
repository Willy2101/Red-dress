import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';

// ---------- Minimal pure-Node PNG encoder (RGBA, crisp pixel art) ----------
function crc32(buf: Buffer): number {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    c ^= buf[i]!;
    for (let k = 0; k < 8; k++) {
      c = (c >>> 1) ^ (c & 1 ? 0xedb88320 : 0);
    }
  }
  return (c ^ 0xffffffff) >>> 0;
}

function pngChunk(type: string, data: Buffer): Buffer {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length, 0);
  const typeBuf = Buffer.from(type, 'ascii');
  const crcBuf = Buffer.alloc(4);
  crcBuf.writeUInt32BE(crc32(Buffer.concat([typeBuf, data])), 0);
  return Buffer.concat([len, typeBuf, data, crcBuf]);
}

class PixelCanvas {
  readonly data: Uint8Array;
  constructor(
    readonly width: number,
    readonly height: number,
  ) {
    this.data = new Uint8Array(width * height * 4);
  }

  private parseHex(hex: string, alpha = 255): [number, number, number, number] {
    const clean = hex.replace('#', '');
    const n = Number.parseInt(clean, 16);
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255, alpha];
  }

  fillRect(x: number, y: number, w: number, h: number, hex: string, alpha = 255): void {
    const [r, g, b, a] = this.parseHex(hex, alpha);
    for (let py = y; py < y + h; py++) {
      if (py < 0 || py >= this.height) continue;
      for (let px = x; px < x + w; px++) {
        if (px < 0 || px >= this.width) continue;
        const idx = (py * this.width + px) * 4;
        this.data[idx] = r;
        this.data[idx + 1] = g;
        this.data[idx + 2] = b;
        this.data[idx + 3] = a;
      }
    }
  }

  toPngBuffer(): Buffer {
    const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
    const ihdr = Buffer.alloc(13);
    ihdr.writeUInt32BE(this.width, 0);
    ihdr.writeUInt32BE(this.height, 4);
    ihdr[8] = 8; // bit depth
    ihdr[9] = 6; // RGBA
    ihdr[10] = 0;
    ihdr[11] = 0;
    ihdr[12] = 0;

    const stride = this.width * 4;
    const raw = Buffer.alloc((stride + 1) * this.height);
    for (let y = 0; y < this.height; y++) {
      raw[y * (stride + 1)] = 0; // filter None
      Buffer.from(this.data.buffer, y * stride, stride).copy(raw, y * (stride + 1) + 1);
    }
    const idat = zlib.deflateSync(raw, { level: 9 });
    return Buffer.concat([sig, pngChunk('IHDR', ihdr), pngChunk('IDAT', idat), pngChunk('IEND', Buffer.alloc(0))]);
  }
}

// ---------- 1. Generate 16x16 Tileset PNG + TSX ----------
const TILE_SIZE = 16;
const TILESET_COLS = 16;
const TILESET_ROWS = 4;
const SOLID_TILE_IDS = new Set([8, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19, 20, 21, 25, 30]);

function generateTileset(outDir: string): void {
  const cv = new PixelCanvas(TILESET_COLS * TILE_SIZE, TILESET_ROWS * TILE_SIZE);
  const tileOrigin = (gid: number): [number, number] => {
    const idx = gid - 1;
    return [(idx % TILESET_COLS) * TILE_SIZE, Math.floor(idx / TILESET_COLS) * TILE_SIZE];
  };
  const rect = (gid: number, x: number, y: number, w: number, h: number, hex: string, a = 255) => {
    const [ox, oy] = tileOrigin(gid);
    cv.fillRect(ox + x, oy + y, w, h, hex, a);
  };

  // 1: Dark courtyard night/outdoor soil
  rect(1, 0, 0, 16, 16, '#141923');
  rect(1, 3, 4, 2, 1, '#1D2432');
  rect(1, 11, 12, 2, 1, '#1D2432');

  // 2: Outdoor concrete pavement
  rect(2, 0, 0, 16, 16, '#4B5260');
  rect(2, 0, 15, 16, 1, '#3D434F');
  rect(2, 15, 0, 1, 16, '#3D434F');

  // 3: VN 2005 Gạch bông (checkered vintage floor)
  rect(3, 0, 0, 16, 16, '#C8B99E');
  rect(3, 0, 0, 8, 8, '#B6A589');
  rect(3, 8, 8, 8, 8, '#B6A589');
  rect(3, 3, 3, 2, 2, '#9C8A6E');
  rect(3, 11, 11, 2, 2, '#9C8A6E');

  // 4: Corridor cement floor
  rect(4, 0, 0, 16, 16, '#8F8B82');
  rect(4, 0, 0, 16, 1, '#7D7970');
  rect(4, 4, 9, 3, 1, '#9E9A90');

  // 5: Manager room warm wood tile
  rect(5, 0, 0, 16, 16, '#9B7B56');
  rect(5, 0, 4, 16, 1, '#826543');
  rect(5, 0, 10, 16, 1, '#826543');
  rect(5, 8, 0, 1, 16, '#826543');

  // 6: Electrical / storage dark cement
  rect(6, 0, 0, 16, 16, '#626873');
  rect(6, 2, 2, 12, 12, '#6A707C');
  rect(6, 0, 15, 16, 1, '#525761');

  // 7: Restroom pale green-grey tile
  rect(7, 0, 0, 16, 16, '#9DB2AE');
  rect(7, 0, 7, 16, 1, '#849B97');
  rect(7, 7, 0, 1, 16, '#849B97');

  // 8: Wall top cap (solid)
  rect(8, 0, 0, 16, 16, '#232833');
  rect(8, 1, 1, 14, 14, '#2F3645');
  rect(8, 0, 14, 16, 2, '#1A1E27');

  // 9: Wall front face 2005 lime plaster (solid)
  rect(9, 0, 0, 16, 10, '#A6ACA5');
  rect(9, 0, 10, 16, 6, '#6B746D');
  rect(9, 0, 9, 16, 1, '#535B55');
  rect(9, 0, 15, 16, 1, '#363C38');

  // 10: Glass window wall (Hành lang Kính, solid)
  rect(10, 0, 0, 16, 16, '#3B4252');
  rect(10, 2, 2, 5, 10, '#5E8AB4');
  rect(10, 9, 2, 5, 10, '#5E8AB4');
  rect(10, 3, 3, 1, 4, '#93C5FD');
  rect(10, 10, 3, 1, 4, '#93C5FD');
  rect(10, 0, 14, 16, 2, '#232833');

  // 11: Closed iron gate / exit door (solid)
  rect(11, 0, 0, 16, 16, '#334155');
  rect(11, 2, 1, 2, 14, '#64748B');
  rect(11, 7, 1, 2, 14, '#64748B');
  rect(11, 12, 1, 2, 14, '#64748B');
  rect(11, 6, 7, 4, 3, '#B91C1C');

  // 12: Doorway threshold mat
  rect(12, 0, 0, 16, 16, '#7C7263');
  rect(12, 2, 3, 12, 10, '#6B6153');

  // 13: Industrial sewing machine table (solid)
  rect(13, 1, 6, 14, 8, '#A16207');
  rect(13, 2, 14, 2, 2, '#374151');
  rect(13, 12, 14, 2, 2, '#374151');
  rect(13, 4, 2, 8, 3, '#E2E8F0');
  rect(13, 9, 5, 3, 2, '#CBD5E1');
  rect(13, 4, 5, 1, 2, '#94A3B8');

  // 14: Fabric cutting table (solid)
  rect(14, 1, 3, 14, 10, '#854D0E');
  rect(14, 2, 4, 12, 8, '#A16207');
  rect(14, 3, 5, 7, 5, '#E5E7EB');
  rect(14, 11, 5, 2, 5, '#DC2626');

  // 15: Fabric storage shelf (solid)
  rect(15, 1, 1, 14, 14, '#5C4033');
  rect(15, 2, 2, 12, 3, '#3B82F6');
  rect(15, 2, 6, 12, 3, '#EAB308');
  rect(15, 2, 10, 12, 3, '#991B1B');

  // 16: Iron hiding locker (solid)
  rect(16, 2, 1, 12, 14, '#475569');
  rect(16, 3, 2, 10, 12, '#64748B');
  rect(16, 5, 4, 6, 1, '#1E293B');
  rect(16, 5, 6, 6, 1, '#1E293B');
  rect(16, 11, 8, 1, 3, '#E2E8F0');

  // 17: Electrical breaker + combo lock (solid)
  rect(17, 2, 1, 12, 14, '#334155');
  rect(17, 3, 2, 10, 12, '#1E293B');
  rect(17, 4, 4, 2, 4, '#DC2626');
  rect(17, 7, 4, 2, 4, '#F59E0B');
  rect(17, 10, 4, 2, 4, '#10B981');
  rect(17, 5, 10, 6, 3, '#D9B382');

  // 18: Electronic safe (solid)
  rect(18, 2, 2, 12, 12, '#1F2937');
  rect(18, 3, 3, 10, 10, '#374151');
  rect(18, 4, 4, 4, 3, '#10B981');
  rect(18, 9, 6, 3, 3, '#9CA3AF');

  // 19: Manager desk + Danh sách hàng hóa (solid)
  rect(19, 1, 3, 14, 11, '#78350F');
  rect(19, 2, 4, 12, 8, '#92400E');
  rect(19, 4, 5, 6, 6, '#FEF3C7');
  rect(19, 5, 7, 4, 1, '#B91C1C');

  // 20: Guard desk Chú Bảy (solid)
  rect(20, 1, 3, 14, 11, '#7C5A3B');
  rect(20, 2, 4, 12, 8, '#9A7452');
  rect(20, 10, 5, 3, 4, '#DC2626'); // phích nước đỏ 2005
  rect(20, 3, 6, 5, 4, '#E2E8F0');

  // 21: Old cabinet Cô Ba — Destiny Notebook spot (solid)
  rect(21, 2, 1, 12, 14, '#573B26');
  rect(21, 3, 2, 10, 11, '#6E4B32');
  rect(21, 7, 6, 2, 2, '#D9B382');

  // 22: Grass courtyard edge
  rect(22, 0, 0, 16, 16, '#2D4F38');
  rect(22, 3, 5, 2, 2, '#3C6A4A');
  rect(22, 10, 11, 2, 2, '#3C6A4A');

  // 23: Road asphalt (Map 2)
  rect(23, 0, 0, 16, 16, '#2D323B');
  rect(23, 6, 7, 4, 2, '#EAB308');

  // 24: PTIT red ceremony carpet
  rect(24, 0, 0, 16, 16, '#7F1D1D');
  rect(24, 0, 0, 16, 2, '#FBBF24');
  rect(24, 0, 14, 16, 2, '#FBBF24');

  // 25: PTIT ceremony chair (solid)
  rect(25, 3, 2, 10, 12, '#1E3A8A');
  rect(25, 4, 3, 8, 5, '#3B82F6');

  // 26: Room sign plaque
  rect(26, 2, 4, 12, 8, '#1E293B');
  rect(26, 3, 5, 10, 6, '#F8FAFC');
  rect(26, 4, 7, 8, 2, '#B91C1C');

  // 27: Wall calendar 2005 bloc
  rect(27, 4, 1, 8, 14, '#B91C1C');
  rect(27, 5, 7, 6, 7, '#FEF3C7');
  rect(27, 6, 3, 4, 2, '#FBBF24');

  // 28: Broken glass floor shards
  rect(28, 3, 5, 3, 2, '#93C5FD');
  rect(28, 9, 10, 4, 2, '#BFDBFE');
  rect(28, 6, 12, 2, 2, '#DBEAFE');

  // 29: Paper fragment pickup visual
  rect(29, 4, 4, 8, 8, '#FEF9C3');
  rect(29, 5, 6, 6, 1, '#991B1B');
  rect(29, 5, 8, 5, 1, '#475569');

  // 30: Restroom stall partition (solid)
  rect(30, 1, 1, 14, 14, '#64748B');
  rect(30, 2, 2, 12, 12, '#94A3B8');
  rect(30, 11, 7, 2, 3, '#1E293B');

  fs.writeFileSync(path.join(outDir, 'red_dress_tileset.png'), cv.toPngBuffer());

  // External TSX for desktop Tiled
  const tileXml = [...SOLID_TILE_IDS]
    .sort((a, b) => a - b)
    .map(
      (gid) =>
        ` <tile id="${gid - 1}">\n  <properties>\n   <property name="collides" type="bool" value="true"/>\n  </properties>\n </tile>`,
    )
    .join('\n');

  const tsx = `<?xml version="1.0" encoding="UTF-8"?>
<tileset version="1.10" tiledversion="1.12.2" name="red_dress_tileset" tilewidth="16" tileheight="16" tilecount="${TILESET_COLS * TILESET_ROWS}" columns="${TILESET_COLS}">
 <image source="red_dress_tileset.png" width="${TILESET_COLS * TILE_SIZE}" height="${TILESET_ROWS * TILE_SIZE}"/>
${tileXml}
</tileset>
`;
  fs.writeFileSync(path.join(outDir, 'red_dress_tileset.tsx'), tsx, 'utf8');
}

// ---------- 2. Generate 24x48 Character Sprites PNG (1-to-1 with Figma Model Kit) ----------
interface CharSpec {
  file: string;
  hair: string;
  skin: string;
  shirt: string;
  trim: string;
  pants: string;
  extra: string;
}

const CHAR_SPECS: CharSpec[] = [
  { file: 'sang_ptit.png', hair: '#1A1A24', skin: '#F2C6A0', shirt: '#1E3A8A', trim: '#D97706', pants: '#111827', extra: 'grad_cap' },
  { file: 'sang_factory.png', hair: '#1A1A24', skin: '#F2C6A0', shirt: '#F8FAFC', trim: '#DC2626', pants: '#1F2937', extra: 'badge' },
  { file: 'tien.png', hair: '#27201C', skin: '#ECC099', shirt: '#2563EB', trim: '#93C5FD', pants: '#1E293B', extra: 'none' },
  { file: 'owner.png', hair: '#9CA3AF', skin: '#E6B892', shirt: '#D6D3D1', trim: '#78716C', pants: '#292524', extra: 'glasses' },
  { file: 'chu_bay_d1.png', hair: '#3F3F46', skin: '#D9A679', shirt: '#C2B280', trim: '#57534E', pants: '#44403C', extra: 'cap' },
  { file: 'chu_bay_d2.png', hair: '#3F3F46', skin: '#B8B8AA', shirt: '#A89F79', trim: '#4B5563', pants: '#374151', extra: 'tired' },
  { file: 'chi_tu.png', hair: '#1C1917', skin: '#F0C49D', shirt: '#14B8A6', trim: '#0F766E', pants: '#1E293B', extra: 'bun' },
  { file: 'co_ba.png', hair: '#292524', skin: '#DFB089', shirt: '#701A75', trim: '#A21CAF', pants: '#18181B', extra: 'red_thread' },
  { file: 'sen_lei.png', hair: '#18181B', skin: '#EBC09A', shirt: '#475569', trim: '#94A3B8', pants: '#1E293B', extra: 'none' },
  { file: 'su_an.png', hair: '#171717', skin: '#F4CEAE', shirt: '#E11D48', trim: '#FBBF24', pants: '#1F2937', extra: 'hairpin' },
  { file: 'worker_group.png', hair: '#292524', skin: '#E5B994', shirt: '#0D9488', trim: '#5EEAD4', pants: '#334155', extra: 'none' },
  { file: 'red_dress.png', hair: '#09090B', skin: '#3F3F46', shirt: '#991B1B', trim: '#DC2626', pants: '#7F1D1D', extra: 'ghost' },
];

function generateSprites(spriteDir: string): void {
  fs.mkdirSync(spriteDir, { recursive: true });
  for (const ch of CHAR_SPECS) {
    // 24x48 sprite drawn on 12x24 macro grid (each macro cell = 2x2 px)
    const cv = new PixelCanvas(24, 48);
    const px = (gx: number, gy: number, gw: number, gh: number, hex: string, a = 255) =>
      cv.fillRect(gx * 2, gy * 2, gw * 2, gh * 2, hex, a);

    // Shadow
    px(2, 22, 8, 2, '#05070B', 140);
    if (ch.extra === 'ghost') {
      px(2, 2, 8, 12, ch.hair);
      px(4, 4, 4, 4, ch.skin);
      px(4, 5, 1, 1, '#09090B');
      px(7, 5, 1, 1, '#09090B');
    } else {
      px(3, 2, 6, 3, ch.hair);
      px(3, 4, 6, 4, ch.skin);
      px(4, 5, 1, 1, '#111827');
      px(7, 5, 1, 1, '#111827');
    }
    if (ch.extra === 'grad_cap') px(2, 1, 8, 1, '#111827');
    if (ch.extra === 'bun') px(5, 1, 2, 1, ch.hair);
    if (ch.extra === 'hairpin') px(8, 2, 2, 1, '#FBBF24');
    if (ch.extra === 'glasses') {
      px(3, 5, 3, 1, '#94A3B8');
      px(6, 5, 3, 1, '#94A3B8');
    }
    if (ch.extra === 'cap') px(3, 1, 7, 2, '#57534E');
    if (ch.extra === 'tired') {
      px(4, 6, 1, 1, '#4B5563');
      px(7, 6, 1, 1, '#4B5563');
    }

    px(3, 8, 6, 7, ch.shirt);
    px(2, 9, 1, 5, ch.shirt);
    px(9, 9, 1, 5, ch.shirt);
    px(2, 14, 1, 1, ch.skin);
    px(9, 14, 1, 1, ch.skin);
    if (ch.extra === 'badge') px(7, 10, 1, 2, ch.trim);
    if (ch.extra === 'grad_cap') px(5, 8, 2, 6, ch.trim);
    if (ch.extra === 'red_thread') px(9, 14, 2, 1, '#DC2626');
    if (ch.extra === 'ghost') {
      px(2, 12, 8, 10, ch.shirt);
      px(4, 10, 4, 4, ch.trim);
    } else {
      px(3, 15, 2, 6, ch.pants);
      px(7, 15, 2, 6, ch.pants);
      px(3, 21, 2, 1, '#0F172A');
      px(7, 21, 2, 1, '#0F172A');
    }

    fs.writeFileSync(path.join(spriteDir, ch.file), cv.toPngBuffer());
  }
}

// ---------- 3. Tiled Map Builder (outputs BOTH .tmj JSON and .tmx XML) ----------
interface TiledProp {
  name: string;
  type: 'string' | 'bool' | 'int' | 'float';
  value: string | boolean | number;
}

interface TiledObj {
  id: number;
  name: string;
  type: string;
  x: number;
  y: number;
  width: number;
  height: number;
  properties?: TiledProp[];
}

class MapBuilder {
  readonly floor: number[];
  readonly walls: number[];
  readonly propsLow: number[];
  readonly propsHigh: number[];
  readonly objectLayers: Record<string, TiledObj[]> = {
    zones: [],
    interactables: [],
    hiding_spots: [],
    patrol_routes: [],
    npcs: [],
  };
  private nextObjId = 1;

  constructor(
    readonly width: number,
    readonly height: number,
    defaultFloor = 1,
  ) {
    this.floor = new Array(width * height).fill(defaultFloor);
    this.walls = new Array(width * height).fill(0);
    this.propsLow = new Array(width * height).fill(0);
    this.propsHigh = new Array(width * height).fill(0);
  }

  private setCell(arr: number[], x: number, y: number, gid: number): void {
    if (x < 0 || y < 0 || x >= this.width || y >= this.height) return;
    arr[y * this.width + x] = gid;
  }

  fill(layer: 'floor' | 'walls' | 'propsLow' | 'propsHigh', x: number, y: number, w: number, h: number, gid: number): void {
    const arr = this[layer];
    for (let cy = y; cy < y + h; cy++) {
      for (let cx = x; cx < x + w; cx++) {
        this.setCell(arr, cx, cy, gid);
      }
    }
  }

  /** Carve an enclosed room with floor & surrounding solid walls */
  buildRoom(x: number, y: number, w: number, h: number, floorGid: number, wallGid = 9, topWallGid = 8): void {
    // Walls perimeter
    this.fill('walls', x, y, w, 1, topWallGid);
    this.fill('walls', x, y + 1, w, 1, wallGid);
    this.fill('walls', x, y + h - 1, w, 1, topWallGid);
    this.fill('walls', x, y, 1, h, topWallGid);
    this.fill('walls', x + w - 1, y, 1, h, topWallGid);
    // Interior floor
    this.fill('floor', x + 1, y + 2, w - 2, h - 3, floorGid);
    this.fill('walls', x + 1, y + 2, w - 2, h - 3, 0);
  }

  /** Carve a walkable corridor (clears walls inside & pads walls along outer edges if empty) */
  carveCorridor(x: number, y: number, w: number, h: number, floorGid: number, glassWest = false): void {
    // Border walls around corridor where there is outdoor tile (floor === 1)
    for (let cy = y - 1; cy <= y + h; cy++) {
      for (let cx = x - 1; cx <= x + w; cx++) {
        const inside = cx >= x && cx < x + w && cy >= y && cy < y + h;
        if (inside) {
          this.setCell(this.floor, cx, cy, floorGid);
          this.setCell(this.walls, cx, cy, 0);
        } else if (cx >= 0 && cy >= 0 && cx < this.width && cy < this.height) {
          const curFloor = this.floor[cy * this.width + cx];
          if (curFloor === 1) {
            const isGlassEdge = glassWest && cx === x - 1 && cy % 2 === 0;
            this.setCell(this.walls, cx, cy, isGlassEdge ? 10 : 8);
          }
        }
      }
    }
  }

  openDoorway(x: number, y: number, w: number, h: number, floorGid = 12): void {
    this.fill('walls', x, y, w, h, 0);
    this.fill('floor', x, y, w, h, floorGid);
  }

  addObject(
    layerName: keyof MapBuilder['objectLayers'],
    name: string,
    type: string,
    tileX: number,
    tileY: number,
    tileW = 1,
    tileH = 1,
    properties?: TiledProp[],
  ): void {
    this.objectLayers[layerName]!.push({
      id: this.nextObjId++,
      name,
      type,
      x: tileX * TILE_SIZE,
      y: tileY * TILE_SIZE,
      width: tileW * TILE_SIZE,
      height: tileH * TILE_SIZE,
      ...(properties ? { properties } : {}),
    });
  }

  writeFiles(outDir: string, baseName: string): void {
    // Embedded tileset JSON for Phaser 3 .tmj
    const embeddedTileset = {
      columns: TILESET_COLS,
      firstgid: 1,
      image: 'red_dress_tileset.png',
      imageheight: TILESET_ROWS * TILE_SIZE,
      imagewidth: TILESET_COLS * TILE_SIZE,
      margin: 0,
      name: 'red_dress_tileset',
      spacing: 0,
      tilecount: TILESET_COLS * TILESET_ROWS,
      tileheight: TILE_SIZE,
      tilewidth: TILE_SIZE,
      tiles: [...SOLID_TILE_IDS]
        .sort((a, b) => a - b)
        .map((gid) => ({
          id: gid - 1,
          properties: [{ name: 'collides', type: 'bool', value: true }],
        })),
    };

    const tmj = {
      compressionlevel: -1,
      height: this.height,
      infinite: false,
      layers: [
        { id: 1, name: 'floor', type: 'tilelayer', visible: true, opacity: 1, x: 0, y: 0, width: this.width, height: this.height, data: this.floor },
        { id: 2, name: 'walls', type: 'tilelayer', visible: true, opacity: 1, x: 0, y: 0, width: this.width, height: this.height, data: this.walls },
        { id: 3, name: 'props_low', type: 'tilelayer', visible: true, opacity: 1, x: 0, y: 0, width: this.width, height: this.height, data: this.propsLow },
        { id: 4, name: 'props_high', type: 'tilelayer', visible: true, opacity: 1, x: 0, y: 0, width: this.width, height: this.height, data: this.propsHigh },
        ...Object.entries(this.objectLayers).map(([name, objects], idx) => ({
          id: 5 + idx,
          name,
          type: 'objectgroup',
          draworder: 'topdown',
          visible: true,
          opacity: 1,
          x: 0,
          y: 0,
          objects,
        })),
      ],
      nextlayerid: 10,
      nextobjectid: this.nextObjId,
      orientation: 'orthogonal',
      renderorder: 'right-down',
      tiledversion: '1.12.2',
      tileheight: TILE_SIZE,
      tilesets: [embeddedTileset],
      tilewidth: TILE_SIZE,
      type: 'map',
      version: '1.10',
      width: this.width,
    };
    fs.writeFileSync(path.join(outDir, `${baseName}.tmj`), JSON.stringify(tmj, null, 2), 'utf8');

    // Desktop Tiled .tmx XML referencing red_dress_tileset.tsx
    const formatCsv = (arr: number[]): string => {
      const rows: string[] = [];
      for (let y = 0; y < this.height; y++) {
        rows.push(arr.slice(y * this.width, (y + 1) * this.width).join(','));
      }
      return rows.join(',\n');
    };

    const escapeXml = (s: string): string =>
      s.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

    const objGroupsXml = Object.entries(this.objectLayers)
      .map(([name, objects], idx) => {
        const objsXml = objects
          .map((o) => {
            const propsXml =
              o.properties && o.properties.length > 0
                ? `\n   <properties>\n${o.properties
                    .map(
                      (p) =>
                        `    <property name="${escapeXml(p.name)}" type="${p.type}" value="${escapeXml(String(p.value))}"/>`,
                    )
                    .join('\n')}\n   </properties>\n  `
                : '';
            return propsXml
              ? `  <object id="${o.id}" name="${escapeXml(o.name)}" type="${escapeXml(o.type)}" x="${o.x}" y="${o.y}" width="${o.width}" height="${o.height}">${propsXml}</object>`
              : `  <object id="${o.id}" name="${escapeXml(o.name)}" type="${escapeXml(o.type)}" x="${o.x}" y="${o.y}" width="${o.width}" height="${o.height}"/>`;
          })
          .join('\n');
        return ` <objectgroup id="${5 + idx}" name="${name}">\n${objsXml}\n </objectgroup>`;
      })
      .join('\n');

    const tmx = `<?xml version="1.0" encoding="UTF-8"?>
<map version="1.10" tiledversion="1.12.2" orientation="orthogonal" renderorder="right-down" width="${this.width}" height="${this.height}" tilewidth="${TILE_SIZE}" tileheight="${TILE_SIZE}" infinite="0" nextlayerid="10" nextobjectid="${this.nextObjId}">
 <tileset firstgid="1" source="red_dress_tileset.tsx"/>
 <layer id="1" name="floor" width="${this.width}" height="${this.height}">
  <data encoding="csv">
${formatCsv(this.floor)}
</data>
 </layer>
 <layer id="2" name="walls" width="${this.width}" height="${this.height}">
  <data encoding="csv">
${formatCsv(this.walls)}
</data>
 </layer>
 <layer id="3" name="props_low" width="${this.width}" height="${this.height}">
  <data encoding="csv">
${formatCsv(this.propsLow)}
</data>
 </layer>
 <layer id="4" name="props_high" width="${this.width}" height="${this.height}">
  <data encoding="csv">
${formatCsv(this.propsHigh)}
</data>
 </layer>
${objGroupsXml}
</map>
`;
    fs.writeFileSync(path.join(outDir, `${baseName}.tmx`), tmx, 'utf8');
  }
}

// ---------- Build Map 1: PTIT Graduation Ceremony (40x30) ----------
function generateMap1(outDir: string): void {
  const m = new MapBuilder(40, 30, 2);
  m.fill('floor', 0, 0, 40, 4, 22);
  m.fill('walls', 0, 0, 40, 1, 8);
  m.fill('walls', 0, 29, 40, 1, 8);
  m.fill('walls', 0, 0, 1, 30, 8);
  m.fill('walls', 39, 0, 1, 30, 8);
  // Stage & red carpet
  m.fill('floor', 10, 5, 20, 6, 24);
  m.fill('walls', 10, 4, 20, 1, 9);
  // Ceremony chairs
  for (let x = 7; x <= 14; x += 2) {
    m.fill('propsLow', x, 19, 1, 1, 25);
    m.fill('propsLow', x, 22, 1, 1, 25);
  }
  for (let x = 25; x <= 32; x += 2) {
    m.fill('propsLow', x, 19, 1, 1, 25);
    m.fill('propsLow', x, 22, 1, 1, 25);
  }
  m.addObject('npcs', 'spawn_sang', 'spawn', 20, 16);
  m.addObject('interactables', 'phone_tien_call', 'interactable', 20, 16, 2, 2, [
    { name: 'labelVi', type: 'string', value: '[E] Nghe máy' },
  ]);
  m.writeFiles(outDir, 'map1_ptit');
}

// ---------- Build Map 2: Bus Dropoff & Factory Gate (40x30) ----------
function generateMap2(outDir: string): void {
  const m = new MapBuilder(40, 30, 22);
  // Road leading up to gate
  m.fill('floor', 16, 12, 8, 17, 23);
  // Factory perimeter wall & iron gate
  m.fill('walls', 2, 10, 36, 1, 8);
  m.fill('walls', 2, 11, 36, 1, 9);
  m.openDoorway(18, 10, 4, 2, 12);
  m.fill('propsLow', 18, 10, 4, 1, 11);
  // Courtyard behind gate
  m.fill('floor', 4, 4, 32, 6, 2);
  m.fill('walls', 0, 0, 40, 1, 8);
  m.fill('walls', 0, 29, 40, 1, 8);
  m.fill('walls', 0, 0, 1, 30, 8);
  m.fill('walls', 39, 0, 1, 30, 8);

  m.addObject('npcs', 'spawn_sang', 'spawn', 20, 25);
  m.addObject('npcs', 'npc_tien', 'npc', 20, 17, 1, 1, [{ name: 'sprite', type: 'string', value: 'tien' }]);
  m.addObject('npcs', 'npc_owner', 'npc', 20, 13, 1, 1, [{ name: 'sprite', type: 'string', value: 'owner' }]);
  m.addObject('interactables', 'greet_owner', 'interactable', 19, 13, 3, 2, [
    { name: 'labelVi', type: 'string', value: '[E] Chào chủ xưởng' },
  ]);
  m.writeFiles(outDir, 'map2_gate');
}

// ---------- Build Map 3: Branching Corridor Garment Factory (60x45) ----------
function generateMap3(outDir: string): void {
  // Base background = 1 (dark outdoor courtyard space between separate wings!)
  const m = new MapBuilder(60, 45, 1);

  // 1. Rooms (5 separate wings + corridors — NOT a solid box!)
  // Electrical Room (West-North)
  m.buildRoom(4, 3, 12, 10, 6);
  // Owner Office (North Center)
  m.buildRoom(24, 3, 14, 10, 5);
  // Restroom & Old Storage (North-East)
  m.buildRoom(44, 3, 12, 10, 7);
  // Main Sewing Hall (Center)
  m.buildRoom(22, 17, 18, 13, 3);
  // Fabric Storage (South-East)
  m.buildRoom(44, 28, 13, 13, 6);
  // Lobby & Guard Booth (South Center)
  m.buildRoom(23, 34, 16, 9, 3);
  // Manager Room — SAFE ZONE (South-West, 1 door)
  m.buildRoom(4, 34, 12, 9, 5);

  // 2. Corridors connecting wings (3–4 tiles wide so Sprint feels smooth)
  // Glass Corridor (West spine: South-West junction -> Electrical Room, with glass windows!)
  m.carveCorridor(8, 13, 4, 21, 4, true);
  // South-West Junction connecting Manager Room (1 door) <-> Glass Corridor <-> Lobby
  m.carveCorridor(16, 37, 7, 3, 4);
  m.openDoorway(15, 37, 2, 3, 12); // Single door into Safe Zone Manager Room
  m.openDoorway(22, 37, 2, 3, 12); // Door into Lobby
  m.openDoorway(8, 33, 4, 2, 12);  // Join Glass Corridor to SW junction
  // Door from Glass Corridor into Electrical Room
  m.openDoorway(8, 12, 4, 2, 12);
  // Tutorial turn corridor: Glass Corridor -> Main Sewing Hall
  m.carveCorridor(12, 22, 10, 3, 4);
  m.openDoorway(21, 22, 2, 3, 12);
  // North Aux Corridor: Electrical Room <-> Owner Office (loop prevents dead end!)
  m.carveCorridor(16, 6, 8, 3, 4);
  m.openDoorway(15, 6, 2, 3, 12);
  m.openDoorway(23, 6, 2, 3, 12);
  // North Corridor: Owner Office <-> Sewing Hall
  m.carveCorridor(29, 13, 4, 4, 4);
  m.openDoorway(29, 12, 4, 2, 12);
  m.openDoorway(29, 16, 4, 2, 12);
  // Center Corridor: Sewing Hall <-> Lobby
  m.carveCorridor(29, 30, 4, 4, 4);
  m.openDoorway(29, 29, 4, 2, 12);
  m.openDoorway(29, 33, 4, 2, 12);
  // East Corridor: Sewing Hall -> East junction -> Storage & Northeast Corridor
  m.carveCorridor(40, 22, 11, 3, 4);
  m.openDoorway(39, 22, 2, 3, 12);
  // Branch down to Fabric Storage
  m.carveCorridor(48, 25, 3, 4, 4);
  m.openDoorway(48, 28, 3, 2, 12);
  // Branch up to Restroom & Old Storage (Northeast Corridor)
  m.carveCorridor(48, 13, 3, 9, 4);
  m.openDoorway(48, 12, 3, 2, 12);
  // South-East link (Lobby <-> Fabric Storage — Day 2 Eavesdrop corridor!)
  m.carveCorridor(39, 36, 5, 3, 4);
  m.openDoorway(38, 36, 2, 3, 12);
  m.openDoorway(43, 36, 2, 3, 12);

  // Main Door (South of Lobby) & Side Gate (North of Restroom)
  m.openDoorway(29, 42, 4, 1, 12);
  m.fill('propsLow', 29, 42, 4, 1, 11);
  m.openDoorway(49, 3, 3, 2, 12);
  m.fill('propsLow', 49, 3, 3, 1, 11);

  // 3. Props & 2005 VN Factory Furniture
  // Manager room desk & calendar 2005
  m.fill('propsLow', 6, 37, 2, 1, 19);
  m.fill('propsHigh', 10, 35, 1, 1, 27);
  // Guard desk Chú Bảy in Lobby
  m.fill('propsLow', 25, 39, 2, 1, 20);
  // Sewing Hall: 2 rows of industrial sewing machines + fabric cutting table
  for (let sx = 25; sx <= 35; sx += 2) {
    m.fill('propsLow', sx, 20, 1, 1, 13);
    m.fill('propsLow', sx, 26, 1, 1, 13);
  }
  m.fill('propsLow', 36, 23, 2, 1, 14);
  // Fabric Storage shelves (with U-loop around them)
  m.fill('propsLow', 47, 32, 2, 4, 15);
  m.fill('propsLow', 52, 32, 2, 4, 15);
  // Electrical Room breaker & combo lock
  m.fill('propsLow', 7, 5, 2, 1, 17);
  // Owner Office electronic safe & desk
  m.fill('propsLow', 33, 5, 2, 1, 18);
  m.fill('propsLow', 27, 6, 2, 1, 19);
  // Restroom stalls + Cô Ba old cabinet (Destiny Notebook fixed spot)
  m.fill('propsLow', 46, 5, 1, 2, 30);
  m.fill('propsLow', 53, 6, 1, 2, 21);
  // Hiding lockers visual props
  m.fill('propsLow', 14, 21, 1, 1, 16); // Tutorial locker at turn!
  m.fill('propsLow', 55, 38, 1, 1, 16); // Storage cabinet
  m.fill('propsLow', 25, 5, 1, 1, 16);  // Owner office cabinet
  // Room sign plaques
  m.fill('propsHigh', 10, 13, 1, 1, 26);
  m.fill('propsHigh', 28, 17, 1, 1, 26);
  m.fill('propsHigh', 47, 29, 1, 1, 26);

  // 4. Object Layers (100% compliant with DATA_MODEL.md contract!)
  // Zones (define RoomNodes + neighbors so tiled-loader.ts builds FactoryMapGraph straight from this file!)
  const zones: Array<{
    id: string;
    labelVi: string;
    x: number;
    y: number;
    w: number;
    h: number;
    neighbors: string;
    safe?: boolean;
    powered?: boolean;
    extraTag?: string;
  }> = [
    { id: 'lobby_guard', labelVi: 'Sảnh vào & Chốt Chú Bảy', x: 23, y: 34, w: 16, h: 9, neighbors: 'south_west_junction,center_corridor,fabric_storage', powered: true },
    { id: 'south_west_junction', labelVi: 'Ngã ba Tây Nam', x: 16, y: 34, w: 7, h: 6, neighbors: 'lobby_guard,manager_room,glass_corridor', powered: true },
    { id: 'manager_room', labelVi: 'Phòng Quản lý (Khu An Toàn)', x: 4, y: 34, w: 12, h: 9, neighbors: 'south_west_junction', safe: true, extraTag: 'zone_safe_manager' },
    { id: 'glass_corridor', labelVi: 'Hành lang Kính (Đường rượt tập)', x: 8, y: 13, w: 13, h: 21, neighbors: 'south_west_junction,sewing_hall,electrical_room', extraTag: 'zone_rain_audio,zone_tutorial_window_break' },
    { id: 'electrical_room', labelVi: 'Phòng Điện (Tây Bắc)', x: 4, y: 3, w: 12, h: 10, neighbors: 'glass_corridor,north_aux_corridor' },
    { id: 'north_aux_corridor', labelVi: 'Hành lang phụ Bắc', x: 16, y: 5, w: 8, h: 5, neighbors: 'electrical_room,owner_office', powered: true },
    { id: 'owner_office', labelVi: 'Phòng Chủ xưởng (Bắc)', x: 24, y: 3, w: 14, h: 10, neighbors: 'north_aux_corridor,north_corridor', powered: true },
    { id: 'north_corridor', labelVi: 'Hành lang Bắc', x: 28, y: 13, w: 6, h: 4, neighbors: 'owner_office,sewing_hall', powered: true },
    { id: 'sewing_hall', labelVi: 'Khu Máy may chính (Trung tâm)', x: 22, y: 17, w: 18, h: 13, neighbors: 'glass_corridor,north_corridor,east_corridor,center_corridor', powered: true },
    { id: 'center_corridor', labelVi: 'Hành lang giữa', x: 28, y: 30, w: 6, h: 4, neighbors: 'sewing_hall,lobby_guard', powered: true },
    { id: 'east_corridor', labelVi: 'Hành lang Đông', x: 40, y: 21, w: 12, h: 7, neighbors: 'sewing_hall,fabric_storage,northeast_corridor' },
    { id: 'fabric_storage', labelVi: 'Kho Vải & Thành phẩm (Đông Nam)', x: 44, y: 28, w: 13, h: 13, neighbors: 'east_corridor,lobby_guard' },
    { id: 'northeast_corridor', labelVi: 'Hành lang Đông Bắc', x: 47, y: 13, w: 5, h: 9, neighbors: 'east_corridor,restroom_old_storage' },
    { id: 'restroom_old_storage', labelVi: 'Khu Vệ sinh & Đồ cũ (Đông Bắc)', x: 44, y: 3, w: 12, h: 10, neighbors: 'northeast_corridor' },
  ];

  for (const z of zones) {
    m.addObject('zones', z.id, 'room_zone', z.x, z.y, z.w, z.h, [
      { name: 'labelVi', type: 'string', value: z.labelVi },
      { name: 'neighbors', type: 'string', value: z.neighbors },
      { name: 'isSafeZone', type: 'bool', value: Boolean(z.safe) },
      { name: 'isPoweredLightZone', type: 'bool', value: Boolean(z.powered) },
      ...(z.extraTag ? [{ name: 'tags', type: 'string' as const, value: z.extraTag }] : []),
    ]);
  }
  // Named special trigger zones from DATA_MODEL.md
  m.addObject('zones', 'zone_eavesdrop_day2', 'trigger', 39, 36, 5, 3);
  m.addObject('zones', 'zone_tutorial_window_break', 'trigger', 8, 15, 4, 2, [
    { name: 'distanceToLockerPx', type: 'int', value: 192 },
  ]);

  // Required Interactables (all 12 from DATA_MODEL.md + Day 1-3 checklist/audit points)
  m.addObject('interactables', 'save_checklist_manager', 'save_point', 6, 37, 2, 2, [{ name: 'roomId', type: 'string', value: 'manager_room' }]);
  m.addObject('interactables', 'puzzle_combo_lock', 'puzzle', 7, 5, 1, 2, [{ name: 'roomId', type: 'string', value: 'electrical_room' }]);
  m.addObject('interactables', 'puzzle_breaker', 'puzzle', 8, 5, 1, 2, [{ name: 'roomId', type: 'string', value: 'electrical_room' }]);
  m.addObject('interactables', 'puzzle_safe', 'puzzle', 33, 5, 2, 2, [{ name: 'roomId', type: 'string', value: 'owner_office' }]);
  m.addObject('interactables', 'door_main', 'exit_door', 29, 41, 4, 2, [{ name: 'roomId', type: 'string', value: 'lobby_guard' }]);
  m.addObject('interactables', 'door_side_gate', 'exit_door', 49, 4, 3, 2, [{ name: 'roomId', type: 'string', value: 'restroom_old_storage' }]);
  m.addObject('interactables', 'clue_frag_1', 'fragment', 36, 23, 2, 2, [{ name: 'roomId', type: 'string', value: 'sewing_hall' }]);
  m.addObject('interactables', 'clue_frag_2', 'fragment', 50, 38, 2, 2, [{ name: 'roomId', type: 'string', value: 'fabric_storage' }]);
  m.addObject('interactables', 'clue_frag_3', 'fragment', 27, 6, 2, 2, [{ name: 'roomId', type: 'string', value: 'owner_office' }]);
  m.addObject('interactables', 'clue_destiny_notebook', 'notebook', 53, 6, 2, 2, [{ name: 'roomId', type: 'string', value: 'restroom_old_storage' }]);
  m.addObject('interactables', 'clue_note_power_code', 'clue', 25, 39, 2, 2, [{ name: 'roomId', type: 'string', value: 'lobby_guard' }]);
  m.addObject('interactables', 'clue_note_breaker_order', 'clue', 24, 19, 2, 2, [{ name: 'roomId', type: 'string', value: 'sewing_hall' }]);
  // Daytime audit stations
  m.addObject('interactables', 'audit_sewing_hall', 'day_audit', 31, 23, 2, 2, [{ name: 'roomId', type: 'string', value: 'sewing_hall' }]);
  m.addObject('interactables', 'audit_fabric_storage', 'day_audit', 50, 34, 2, 2, [{ name: 'roomId', type: 'string', value: 'fabric_storage' }]);

  // Required Hiding Spots (all 5 from DATA_MODEL.md)
  m.addObject('hiding_spots', 'hide_tutorial_locker', 'hiding_spot', 14, 21, 1, 2, [{ name: 'roomId', type: 'string', value: 'glass_corridor' }]);
  m.addObject('hiding_spots', 'hide_sewing_table', 'hiding_spot', 36, 24, 2, 1, [{ name: 'roomId', type: 'string', value: 'sewing_hall' }]);
  m.addObject('hiding_spots', 'hide_storage_cabinet', 'hiding_spot', 55, 38, 1, 2, [{ name: 'roomId', type: 'string', value: 'fabric_storage' }]);
  m.addObject('hiding_spots', 'hide_office_cabinet', 'hiding_spot', 25, 5, 1, 2, [{ name: 'roomId', type: 'string', value: 'owner_office' }]);
  m.addObject('hiding_spots', 'hide_restroom_stall', 'hiding_spot', 46, 5, 1, 2, [{ name: 'roomId', type: 'string', value: 'restroom_old_storage' }]);

  // Patrol Routes & Safe Reload Spawn
  m.addObject('patrol_routes', 'patrol_route_1', 'patrol_route', 30, 14, 1, 1, [
    { name: 'rooms', type: 'string', value: 'north_corridor,sewing_hall,center_corridor,sewing_hall' },
  ]);
  m.addObject('patrol_routes', 'patrol_route_2', 'patrol_route', 10, 15, 1, 1, [
    { name: 'rooms', type: 'string', value: 'glass_corridor,electrical_room,north_aux_corridor,owner_office,north_corridor' },
  ]);
  m.addObject('patrol_routes', 'patrol_route_3', 'patrol_route', 42, 23, 1, 1, [
    { name: 'rooms', type: 'string', value: 'sewing_hall,east_corridor,fabric_storage,lobby_guard,center_corridor' },
  ]);
  m.addObject('patrol_routes', 'ghost_safe_reload_spawn', 'ghost_spawn', 31, 14, 1, 1, [
    { name: 'roomId', type: 'string', value: 'north_corridor' },
  ]);

  // Daytime NPC & Player spawns
  m.addObject('npcs', 'spawn_sang_day1', 'spawn', 31, 39);
  m.addObject('npcs', 'spawn_sang_manager', 'spawn', 9, 38);
  m.addObject('npcs', 'npc_chu_bay', 'npc', 27, 39, 1, 1, [{ name: 'sprite', type: 'string', value: 'chu_bay_d1' }]);
  m.addObject('npcs', 'npc_chi_tu', 'npc', 28, 23, 1, 1, [{ name: 'sprite', type: 'string', value: 'chi_tu' }]);
  m.addObject('npcs', 'npc_co_ba', 'npc', 49, 9, 1, 1, [{ name: 'sprite', type: 'string', value: 'co_ba' }]);
  m.addObject('npcs', 'npc_sen_lei', 'npc', 33, 21, 1, 1, [{ name: 'sprite', type: 'string', value: 'sen_lei' }]);
  m.addObject('npcs', 'npc_su_an', 'npc', 35, 21, 1, 1, [{ name: 'sprite', type: 'string', value: 'su_an' }]);
  m.addObject('npcs', 'npc_worker_group', 'npc', 41, 37, 1, 1, [{ name: 'sprite', type: 'string', value: 'worker_group' }]);

  m.writeFiles(outDir, 'map3_factory');
}

// ---------- Execute ----------
const mapsDir = path.resolve('public/assets/maps');
const spritesDir = path.resolve('public/assets/sprites');
fs.mkdirSync(mapsDir, { recursive: true });

generateTileset(mapsDir);
generateSprites(spritesDir);
generateMap1(mapsDir);
generateMap2(mapsDir);
generateMap3(mapsDir);

console.log('Generated tileset (PNG+TSX), 12 character sprites (24x48 PNG), and 3 Tiled maps (.tmx + .tmj)!');
