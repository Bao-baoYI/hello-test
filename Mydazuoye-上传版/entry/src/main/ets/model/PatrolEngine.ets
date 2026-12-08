import { checkpointAt, DOCK, GATE, isFloor, shortestPath, validRoute } from './FloorPlan';

export enum Phase {
  Ready = 'ready',
  Patrol = 'patrol',
  Return = 'return',
  Charge = 'charge',
  Done = 'done',
  Depleted = 'depleted'
}

export enum EventKind {
  Operation = 'operation',
  Rule = 'rule',
  Checkpoint = 'checkpoint',
  Warning = 'warning'
}

export interface PatrolRules {
  returnEnabled: boolean;
  returnBelow: number;
  resumeEnabled: boolean;
  resumeAt: number;
  detour: boolean;
}

export interface PatrolEvent {
  id: number;
  tick: number;
  kind: EventKind;
  text: string;
}

export interface PatrolSnapshot {
  version: number;
  phase: Phase;
  active: boolean;
  cell: number;
  battery: number;
  route: number[];
  visited: number;
  gateBlocked: boolean;
  waiting: boolean;
  detourNoted: boolean;
  resumeMission: boolean;
  tick: number;
  nextEvent: number;
  rules: PatrolRules;
  events: PatrolEvent[];
}

export const DEMO_BATTERY: number = 24;

export function defaultRules(): PatrolRules {
  return { returnEnabled: true, returnBelow: 25, resumeEnabled: true, resumeAt: 80, detour: true };
}

export function validRules(rules: PatrolRules): boolean {
  return typeof rules.returnEnabled === 'boolean' && typeof rules.resumeEnabled === 'boolean' &&
    typeof rules.detour === 'boolean' && Number.isInteger(rules.returnBelow) &&
    Number.isInteger(rules.resumeAt) && rules.returnBelow >= 5 && rules.returnBelow <= 60 &&
    rules.resumeAt >= 10 && rules.resumeAt <= 100 && rules.resumeAt > rules.returnBelow;
}

function validPhase(phase: Phase): boolean {
  return phase === Phase.Ready || phase === Phase.Patrol || phase === Phase.Return ||
    phase === Phase.Charge || phase === Phase.Done || phase === Phase.Depleted;
}

function validEvent(event: PatrolEvent): boolean {
  return event !== null && Number.isInteger(event.id) && event.id > 0 &&
    Number.isInteger(event.tick) && event.tick >= 0 && typeof event.text === 'string' &&
    (event.kind === EventKind.Operation || event.kind === EventKind.Rule ||
      event.kind === EventKind.Checkpoint || event.kind === EventKind.Warning);
}

export function decodeSnapshot(raw: string): PatrolSnapshot | undefined {
  try {
    const data = JSON.parse(raw) as PatrolSnapshot;
    if (data === null || data.version !== 1 || !validPhase(data.phase) ||
      typeof data.active !== 'boolean' || !isFloor(data.cell) || !Number.isInteger(data.battery) ||
      data.battery < 0 || data.battery > 100 || !Array.isArray(data.route) || !validRoute(data.route) ||
      !Number.isInteger(data.visited) || data.visited < 0 || data.visited > data.route.length ||
      typeof data.gateBlocked !== 'boolean' || typeof data.waiting !== 'boolean' ||
      typeof data.detourNoted !== 'boolean' || typeof data.resumeMission !== 'boolean' ||
      !Number.isInteger(data.tick) || data.tick < 0 || !Number.isInteger(data.nextEvent) ||
      data.nextEvent < 1 || !data.rules || !validRules(data.rules) ||
      !Array.isArray(data.events) || data.events.length > 80 ||
      !data.events.every((event: PatrolEvent, index: number) => validEvent(event) &&
        event.id < data.nextEvent && event.tick <= data.tick &&
        (index === 0 || data.events[index - 1].id > event.id))) {
      return undefined;
    }
    if ((data.phase === Phase.Charge && data.cell !== DOCK) ||
      (data.phase === Phase.Patrol && data.visited === data.route.length) ||
      (data.phase === Phase.Done && data.visited !== data.route.length) ||
      (data.active && data.phase !== Phase.Patrol && data.phase !== Phase.Return && data.phase !== Phase.Charge)) {
      return undefined;
    }
    return data;
  } catch {
    return undefined;
  }
}

