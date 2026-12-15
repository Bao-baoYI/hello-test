import { CLUES, ENDINGS, findClue, findNode, STORY } from './StoryData';
import { ActionResult, ChoiceRecord, Hotspot, SaveSlot, StoryBook, StoryChoice, StoryNode, StorySnapshot } from './StoryTypes';

export const TIDE_LIMIT: number = 90;
const FLAGS: string[] = ['backup', 'forcedBox', 'archiveSolved', 'radioReady', 'helpedLin'];
const INSPECTIONS: string[] = ['bag', 'notice', 'books', 'chalk', 'desk'];

export function newSnapshot(): StorySnapshot {
  return { version: 1, started: false, nodeId: 'letter', minutes: 0, trust: 1, courage: 1,
    clues: [], flags: [], visited: [], inspected: [], history: [], puzzleAttempts: 0 };
}

export function cloneSnapshot(value: StorySnapshot): StorySnapshot {
  return { version: value.version, started: value.started, nodeId: value.nodeId, minutes: value.minutes,
    trust: value.trust, courage: value.courage, clues: value.clues.slice(), flags: value.flags.slice(),
    visited: value.visited.slice(), inspected: value.inspected.slice(),
    history: value.history.map((record: ChoiceRecord): ChoiceRecord => ({ node: record.node, title: record.title,
      choice: record.choice, text: record.text, minute: record.minute })), puzzleAttempts: value.puzzleAttempts };
}

export function newBook(): StoryBook {
  return { version: 1, current: newSnapshot(), slots: [], endings: [], fontSize: 18, hints: true };
}

function validNumber(value: number, min: number, max: number): boolean {
  return typeof value === 'number' && Number.isFinite(value) && Math.floor(value) === value && value >= min && value <= max;
}

function validStrings(values: string[], allowed: string[], limit: number): boolean {
  if (!Array.isArray(values) || values.length > limit) return false;
  return values.every((value: string, index: number) => typeof value === 'string' && allowed.includes(value) && values.indexOf(value) === index);
}

export function validSnapshot(value: StorySnapshot): boolean {
  if (!value || value.version !== 1 || typeof value.started !== 'boolean' ||
    !STORY.some((n: StoryNode) => n.id === value.nodeId) ||
    !validNumber(value.minutes, 0, 200) || !validNumber(value.trust, 0, 5) ||
    !validNumber(value.courage, 0, 5) || !validNumber(value.puzzleAttempts, 0, 100)) return false;
  if (!validStrings(value.clues, CLUES.map((c) => c.id), CLUES.length) ||
    !validStrings(value.flags, FLAGS, FLAGS.length) || !validStrings(value.visited, STORY.map((n) => n.id), STORY.length) ||
    !validStrings(value.inspected, INSPECTIONS, INSPECTIONS.length) || !Array.isArray(value.history) || value.history.length > 300) return false;
  if (value.started && (!value.visited.includes(value.nodeId) || !value.clues.includes('letter'))) return false;
  if (!value.started && (value.nodeId !== 'letter' || value.minutes !== 0 || value.history.length > 0 || value.clues.length > 0)) return false;
  return value.history.every((record: ChoiceRecord) => record && typeof record.node === 'string' &&
    STORY.some((n) => n.id === record.node) && typeof record.title === 'string' && record.title.length <= 80 &&
    typeof record.choice === 'string' && record.choice.length <= 80 && typeof record.text === 'string' &&
    record.text.length <= 200 && validNumber(record.minute, 0, 200));
}

export function decodeBook(raw: string): StoryBook | undefined {
  try {
    if (raw.length > 2000000) return undefined;
    const value = JSON.parse(raw) as StoryBook;
    if (!value || value.version !== 1 || !validSnapshot(value.current) ||
      !Array.isArray(value.slots) || value.slots.length > 3 ||
      !validStrings(value.endings, ENDINGS.map((e) => e.id), ENDINGS.length) ||
      ![16, 18, 20, 22].includes(value.fontSize) || typeof value.hints !== 'boolean') return undefined;
    const indexes: number[] = [];
    for (const slot of value.slots) {
      if (!slot || !validNumber(slot.index, 1, 3) || indexes.includes(slot.index) ||
        !validNumber(slot.savedAt, 1, 9007199254740991) || !validSnapshot(slot.state) || !slot.state.started) return undefined;
      indexes.push(slot.index);
    }
    return value;
  } catch {
    return undefined;
  }
}

export function storyTime(minutes: number): string {
  const total = 22 * 60 + 30 + minutes;
  const hour = Math.floor(total / 60) % 24;
  return (hour < 10 ? '0' : '') + hour + ':' + (total % 60 < 10 ? '0' : '') + (total % 60);
}

export class StoryEngine {
  private state: StorySnapshot;

  constructor(snapshot?: StorySnapshot) {
    this.state = snapshot && validSnapshot(snapshot) ? cloneSnapshot(snapshot) : newSnapshot();
  }

  snapshot(): StorySnapshot { return cloneSnapshot(this.state); }
  current(): StoryNode { return findNode(this.state.nodeId); }

  begin(): void {
    this.state = newSnapshot();
    this.state.started = true;
    this.state.visited = ['letter'];
    this.state.clues = ['letter'];
  }

  private addClues(ids: string[]): void {
    ids.forEach((id: string) => {
      if (findClue(id) && !this.state.clues.includes(id)) this.state.clues.push(id);
    });
  }

  private record(choice: string, text: string): void {
    this.state.history.push({ node: this.current().id, title: this.current().title,
      choice, text, minute: this.state.minutes });
    if (this.state.history.length > 300) this.state.history.shift();
  }

