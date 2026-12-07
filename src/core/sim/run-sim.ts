import fs from 'node:fs';
import path from 'node:path';
import { parseFactoryMapGraphFromTmj } from '../../maps/tiled-loader.js';
import { runReachabilitySimulationSuite } from './reachability.js';

const tmjPath = path.resolve('public/assets/maps/map3_factory.tmj');
const rawTmj = JSON.parse(fs.readFileSync(tmjPath, 'utf8'));
const realGraph = parseFactoryMapGraphFromTmj(rawTmj);

const summary = runReachabilitySimulationSuite({
  runsPerScenario: 80,
  seed: 20051203,
  graph: realGraph,
});

console.log('=== RED-DRESS (2005) — GIẢ LẬP KHÔNG KẸT ĐƯỜNG TRÊN BẢN ĐỒ TILED THẬT (TẦNG 2) ===');
console.log(`Nguồn bản đồ      : ${tmjPath} (${realGraph.widthTiles}x${realGraph.heightTiles} ô)`);
console.log(`Tổng lượt giả lập : ${summary.totalRuns}`);
console.log(`Đạt (không kẹt)   : ${summary.passedRuns}`);
console.log(`Số lượt bị kẹt    : ${summary.softLocks}`);
console.log(`Kiểm chuẩn Map 3  : ${summary.mapValidationValid ? 'HỢP LỆ' : 'LỖI'}`);
console.log(`Bỏ qua thoại phụ  : ${summary.optionalDialoguesSkipped ? 'CÓ (100% đường đi độc lập)' : 'KHÔNG'}`);
console.log('Phân bổ 5 kết thúc đạt được:', summary.endingCounts);

if (summary.failures.length > 0) {
  console.error('Danh sách lỗi:', summary.failures.slice(0, 10));
  process.exitCode = 1;
}