export function phaseName(data: PatrolSnapshot): string {
  if (data.phase === Phase.Ready) return '待命';
  if (data.phase === Phase.Done) return '巡检完成';
  if (data.phase === Phase.Depleted) return '电量耗尽';
  if (!data.active) return '已暂停';
  if (data.waiting) return '等待通道';
  if (data.phase === Phase.Return) return '返回充电桩';
  if (data.phase === Phase.Charge) return '正在充电';
  return '正在巡检';
}

export function nextTarget(data: PatrolSnapshot): number {
  if (data.phase === Phase.Return || data.phase === Phase.Charge) return DOCK;
  if (data.phase === Phase.Done || data.phase === Phase.Depleted) return -1;
  return data.route[data.visited];
}

export function displayedPath(data: PatrolSnapshot): number[] {
  const target = nextTarget(data);
  if (target < 0) return [];
  const path = shortestPath(data.cell, target);
  if (data.gateBlocked && path.includes(GATE) && data.cell !== GATE) {
    return data.rules.detour ? shortestPath(data.cell, target, GATE) : [];
  }
  return path;
}

export function eventTime(tick: number): string {
  const minutes = Math.floor(tick / 60).toString().padStart(2, '0');
  const seconds = (tick % 60).toString().padStart(2, '0');
  return minutes + ':' + seconds;
}

export class PatrolEngine {
  private data: PatrolSnapshot = {
    version: 1, phase: Phase.Ready, active: false, cell: DOCK, battery: 100, route: [2, 8, 44],
    visited: 0, gateBlocked: false, waiting: false, detourNoted: false, resumeMission: false,
    tick: 0, nextEvent: 1, rules: defaultRules(), events: []
  };

  constructor(restored?: PatrolSnapshot) {
    if (restored) {
      this.data = this.copy(restored);
      this.data.active = false;
    }
  }

  snapshot(): PatrolSnapshot {
    return this.copy(this.data);
  }

  private copy(data: PatrolSnapshot): PatrolSnapshot {
    return {
      version: data.version, phase: data.phase, active: data.active, cell: data.cell, battery: data.battery,
      route: data.route.slice(), visited: data.visited, gateBlocked: data.gateBlocked, waiting: data.waiting,
      detourNoted: data.detourNoted, resumeMission: data.resumeMission, tick: data.tick, nextEvent: data.nextEvent,
      rules: {
        returnEnabled: data.rules.returnEnabled, returnBelow: data.rules.returnBelow,
        resumeEnabled: data.rules.resumeEnabled, resumeAt: data.rules.resumeAt, detour: data.rules.detour
      },
      events: data.events.slice()
    };
  }

  private log(kind: EventKind, text: string): void {
    this.data.events.unshift({ id: this.data.nextEvent++, tick: this.data.tick, kind: kind, text: text });
    if (this.data.events.length > 80) this.data.events.pop();
  }

  setRoute(route: number[]): boolean {
    if (this.data.phase !== Phase.Ready || !validRoute(route)) return false;
    this.data.route = route.slice();
    this.log(EventKind.Operation, '已保存 ' + route.length + ' 个巡检点的访问顺序');
    return true;
  }

  setRules(rules: PatrolRules): boolean {
    if (!validRules(rules)) return false;
    this.data.rules = {
      returnEnabled: rules.returnEnabled, returnBelow: rules.returnBelow, resumeEnabled: rules.resumeEnabled,
      resumeAt: rules.resumeAt, detour: rules.detour
    };
    this.data.detourNoted = false;
    this.log(EventKind.Operation, '已更新自动联动规则');
    return true;
  }

  setBattery(percent: number): boolean {
    if (!Number.isInteger(percent) || percent < 0 || percent > 100) return false;
    this.data.battery = percent;
    this.log(EventKind.Operation, '模拟电量已设为 ' + percent + '%');
    return true;
  }

  toggleGate(): void {
    this.data.gateBlocked = !this.data.gateBlocked;
    this.data.detourNoted = false;
    const text = this.data.gateBlocked ? '西侧通道出现障碍' : '西侧通道已恢复通行';
    this.log(this.data.gateBlocked ? EventKind.Warning : EventKind.Operation, text);
  }

  start(): boolean {
    if (this.data.active || this.data.phase === Phase.Done || this.data.phase === Phase.Depleted) return false;
    if (this.data.phase === Phase.Ready) {
      this.data.phase = Phase.Patrol;
      this.log(EventKind.Operation, '已启动闭馆巡检');
    } else {
      this.log(EventKind.Operation, '已继续上次操作');
    }
    this.data.active = true;
    return true;
  }

