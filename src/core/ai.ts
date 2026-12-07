import { DEFAULT_BALANCE } from './balance.js';
import type { BalanceConfig, FragmentId, GhostState, NightRuntimeState } from './types.js';

export interface GhostRuntime {
  state: GhostState;
  currentRoomId: string;
  routeIndex: number;
  waypointIndex: number;
  hesitateRemainingSec: number;
  searchRemainingSec: number;
  lastSeenRoomId: string | null;
  sawPlayerEnterHidingSpotId: string | null;
}

export interface GhostPerceptionInput {
  distanceToPlayerPx: number;
  hasLineOfSight: boolean;
  playerInVisionCone: boolean;
  playerInPoweredLight: boolean;
  playerIsSprinting: boolean;
  playerRoomId: string;
  dtSec: number;
}

export interface GhostTickResult {
  caughtPlayer: boolean;
  heartbeatIntensity: number;
  herdingTargetRoomId: string | null;
  state: GhostState;
}

const FRAGMENT_ROOM_MAP: Record<FragmentId, string> = {
  frag_1: 'sewing_hall',
  frag_2: 'fabric_storage',
  frag_3: 'owner_office',
};

export function createGhostRuntime(startRoomId: string): GhostRuntime {
  return {
    state: 'patrol',
    currentRoomId: startRoomId,
    routeIndex: 0,
    waypointIndex: 0,
    hesitateRemainingSec: 0,
    searchRemainingSec: 0,
    lastSeenRoomId: null,
    sawPlayerEnterHidingSpotId: null,
  };
}

export function computeHeartbeatIntensity(
  distancePx: number,
  balance: BalanceConfig = DEFAULT_BALANCE,
): number {
  // Applies in all situations (patrol, behind walls, hiding)
  if (distancePx >= balance.ghost.heartbeatMaxRadiusPx) return 0;
  if (distancePx <= 0) return 1;
  return Number((1 - distancePx / balance.ghost.heartbeatMaxRadiusPx).toFixed(3));
}

export function getSubtleHerdingTargetRoom(runtime: NightRuntimeState): string | null {
  // Only during real chase (outside tutorial):
  // - Missing fragment -> herd toward first uncollected fragment
  // - All 3 fragments collected, NOT yet assembled -> normal chase (null)
  // - Assembled, notebook NOT yet collected -> herd toward restroom_old_storage
  // - Notebook collected -> normal chase (null)
  if (runtime.inTutorialChase) return null;

  const collected = runtime.save.inventory.memoryFragmentsCollected;
  const allFragments: readonly FragmentId[] = ['frag_1', 'frag_2', 'frag_3'];
  const missing = allFragments.find((id) => !collected.includes(id));
  if (missing !== undefined) {
    return FRAGMENT_ROOM_MAP[missing];
  }

  if (!runtime.save.inventory.fragmentsAssembled) {
    return null;
  }

  if (!runtime.save.inventory.hasDestinyNotebook) {
    return 'restroom_old_storage';
  }

  return null;
}

export function notifyGhostPlayerEnteredHiding(
  ghost: GhostRuntime,
  spotId: string,
  wasInLineOfSight: boolean,
): void {
  if (wasInLineOfSight) {
    ghost.sawPlayerEnterHidingSpotId = spotId;
  } else {
    ghost.sawPlayerEnterHidingSpotId = null;
  }
}

export function tickGhostAI(
  ghost: GhostRuntime,
  runtime: NightRuntimeState,
  input: GhostPerceptionInput,
  balance: BalanceConfig = DEFAULT_BALANCE,
): GhostTickResult {
  const heartbeatIntensity = computeHeartbeatIntensity(input.distanceToPlayerPx, balance);

  if (runtime.isTabOpen && !runtime.isBeingChased) {
    ghost.state = 'paused';
    return {
      caughtPlayer: false,
      heartbeatIntensity,
      herdingTargetRoomId: null,
      state: ghost.state,
    };
  }

  if (ghost.state === 'paused') {
    ghost.state = 'patrol';
  }

  // Safe zone immediately breaks chase and sends ghost back to patrol
  if (runtime.inSafeZone) {
    ghost.state = 'patrol';
    ghost.sawPlayerEnterHidingSpotId = null;
    runtime.isBeingChased = false;
    return {
      caughtPlayer: false,
      heartbeatIntensity,
      herdingTargetRoomId: null,
      state: ghost.state,
    };
  }

  const visionRange =
    runtime.flashlightOn || input.playerInPoweredLight
      ? balance.ghost.visionRangeLitPx
      : balance.ghost.visionRangeDarkPx;

  const canSeeUnHiddenPlayer =
    !runtime.isHiding &&
    input.hasLineOfSight &&
    input.playerInVisionCone &&
    input.distanceToPlayerPx <= visionRange;

  const hearsNearbySprint =
    !runtime.isHiding &&
    input.playerIsSprinting &&
    input.distanceToPlayerPx <= balance.ghost.hearingSprintRadiusPx;

  // Player spotted while hiding ONLY if ghost actually saw player enter this hiding spot
  const chasingKnownHidingSpot =
    runtime.isHiding &&
    ghost.sawPlayerEnterHidingSpotId !== null &&
    ghost.sawPlayerEnterHidingSpotId === runtime.hidingSpotId;

  if (canSeeUnHiddenPlayer || chasingKnownHidingSpot) {
    ghost.lastSeenRoomId = input.playerRoomId;
    if (ghost.state === 'patrol' || ghost.state === 'search') {
      // Hesitation beat before chase starts
      ghost.state = 'hesitate';
      ghost.hesitateRemainingSec = balance.ghost.hesitationSec;
    } else if (ghost.state === 'hesitate') {
      ghost.hesitateRemainingSec -= input.dtSec;
      if (ghost.hesitateRemainingSec <= 0) {
        ghost.state = 'chase';
        runtime.isBeingChased = true;
      }
    } else if (ghost.state === 'chase') {
      runtime.isBeingChased = true;
    }
  } else if (ghost.state === 'chase' || ghost.state === 'hesitate') {
    // Lost sight -> transition to searching last seen position (never checks hidden lockers)
    ghost.state = 'search';
    ghost.searchRemainingSec = balance.ghost.searchDurationSec;
    ghost.sawPlayerEnterHidingSpotId = null;
    runtime.isBeingChased = false;
  } else if (hearsNearbySprint && ghost.state === 'patrol') {
    // Only nearby sprint attracts ghost to investigate
    ghost.state = 'search';
    ghost.lastSeenRoomId = input.playerRoomId;
    ghost.searchRemainingSec = balance.ghost.searchDurationSec;
  } else if (ghost.state === 'search') {
    ghost.searchRemainingSec -= input.dtSec;
    if (ghost.searchRemainingSec <= 0) {
      ghost.state = 'patrol';
      ghost.lastSeenRoomId = null;
    }
  }

  // Touching ghost catches player ONLY outside tutorial chase and when not safely hidden out of sight
  const vulnerableToTouch = !runtime.inTutorialChase && (!runtime.isHiding || chasingKnownHidingSpot);
  const caughtPlayer = vulnerableToTouch && input.distanceToPlayerPx <= 18;

  return {
    caughtPlayer,
    heartbeatIntensity,
    herdingTargetRoomId: ghost.state === 'chase' ? getSubtleHerdingTargetRoom(runtime) : null,
    state: ghost.state,
  };
}
