export const COLUMNS: number = 9;
export const ROWS: number = 7;
export const DOCK: number = 54;
export const GATE: number = 18;

export interface Checkpoint {
  cell: number;
  code: string;
  name: string;
}

export const CHECKPOINTS: Checkpoint[] = [
  { cell: 2, code: 'A', name: '北阅览区' },
  { cell: 8, code: 'B', name: '东书库' },
  { cell: 44, code: 'C', name: '自习区' },
  { cell: 57, code: 'D', name: '借阅台' }
];

const SHELVES: number[] = [1, 5, 10, 14, 29, 33, 38, 42, 55, 59];

export function isShelf(cell: number): boolean {
  return SHELVES.includes(cell);
}

export function isFloor(cell: number): boolean {
  return Number.isInteger(cell) && cell >= 0 && cell < COLUMNS * ROWS && !isShelf(cell);
}

export function checkpointAt(cell: number): Checkpoint | undefined {
  return CHECKPOINTS.find((point: Checkpoint) => point.cell === cell);
}

// Breadth-first search finds the shortest walkable route on the four-neighbor grid.
export function shortestPath(start: number, target: number, blocked: number = -1): number[] {
  if (!isFloor(start) || !isFloor(target) || (target === blocked && start !== target)) {
    return [];
  }
  const parent: number[] = new Array<number>(COLUMNS * ROWS).fill(-1);
  const queue: number[] = [start];
  parent[start] = start;
  for (let head = 0; head < queue.length && parent[target] === -1; head++) {
    const cell = queue[head];
    const column = cell % COLUMNS;
    const neighbors: number[] = [
      cell - COLUMNS,
      column === COLUMNS - 1 ? -1 : cell + 1,
      cell + COLUMNS,
      column === 0 ? -1 : cell - 1
    ];
    for (const next of neighbors) {
      if (isFloor(next) && next !== blocked && parent[next] === -1) {
        parent[next] = cell;
        queue.push(next);
      }
    }
  }
  if (parent[target] === -1) {
    return [];
  }
  const path: number[] = [target];
  for (let cell = target; cell !== start;) {
    cell = parent[cell];
    path.push(cell);
  }
  return path.reverse();
}

export function validRoute(route: number[]): boolean {
  return route.length > 0 && route.length <= CHECKPOINTS.length &&
    route.every((cell: number, index: number) => checkpointAt(cell) !== undefined && route.indexOf(cell) === index);
}
