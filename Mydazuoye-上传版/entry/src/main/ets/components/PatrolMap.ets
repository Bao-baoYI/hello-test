import { checkpointAt, COLUMNS, DOCK, GATE, isShelf } from '../model/FloorPlan';

export const PAPER: string = '#F4F5EF';
export const WHITE: string = '#FFFFFF';
export const INK: string = '#172C25';
export const MUTED: string = '#50655B';
export const GREEN: string = '#255745';
export const SAGE: string = '#DCEBD9';
export const BORDER: string = '#D8E1D6';
export const AMBER: string = '#81501A';
export const AMBER_BG: string = '#FBE9D1';

const MAP_ROWS: number[][] = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8],
  [9, 10, 11, 12, 13, 14, 15, 16, 17],
  [18, 19, 20, 21, 22, 23, 24, 25, 26],
  [27, 28, 29, 30, 31, 32, 33, 34, 35],
  [36, 37, 38, 39, 40, 41, 42, 43, 44],
  [45, 46, 47, 48, 49, 50, 51, 52, 53],
  [54, 55, 56, 57, 58, 59, 60, 61, 62]
];

@Component
export struct PatrolMap {
  @Prop robot: number = DOCK;
  @Prop blocked: boolean = false;
  @Prop path: number[] = [];
  @Prop route: number[] = [];
  @Prop visited: number = 0;
  @Prop editing: boolean = false;
  onPoint: (cell: number) => void = () => {};

  private tileColor(cell: number): string {
    if (cell === this.robot) return GREEN;
    if (cell === GATE && this.blocked) return AMBER_BG;
    if (cell === DOCK) return '#D8E9EB';
    if (isShelf(cell)) return '#BCC9BD';
    const index = this.route.indexOf(cell);
    if (index !== -1 && index < this.visited) return '#C6E0CB';
    if (index !== -1 || this.path.includes(cell)) return SAGE;
    return '#F3F6F0';
  }

  private tileLabel(cell: number): string {
    if (cell === this.robot) return 'R';
    if (cell === GATE && this.blocked) return '×';
    if (cell === DOCK) return '桩';
    return checkpointAt(cell)?.code ?? (this.path.includes(cell) ? '·' : '');
  }

  private tileAccess(cell: number): string {
    if (cell === this.robot && !this.editing) return '机器人位置，网格 ' + (cell + 1);
    if (cell === DOCK) return '充电桩';
    if (cell === GATE) return this.blocked ? '西侧通道已堵塞' : '西侧通道可通行';
    const point = checkpointAt(cell);
    if (point) {
      return point.name + (this.route.includes(cell) ? '，已加入路线' : '，未加入路线');
    }
    return '';
  }

  @Builder
  private tile(cell: number) {
    Text(this.tileLabel(cell))
      .id('map-cell-' + cell)
      .layoutWeight(1)
      .height(27)
      .textAlign(TextAlign.Center)
      .fontSize(13)
      .fontWeight(FontWeight.Bold)
      .fontColor(cell === this.robot ? WHITE : (cell === GATE && this.blocked ? AMBER : GREEN))
      .borderRadius(5)
      .backgroundColor(this.tileColor(cell))
      .accessibilityText(this.tileAccess(cell))
      .accessibilityLevel(this.tileAccess(cell) === '' ? 'no' : 'yes')
      .onClick(() => {
        if (this.editing && checkpointAt(cell) !== undefined) this.onPoint(cell);
      })
  }

  build() {
    Column({ space: 4 }) {
      ForEach(MAP_ROWS, (row: number[]) => {
        Row({ space: 4 }) {
          ForEach(row, (cell: number) => {
            this.tile(cell)
          }, (cell: number) => cell.toString())
        }
        .width('100%')
      }, (row: number[]) => (row[0] / COLUMNS).toString())
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#E7EDE3')
    .borderRadius(12)
  }
}
