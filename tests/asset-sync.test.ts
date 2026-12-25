import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

function sha256File(filePath: string): string {
  const buf = fs.readFileSync(filePath);
  return crypto.createHash('sha256').update(buf).digest('hex');
}

interface TiledLayerSummary {
  name: string;
  width: number;
  height: number;
  data: number[];
}

interface TiledObjectSummary {
  name: string;
  x: number;
  y: number;
  width: number;
  height: number;
}

function getXmlAttr(attrs: string, key: string): string {
  const match = attrs.match(new RegExp(`\\b${key}="([^"]*)"`));
  return match ? match[1]! : '';
}

function parseTmx(xml: string): {
  width: number;
  height: number;
  layers: TiledLayerSummary[];
  objects: TiledObjectSummary[];
} {
  const mapMatch = xml.match(/<map\b([^>]*)>/);
  if (!mapMatch) {
    throw new Error('Invalid TMX: missing <map> root element');
  }
  const width = Number(getXmlAttr(mapMatch[1]!, 'width'));
  const height = Number(getXmlAttr(mapMatch[1]!, 'height'));

  const layers: TiledLayerSummary[] = [];
  const layerRegex = /<layer\b([^>]*)>[\s\S]*?<data\b[^>]*encoding="csv"[^>]*>([\s\S]*?)<\/data>[\s\S]*?<\/layer>/g;
  for (const m of xml.matchAll(layerRegex)) {
    const attrs = m[1]!;
    const rawCsv = m[2]!;
    layers.push({
      name: getXmlAttr(attrs, 'name'),
      width: Number(getXmlAttr(attrs, 'width')),
      height: Number(getXmlAttr(attrs, 'height')),
      data: rawCsv
        .split(',')
        .map((s) => s.trim())
        .filter((s) => s.length > 0)
        .map((s) => Number(s)),
    });
  }

  const objects: TiledObjectSummary[] = [];
  const objRegex = /<object\b([^>]*?)(?:\/>|>)/g;
  for (const m of xml.matchAll(objRegex)) {
    const attrs = m[1]!;
    objects.push({
      name: getXmlAttr(attrs, 'name'),
      x: Number(getXmlAttr(attrs, 'x')),
      y: Number(getXmlAttr(attrs, 'y')),
      width: Number(getXmlAttr(attrs, 'width')),
      height: Number(getXmlAttr(attrs, 'height')),
    });
  }

  return { width, height, layers, objects };
}

describe('Asset Sync Verification (F1)', () => {
  it('keeps config/balance.json byte-identical (SHA-256) with godot/assets/config/balance.json', () => {
    const rootBalance = path.resolve('config/balance.json');
    const godotBalance = path.resolve('godot/assets/config/balance.json');
    expect(fs.existsSync(rootBalance), 'Missing config/balance.json').toBe(true);
    expect(fs.existsSync(godotBalance), 'Missing godot/assets/config/balance.json').toBe(true);
    expect(sha256File(godotBalance)).toBe(sha256File(rootBalance));
  });

  it('keeps all 3 Tiled .tmj maps byte-identical (SHA-256) between public/assets/maps and godot/assets/maps', () => {
    const maps = ['map1_ptit.tmj', 'map2_gate.tmj', 'map3_factory.tmj'];
    for (const file of maps) {
      const publicPath = path.resolve('public/assets/maps', file);
      const godotPath = path.resolve('godot/assets/maps', file);
      expect(fs.existsSync(publicPath), `Missing public/assets/maps/${file}`).toBe(true);
      expect(fs.existsSync(godotPath), `Missing godot/assets/maps/${file}`).toBe(true);
      expect(sha256File(godotPath), `SHA-256 mismatch for ${file}`).toBe(sha256File(publicPath));
    }
  });

  it('keeps map3_factory.tmx (XML) synchronized with map3_factory.tmj (JSON) on size, 4 tile layers, and all objects', () => {
    const tmxPath = path.resolve('public/assets/maps/map3_factory.tmx');
    const tmjPath = path.resolve('public/assets/maps/map3_factory.tmj');
    expect(fs.existsSync(tmxPath), 'Missing map3_factory.tmx').toBe(true);
    expect(fs.existsSync(tmjPath), 'Missing map3_factory.tmj').toBe(true);

    const tmx = parseTmx(fs.readFileSync(tmxPath, 'utf8'));
    const tmj = JSON.parse(fs.readFileSync(tmjPath, 'utf8')) as {
      width: number;
      height: number;
      layers: Array<{
        name: string;
        type: string;
        width?: number;
        height?: number;
        data?: number[];
        objects?: Array<{
          name: string;
          x: number;
          y: number;
          width: number;
          height: number;
        }>;
      }>;
    };

    expect(tmx.width).toBe(80);
    expect(tmx.height).toBe(60);
    expect(tmj.width).toBe(80);
    expect(tmj.height).toBe(60);

    const expectedLayers = ['floor', 'walls', 'props_low', 'props_high'];
    const tmjTileLayers = tmj.layers.filter((l) => l.type === 'tilelayer');
    expect(tmx.layers.map((l) => l.name)).toEqual(expectedLayers);
    expect(tmjTileLayers.map((l) => l.name)).toEqual(expectedLayers);

    for (const layerName of expectedLayers) {
      const tmxLayer = tmx.layers.find((l) => l.name === layerName)!;
      const tmjLayer = tmjTileLayers.find((l) => l.name === layerName)!;
      expect(tmxLayer.width, `TMX width mismatch for layer ${layerName}`).toBe(tmjLayer.width);
      expect(tmxLayer.height, `TMX height mismatch for layer ${layerName}`).toBe(tmjLayer.height);
      expect(tmxLayer.data, `Tile data mismatch for layer ${layerName}`).toEqual(tmjLayer.data);
    }

    const tmjObjects: TiledObjectSummary[] = tmj.layers
      .filter((l) => l.type === 'objectgroup')
      .flatMap((l) =>
        (l.objects ?? []).map((o) => ({
          name: o.name,
          x: o.x,
          y: o.y,
          width: o.width,
          height: o.height,
        })),
      );

    const sortByName = (a: TiledObjectSummary, b: TiledObjectSummary) => a.name.localeCompare(b.name);
    expect(tmx.objects.length).toBe(tmjObjects.length);
    expect([...tmx.objects].sort(sortByName)).toEqual([...tmjObjects].sort(sortByName));
  });
});
