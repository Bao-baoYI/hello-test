import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { decodeSnapshot, PatrolSnapshot } from '../model/PatrolEngine';

const SNAPSHOT_KEY: string = 'patrol_state_v1';

export interface LoadResult {
  snapshot?: PatrolSnapshot;
  message: string;
}

export class PatrolStorage {
  private store: preferences.Preferences;
  private pending: string = '';
  private writing: boolean = false;

  constructor(context: common.UIAbilityContext) {
    this.store = preferences.getPreferencesSync(context, { name: 'library_patrol' });
  }

  load(): LoadResult {
    const raw = this.store.getSync(SNAPSHOT_KEY, '') as string;
    if (raw === '') return { message: '' };
    const snapshot = decodeSnapshot(raw);
    if (snapshot === undefined) return { message: '历史存档无法读取，已打开默认场景。' };
    return { snapshot: snapshot, message: '' };
  }

  async save(snapshot: PatrolSnapshot): Promise<void> {
    this.pending = JSON.stringify(snapshot);
    if (this.writing) return;
    this.writing = true;
    try {
      while (this.pending.length > 0) {
        const value = this.pending;
        this.pending = '';
        this.store.putSync(SNAPSHOT_KEY, value);
        await this.store.flush();
      }
    } finally {
      this.writing = false;
    }
  }
}
