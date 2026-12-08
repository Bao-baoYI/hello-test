import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { decodeBook, newBook } from '../model/StoryEngine';
import { StoryBook } from '../model/StoryTypes';

export interface BookLoadResult { book: StoryBook; message: string; }

export class StoryStorage {
  private store: preferences.Preferences;
  private queue: Promise<void> = Promise.resolve();

  constructor(context: common.UIAbilityContext) {
    this.store = preferences.getPreferencesSync(context, { name: 'fog_harbor_story_v1' });
  }

  load(): BookLoadResult {
    const raw = this.store.getSync('book', '') as string;
    if (raw === '') return { book: newBook(), message: '' };
    const book = decodeBook(raw);
    return book ? { book, message: '' } : { book: newBook(), message: '历史存档未通过校验，已安全打开新的故事。' };
  }

  save(book: StoryBook): Promise<void> {
    const payload = JSON.stringify(book);
    this.queue = this.queue.catch(() => {}).then(async () => {
      this.store.putSync('book', payload);
      await this.store.flush();
    });
    return this.queue;
  }
}
