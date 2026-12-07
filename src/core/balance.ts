import rawBalance from '../../config/balance.json' with { type: 'json' };
import { BalanceConfigSchema, type BalanceConfig } from './types.js';

export function loadBalanceConfig(override?: unknown): BalanceConfig {
  return BalanceConfigSchema.parse(override ?? rawBalance);
}

export const DEFAULT_BALANCE: BalanceConfig = loadBalanceConfig();