  pause(): void {
    if (!this.data.active) return;
    this.data.active = false;
    this.log(EventKind.Operation, '已暂停并保留巡检进度');
  }

  reset(): void {
    this.data.phase = Phase.Ready;
    this.data.active = false;
    this.data.cell = DOCK;
    this.data.battery = 100;
    this.data.visited = 0;
    this.data.gateBlocked = false;
    this.data.waiting = false;
    this.data.detourNoted = false;
    this.data.resumeMission = false;
    this.data.tick = 0;
    this.data.events = [];
    this.log(EventKind.Operation, '已重置仿真');
  }

  returnToDock(): boolean {
    if (this.data.phase === Phase.Return || this.data.phase === Phase.Charge ||
      this.data.phase === Phase.Depleted) return false;
    this.beginReturn(this.data.phase === Phase.Patrol, EventKind.Operation, '已手动召回机器人');
    return true;
  }

  private beginReturn(resumeMission: boolean, kind: EventKind, text: string): void {
    this.data.phase = Phase.Return;
    this.data.resumeMission = resumeMission;
    this.data.active = true;
    this.data.waiting = false;
    this.data.detourNoted = false;
    this.log(kind, text);
  }

  advance(): void {
    if (!this.data.active) return;
    this.data.tick++;
    if (this.data.phase === Phase.Charge) {
      this.charge();
      return;
    }
    if (this.data.phase === Phase.Patrol && this.data.rules.returnEnabled &&
      this.data.battery < this.data.rules.returnBelow) {
      this.beginReturn(true, EventKind.Rule, '电量低于 ' + this.data.rules.returnBelow + '%，自动返航');
    }
    const target = nextTarget(this.data);
    if (this.data.cell !== target && !this.move(target)) return;
    if (this.data.cell === target) this.arrive(target);
  }

  private move(target: number): boolean {
    if (this.data.battery === 0) {
      this.data.phase = Phase.Depleted;
      this.data.active = false;
      this.data.waiting = false;
      this.log(EventKind.Warning, '电量耗尽，机器人停止移动。可重置仿真。');
      return false;
    }
    const path = displayedPath(this.data);
    if (path.length < 2) {
      if (!this.data.waiting) this.log(EventKind.Rule, '通道不可通行，等待解除障碍');
      this.data.waiting = true;
      return false;
    }
    if (this.data.waiting) {
      this.data.waiting = false;
      this.log(EventKind.Rule, '恢复通行，继续前往目标');
    }
    if (this.data.gateBlocked && this.data.rules.detour && !this.data.detourNoted &&
      this.data.cell !== GATE && shortestPath(this.data.cell, target).includes(GATE)) {
      this.data.detourNoted = true;
      this.log(EventKind.Rule, '西侧通道受阻，已重算绕行路线');
    }
    this.data.cell = path[1];
    this.data.battery--;
    return true;
  }

  private arrive(target: number): void {
    this.data.waiting = false;
    this.data.detourNoted = false;
    if (this.data.phase === Phase.Return) {
      this.data.phase = Phase.Charge;
      this.log(EventKind.Operation, '已抵达充电桩，开始充电');
      return;
    }
    this.data.visited++;
    this.log(EventKind.Checkpoint, '已完成 ' + (checkpointAt(target)?.name ?? '巡检点') + ' 巡检');
    if (this.data.visited === this.data.route.length) {
      this.data.phase = Phase.Done;
      this.data.active = false;
      this.log(EventKind.Checkpoint, '全部巡检点已完成');
    }
  }

  private charge(): void {
    this.data.battery = Math.min(100, this.data.battery + 8);
    if (this.data.resumeMission && this.data.rules.resumeEnabled && this.data.battery >= this.data.rules.resumeAt) {
      this.data.phase = Phase.Patrol;
      this.data.resumeMission = false;
      this.log(EventKind.Rule, '充电达到 ' + this.data.rules.resumeAt + '%，继续未完成的巡检点');
      return;
    }
    if (this.data.battery === 100) {
      this.data.active = false;
      this.data.phase = this.data.resumeMission ? Phase.Patrol :
        (this.data.visited === this.data.route.length ? Phase.Done : Phase.Ready);
      this.data.resumeMission = false;
      this.log(EventKind.Operation, '充电完成');
    }
  }
}