  private enter(id: string): void {
    this.state.nodeId = id;
    if (!this.state.visited.includes(id)) this.state.visited.push(id);
    this.state.puzzleAttempts = 0;
  }

  private checkTide(): boolean {
    if (this.state.minutes > TIDE_LIMIT && !this.current().ending) {
      this.enter('ending_tide');
      return true;
    }
    return false;
  }

  lockReason(choice: StoryChoice): string {
    const missing = choice.requires.filter((id: string) => !this.state.clues.includes(id));
    if (missing.length > 0) return '需要：' + missing.map((id) => findClue(id)?.title ?? id).join('、');
    if (this.state.trust < choice.minTrust) return '需要林澈信任 ≥ ' + choice.minTrust + '（当前 ' + this.state.trust + '）';
    if (this.state.courage < choice.minCourage) return '需要勇气 ≥ ' + choice.minCourage + '（当前 ' + this.state.courage + '）';
    if (choice.maxMinutes > 0 && this.state.minutes > choice.maxMinutes) return '已经错过午夜前的窗口';
    if ((choice.id === 'perfect' || choice.id === 'broadcast') && !this.state.flags.includes('radioReady')) return '先返回电台，发送呼号 K 接通频道';
    return '';
  }

  choose(id: string): ActionResult {
    if (!this.state.started || this.current().ending) return { ok: false, message: '本段旅程已结束，请从档案读档或开启新旅程。' };
    const option = this.current().choices.find((c: StoryChoice) => c.id === id);
    if (!option) return { ok: false, message: '当前场景没有这个选项。' };
    const reason = this.lockReason(option);
    if (reason) return { ok: false, message: reason };
    this.record(option.id, option.text);
    this.state.minutes += option.minutes;
    this.state.trust = Math.max(0, Math.min(5, this.state.trust + option.trust));
    this.state.courage = Math.max(0, Math.min(5, this.state.courage + option.courage));
    this.addClues(option.clues);
    option.flags.forEach((flag: string) => { if (!this.state.flags.includes(flag)) this.state.flags.push(flag); });
    if (this.checkTide()) return { ok: true, message: '午夜已过，涨潮改变了这段旅程的结局。' };
    this.enter(option.next);
    return { ok: true, message: '' };
  }

  inspect(id: string): ActionResult {
    if (!this.state.started || this.current().ending) return { ok: false, message: '请先进入旅程。' };
    const point = this.current().hotspots.find((p: Hotspot) => p.id === id);
    if (!point) return { ok: false, message: '这里没有可调查的目标。' };
    if (this.state.inspected.includes(id)) return { ok: false, message: '已经调查过了，可到线索簿重新查看。' };
    this.record('inspect-' + id, '调查：' + point.name);
    this.state.inspected.push(id);
    this.state.minutes += point.minutes;
    this.addClues([point.clue]);
    if (this.checkTide()) return { ok: true, message: '潮水漫过最后一段台阶。午夜已经到了。' };
    return { ok: true, message: point.description + '\n已收集「' + (findClue(point.clue)?.title ?? point.name) + '」 · 用时 ' + point.minutes + ' 分钟' };
  }

  solve(answer: string): ActionResult {
    const puzzle = this.current().puzzle;
    if (!this.state.started || !puzzle || this.current().ending) return { ok: false, message: '当前没有待解谜题。' };
    if (typeof answer !== 'string') return { ok: false, message: '请先输入答案。' };
    const cleaned = answer.trim();
    if ((puzzle === 'date' && !/^\d{4}$/.test(cleaned)) || (puzzle === 'signal' && !/^[.-]{3}$/.test(cleaned))) {
      return { ok: false, message: puzzle === 'date' ? '需要输入完整的四位数字。' : '请按顺序选择三段长音或短音。' };
    }
    const correct = puzzle === 'date' ? cleaned === '0317' : cleaned === '-.-';
    if (!correct) {
      this.state.puzzleAttempts = Math.min(100, this.state.puzzleAttempts + 1);
      this.state.minutes += 2;
      if (this.checkTide()) return { ok: true, message: '反复尝试耽误了时间，潮水已经抵达。' };
      return { ok: false, message: puzzle === 'date' ? '转盘没有弹开。船票上的日期，按“月月日日”排列。用时 +2 分钟。' : '只有沙沙的底噪。看看值班手记中的呼号 K。用时 +2 分钟。' };
    }
    this.record('solve-' + puzzle, puzzle === 'date' ? '解开密码盒 · 0317' : '发送呼号 K · 长短长');
    this.state.minutes += 2;
    const flag = puzzle === 'date' ? 'archiveSolved' : 'radioReady';
    if (!this.state.flags.includes(flag)) this.state.flags.push(flag);
    if (puzzle === 'date') this.addClues(['tape', 'ledger']);
    if (this.checkTide()) return { ok: true, message: '谜题解开了，但午夜的潮水先一步抵达。' };
    this.enter(puzzle === 'date' ? 'archive_open' : 'tower_room');
    return { ok: true, message: puzzle === 'date' ? '咔哒。密码正确，盒子里传来姐姐的声音。' : '频道已接通。远方传来回应：“这里是外海救援台。”' };
  }
}

/** 存档只保存值；读取时构造独立引擎，避免手动存档随当前进度变化。 */
export function makeSlot(index: number, snapshot: StorySnapshot, now: number): SaveSlot | undefined {
  if (!validNumber(index, 1, 3) || !validSnapshot(snapshot) || !snapshot.started || !validNumber(now, 1, 9007199254740991)) return undefined;
  return { index, savedAt: now, state: cloneSnapshot(snapshot) };
}
