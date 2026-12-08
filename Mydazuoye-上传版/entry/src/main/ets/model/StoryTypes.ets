export interface StoryChoice {
  id: string;
  text: string;
  detail: string;
  next: string;
  minutes: number;
  trust: number;
  courage: number;
  clues: string[];
  flags: string[];
  requires: string[];
  minTrust: number;
  maxMinutes: number;
  minCourage: number;
}

export interface Hotspot {
  id: string;
  name: string;
  description: string;
  clue: string;
  minutes: number;
  x: number;
  y: number;
}

export interface StoryNode {
  id: string;
  chapter: number;
  title: string;
  location: string;
  scene: string;
  narrator: string;
  paragraphs: string[];
  dialogue: string;
  speaker: string;
  choices: StoryChoice[];
  hotspots: Hotspot[];
  puzzle: string;
  ending: string;
}

export interface Clue {
  id: string;
  title: string;
  category: string;
  icon: string;
  source: string;
  description: string;
  inference: string;
}

export interface Chapter {
  number: string;
  name: string;
  subtitle: string;
  scene: string;
}

export interface Character {
  id: string;
  name: string;
  role: string;
  initial: string;
  color: string;
  quote: string;
  description: string;
  appears: string[];
}

export interface Ending {
  id: string;
  name: string;
  subtitle: string;
  kind: string;
  condition: string;
}

export interface ChoiceRecord {
  node: string;
  title: string;
  choice: string;
  text: string;
  minute: number;
}

export interface StorySnapshot {
  version: number;
  started: boolean;
  nodeId: string;
  minutes: number;
  trust: number;
  courage: number;
  clues: string[];
  flags: string[];
  visited: string[];
  inspected: string[];
  history: ChoiceRecord[];
  puzzleAttempts: number;
}

export interface SaveSlot {
  index: number;
  savedAt: number;
  state: StorySnapshot;
}

export interface StoryBook {
  version: number;
  current: StorySnapshot;
  slots: SaveSlot[];
  endings: string[];
  fontSize: number;
  hints: boolean;
}

export interface ActionResult {
  ok: boolean;
  message: string;
}
