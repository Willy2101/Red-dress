import fs from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';
import { runReachabilitySimulationSuite } from '../src/core/sim/reachability.js';
import { createApprovedBranchingMap3Graph } from '../src/maps/graph.js';
import { parseFactoryMapGraphFromTmj } from '../src/maps/tiled-loader.js';
import { validateFactoryMapGraph } from '../src/maps/validator.js';

describe('Map 3 Branching Contract Validator & Tier-2 560-Run Simulation', () => {
  it('loads real Tiled map3_factory.tmj from disk and validates all 3 map files & branching contract with zero errors', () => {
    const mapsDir = path.resolve('public/assets/maps');
    for (const f of [
      'red_dress_tileset.png',
      'red_dress_tileset.tsx',
      'map1_ptit.tmx',
      'map1_ptit.tmj',
      'map2_gate.tmx',
      'map2_gate.tmj',
      'map3_factory.tmx',
      'map3_factory.tmj',
    ]) {
      expect(fs.existsSync(path.join(mapsDir, f)), `Missing ${f}`).toBe(true);
    }

    const rawTmj = JSON.parse(fs.readFileSync(path.join(mapsDir, 'map3_factory.tmj'), 'utf8'));
    const realGraph = parseFactoryMapGraphFromTmj(rawTmj);
    const result = validateFactoryMapGraph(realGraph);
    expect(result.valid).toBe(true);
    expect(result.errors).toEqual([]);
    expect(realGraph.widthTiles).toBe(60);
    expect(realGraph.heightTiles).toBe(45);
  });

  it('catches broken Tiled edits (missing fragment, isolated wing, unsafe reload ghost spawn, overly long tutorial corridor)', () => {
    const broken = createApprovedBranchingMap3Graph();
    // Simulate user accidentally deleting frag_2 and severing restroom corridor
    broken.rooms.fabric_storage!.interactables = [];
    broken.rooms.northeast_corridor!.neighbors = ['east_corridor'];
    broken.rooms.restroom_old_storage!.neighbors = [];
    broken.safeReloadGhostRoomId = 'south_west_junction'; // too close to Manager Room
    broken.tutorialWindowBreakDistancePx = 999; // impossible before stamina runs out

    const result = validateFactoryMapGraph(broken);
    expect(result.valid).toBe(false);
    expect(result.errors.some((e) => e.includes('clue_frag_2'))).toBe(true);
    expect(result.errors.some((e) => e.includes('restroom_old_storage'))).toBe(true);
    expect(result.errors.some((e) => e.includes('quá sát cửa Khu An Toàn'))).toBe(true);
    expect(result.errors.some((e) => e.includes('Hành lang rượt tập quá dài'))).toBe(true);
  });

  it('proves 0 soft-locks across 560 randomized headless runs on the REAL Tiled map3_factory.tmj covering all 5 endings while skipping all optional day dialogues', () => {
    const rawTmj = JSON.parse(
      fs.readFileSync(path.resolve('public/assets/maps/map3_factory.tmj'), 'utf8'),
    );
    const realGraph = parseFactoryMapGraphFromTmj(rawTmj);

    const summary = runReachabilitySimulationSuite({
      runsPerScenario: 80, // 7 scenarios × 80 = 560 runs
      seed: 20051203,
      graph: realGraph,
    });

    expect(summary.mapValidationValid).toBe(true);
    expect(summary.totalRuns).toBe(560);
    expect(summary.passedRuns).toBe(560);
    expect(summary.softLocks).toBe(0);
    expect(summary.failures).toEqual([]);
    expect(summary.optionalDialoguesSkipped).toBe(true);

    // Every single one of the 5 endings is reached cleanly on the real Tiled map
    expect(summary.endingCounts.bad_ending).toBe(160);
    expect(summary.endingCounts.thoat_than_trong_dem).toBe(80);
    expect(summary.endingCounts.ho_so_dang_do).toBe(80);
    expect(summary.endingCounts.chan_tuong_1).toBe(160);
    expect(summary.endingCounts.chan_tuong_2).toBe(80);
  });
});
