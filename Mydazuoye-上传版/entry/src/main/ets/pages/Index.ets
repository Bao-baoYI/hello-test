import { common } from '@kit.AbilityKit';
import { StoryStorage } from '../data/StoryStorage';
import { CHAPTERS, findClue, findEnding } from '../model/StoryData';
import { cloneSnapshot, makeSlot, newBook, StoryEngine, storyTime } from '../model/StoryEngine';
import { Chapter, Hotspot, SaveSlot, StoryBook, StoryChoice, StoryNode, StorySnapshot } from '../model/StoryTypes';
import { CARD, GREEN, INK, LINE, MUTED, PAPER, sceneResource, StoryIcon } from '../components/StoryVisuals';
import { StoryLibrary } from '../components/StoryLibrary';

@Entry
@Component
struct Index {
  private engine: StoryEngine = new StoryEngine();
  private book: StoryBook = newBook();
  private storage?: StoryStorage;
  private readerScroller: Scroller = new Scroller();
  private pageScroller: Scroller = new Scroller();
  @State private state: StorySnapshot = this.engine.snapshot();
  @State private node: StoryNode = this.engine.current();
  @State private tab: number = 0;
  @State private reading: boolean = false;
  @State private slots: SaveSlot[] = [];
  @State private unlocked: string[] = [];
  @State private fontSize: number = 18;
  @State private hints: boolean = true;
  @State private saveLabel: string = '本地存档';
  @State private storageError: string = '';
  @State private answer: string = '';
  @State private signal: string = '';
  @State private puzzleFeedback: string = '';
  @State private sheetOpen: boolean = false;
  @State private selectedClue: string = 'letter';
  @State private archiveTab: string = '存档';

  aboutToAppear(): void {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.storage = new StoryStorage(context);
      const result = this.storage.load();
      this.book = result.book;
      this.storageError = result.message;
      this.engine = new StoryEngine(this.book.current);
      this.slots = this.book.slots.slice(); this.unlocked = this.book.endings.slice();
      this.fontSize = this.book.fontSize; this.hints = this.book.hints;
      this.saveLabel = this.book.current.started ? '进度已恢复' : '本地存档已就绪';
    } catch {
      this.saveLabel = '暂无法保存';
      this.storageError = '当前环境未提供设备存储，可先体验剧情。请在模拟器或真机上验证关闭后的恢复。';
    }
    this.refresh(false);
  }

  onPageHide(): void { this.persist(); }
  aboutToDisappear(): void { this.persist(); }
  onBackPress(): boolean {
    if (this.sheetOpen) { this.sheetOpen = false; return true; }
    if (this.reading) { this.reading = false; return true; }
    if (this.tab !== 0) { this.tab = 0; return true; }
    return false;
  }

  private notify(message: string): void {
    if (message) this.getUIContext().getPromptAction().showToast({ message, duration: 3500, bottom: 90 });
  }

  private persist(): Promise<boolean> {
    if (!this.storage) return Promise.resolve(false);
    this.book.current = this.engine.snapshot(); this.book.slots = this.slots.slice();
    this.book.endings = this.unlocked.slice(); this.book.fontSize = this.fontSize; this.book.hints = this.hints;
    this.saveLabel = '正在保存…';
    return this.storage.save(this.book).then(() => {
      this.saveLabel = '进度已保存'; this.storageError = ''; return true;
    }).catch(() => {
      this.saveLabel = '保存失败'; this.storageError = '本次进度未能写入设备，请检查存储空间后重试。'; return false;
    });
  }

  private refresh(save: boolean = true): void {
    this.state = this.engine.snapshot(); this.node = this.engine.current();
    if (this.node.ending && !this.unlocked.includes(this.node.ending)) this.unlocked = this.unlocked.concat(this.node.ending);
    if (save) this.persist();
  }

  private start(): void {
    if (!this.state.started) { this.engine.begin(); this.refresh(); }
    this.reading = true; this.readerScroller.scrollEdge(Edge.Top);
  }

  private restart(): void {
    this.getUIContext().showAlertDialog({ title: '重新走进雾港',
      message: '当前自动进度会从序章重新开始，手动书签与已解锁结局会保留。可以先到档案保存这一刻。',
      primaryButton: { value: '留在这里', action: () => {} },
      secondaryButton: { value: '开启新旅程', action: () => {
        this.engine.begin(); this.refresh(); this.reading = true; this.tab = 0;
        this.answer = ''; this.signal = ''; this.puzzleFeedback = ''; this.readerScroller.scrollEdge(Edge.Top);
      } }
    });
  }

  private choose(option: StoryChoice): void {
    const previousTrust = this.state.trust;
    const result = this.engine.choose(option.id); this.refresh();
    if (result.ok) {
      this.answer = ''; this.signal = ''; this.puzzleFeedback = ''; this.readerScroller.scrollEdge(Edge.Top);
      if (!result.message && this.hints && previousTrust !== this.state.trust) this.notify(this.state.trust > previousTrust ? '林澈更愿意信任你了' : '林澈记住了你的选择');
    }
    this.notify(result.message);
  }

  private openClue(id: string): void {
    if (this.state.clues.includes(id)) { this.selectedClue = id; this.sheetOpen = true; }
    else this.notify('这件线索还藏在故事里，继续探索吧。');
  }

  private investigate(point: Hotspot): void {
    const result = this.engine.inspect(point.id); this.refresh();
    if (result.ok && !this.node.ending) this.openClue(point.clue);
    this.notify(result.message);
  }

  private solve(): void {
    const result = this.engine.solve(this.node.puzzle === 'date' ? this.answer : this.signal);
    this.refresh(); this.puzzleFeedback = result.message;
    if (result.ok) {
      this.answer = ''; this.signal = ''; this.puzzleFeedback = ''; this.readerScroller.scrollEdge(Edge.Top); this.notify(result.message);
    }
  }

  private async saveSlot(index: number): Promise<void> {
    if (!this.state.started) { this.notify('先开启旅程，再把这一刻存下来。'); return; }
    if (!this.storage) { this.notify('当前预览环境没有设备存储，请使用模拟器或真机。'); return; }
    const slot = makeSlot(index, this.state, Date.now()); if (!slot) return;
    const previous = this.slots.slice();
    this.slots = this.slots.filter((item) => item.index !== index).concat(slot);
    if (await this.persist()) this.notify('已保存到书签 ' + index);
    else { this.slots = previous; this.notify('保存失败，旧书签已保留。'); }
  }

  private requestSave(index: number): void {
    if (this.slots.some((slot) => slot.index === index)) {
      this.getUIContext().showAlertDialog({ title: '覆盖书签 ' + index + '？', message: '将用当前剧情替换这个位置的旧存档。',
        primaryButton: { value: '取消', action: () => {} },
        secondaryButton: { value: '保存这一刻', action: () => { this.saveSlot(index); } } });
    } else this.saveSlot(index);
  }

  private restore(slot: SaveSlot): void {
    this.getUIContext().showAlertDialog({ title: '回到这个选择之前',
      message: '将读取书签 ' + slot.index + '。当前自动进度会被替换，其他手动书签和已解锁结局会保留。',
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '读取书签', action: () => {
        this.engine = new StoryEngine(cloneSnapshot(slot.state)); this.refresh(); this.tab = 0; this.reading = true;
        this.answer = ''; this.signal = ''; this.puzzleFeedback = ''; this.readerScroller.scrollEdge(Edge.Top);
        this.notify('已回到「' + this.node.title + '」');
      } }
    });
  }

  private progress(): number { return this.state.started ? (this.node.ending ? 100 : Math.round(this.node.chapter / 6 * 100)) : 0; }

  @Builder
  private primaryButton(label: string, action: () => void, icon: string = 'arrow') {
    Button({ type: ButtonType.Normal }) {
      Row({ space: 10 }) {
        Text(label).fontSize(15).fontWeight(FontWeight.Medium).fontColor('#FFFBEF')
        Blank()
        StoryIcon({ name: icon, iconSize: 20, color: '#FFFBEF' })
      }.width('100%')
    }.height(52).width('100%').padding({ left: 19, right: 19 }).backgroundColor(GREEN).borderRadius(9).onClick(action)
  }

  @Builder
  private brandHeader() {
    Row({ space: 8 }) {
      StoryIcon({ name: 'light', iconSize: 25 })
      Text('雾港来信').fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).letterSpacing(2)
      Blank()
      Circle().width(5).height(5).fill('#7B9774')
      Text(this.saveLabel).fontSize(10).fontColor(MUTED)
    }.height(58).width('100%').padding({ left: 22, right: 22 })
  }

  @Builder
  private cover() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image(sceneResource('cover')).width('100%').height(338).objectFit(ImageFit.Cover).draggable(false)
      Column({ space: 14 }) {
        Row({ space: 7 }) {
          Text('原创互动悬疑').fontSize(10).fontColor('#E4DBC2').letterSpacing(2)
          Text('VOL. 01').fontSize(9).fontColor('#A6B9AD')
        }
        Column({ space: 5 }) {
          Text('雾港').fontSize(40).fontFamily('serif').fontWeight(FontWeight.Bold).letterSpacing(7).fontColor('#F7EED2')
          Text('来信').fontSize(40).fontFamily('serif').fontWeight(FontWeight.Bold).letterSpacing(7).fontColor('#F7EED2')
        }.alignItems(HorizontalAlign.Start)
        Text('一封迟到七年的信，\n一个等你改写的结局。').fontSize(12).fontColor('#D4DDCD').lineHeight(22)
        Blank()
        Row({ space: 8 }) {
          Text('悬疑').fontSize(10).fontColor('#E4DBC2')
          Circle().width(3).height(3).fill('#8CA69C')
          Text('解谜').fontSize(10).fontColor('#E4DBC2')
          Circle().width(3).height(3).fill('#8CA69C')
          Text('多重结局').fontSize(10).fontColor('#E4DBC2')
          Blank()
          StoryIcon({ name: 'letter', iconSize: 19, color: '#E4DBC2' })
        }.width('100%')
      }.width('100%').height(338).padding(25).alignItems(HorizontalAlign.Start)
    }.width('100%').height(338).borderRadius(14).clip(true)
  }

  @Builder
  private home() {
    Column({ space: 21 }) {
      Row() {
        Column({ space: 5 }) {
          Text('每一个选择，都有回声。').fontSize(22).fontWeight(FontWeight.Bold).fontColor(INK)
          Text('在故事里，遇见另一个可能。').fontSize(12).fontColor(MUTED)
        }.alignItems(HorizontalAlign.Start)
        Blank()
      }.width('100%').margin({ top: 7 })
      this.cover()
      Column({ space: 14 }) {
        Row() {
          Column({ space: 5 }) {
            Text(this.state.started ? (this.node.ending ? '这一程，已经抵达' : '故事在这里等你') : '你的第一封来信')
              .fontSize(17).fontWeight(FontWeight.Medium).fontColor(INK)
            Text(this.state.started ? '第 ' + CHAPTERS[this.node.chapter].number + ' 章 · ' + this.node.title : '六个章节 · 五种结局 · 由你决定')
              .fontSize(11).fontColor(MUTED)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          if (this.state.started) { Text(this.progress() + '%').fontColor(GREEN).fontSize(21).fontWeight(FontWeight.Bold) }
          else { StoryIcon({ name: 'letter', iconSize: 27, color: '#9B997D' }) }
        }.width('100%')
        if (this.state.started) {
          Progress({ value: this.progress(), total: 100, type: ProgressType.Linear }).color('#73917B').backgroundColor('#E6E8DC').height(3).width('100%')
        }
        this.primaryButton(this.state.started ? (this.node.ending ? '重温这段结局' : '继续我的旅程') : '拆开来信，进入雾港', () => { this.start(); })
        Row({ space: 5 }) {
          StoryIcon({ name: 'archive', iconSize: 12, color: MUTED })
          Text('选择后自动保存，随时离开，随时回来。').fontSize(10).fontColor(MUTED)
        }
      }.width('100%').padding(18).backgroundColor(CARD).borderRadius(12).border({ color: LINE, width: 1 })
      Row() {
        Text('故事目录').fontSize(19).fontWeight(FontWeight.Bold).fontColor(INK)
        Blank()
        Text('六封信，一夜潮汐').fontSize(10).fontColor(MUTED)
      }.width('100%').margin({ top: 5 })
      Column() {
        ForEach(CHAPTERS, (chapter: Chapter, index: number) => {
          Row({ space: 13 }) {
            Stack() {
              Image(sceneResource(chapter.scene)).width(56).height(64).objectFit(ImageFit.Cover).borderRadius(5)
              if (!this.state.started || this.node.chapter < index) {
                Column() { StoryIcon({ name: 'lock', iconSize: 17, color: '#EAE8D2' }) }
                  .width(56).height(64).backgroundColor('#6623383C').borderRadius(5)
              }
            }
            Column({ space: 6 }) {
              Row({ space: 7 }) {
                Text(chapter.number).fontSize(10).fontColor('#9C967D')
                Text(chapter.name).fontSize(14).fontWeight(FontWeight.Medium).fontColor(INK)
              }
              Text(chapter.subtitle).fontSize(10).fontColor(MUTED).maxLines(2).lineHeight(17)
              if (this.state.started && this.node.chapter === index) { Text('正在经历').fontSize(9).fontColor('#74876B') }
            }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            if (this.state.started && this.node.chapter > index) { StoryIcon({ name: 'check', iconSize: 17, color: '#7D947B' }) }
          }.width('100%').padding({ top: 13, bottom: 13 })
            .border({ width: { bottom: index === CHAPTERS.length - 1 ? 0 : 1 }, color: LINE })
        }, (chapter: Chapter) => chapter.number)
      }.width('100%')
      Row({ space: 8 }) {
        StoryIcon({ name: 'star', iconSize: 16, color: '#A4966A' })
        Text('不必一次找到所有答案，故事值得再走一遍。').fontSize(11).fontColor(MUTED)
      }.padding({ top: 4, bottom: 15 })
    }.width('100%').padding({ left: 22, right: 22, bottom: 20 })
  }

  @Builder
  private readerHeader() {
    Row({ space: 12 }) {
      Button({ type: ButtonType.Circle }) { StoryIcon({ name: 'back', iconSize: 22 }) }
        .width(36).height(36).backgroundColor('#ECEEE3').accessibilityText('返回旅程首页')
        .onClick(() => { this.reading = false; this.tab = 0; })
      Column({ space: 3 }) {
        Text('雾港来信').fontSize(14).fontWeight(FontWeight.Bold).fontColor(INK).letterSpacing(1)
        Text('第 ' + CHAPTERS[this.node.chapter].number + ' 章 · ' + CHAPTERS[this.node.chapter].name).fontSize(10).fontColor(MUTED)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Button({ type: ButtonType.Circle }) { StoryIcon({ name: 'archive', iconSize: 19 }) }
        .width(36).height(36).backgroundColor('#ECEEE3').accessibilityText('打开存档')
        .onClick(() => { this.reading = false; this.tab = 3; this.archiveTab = '存档'; })
    }.width('100%').height(66).padding({ left: 18, right: 20 })
  }

  @Builder
  private readerScene() {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image(sceneResource(this.node.scene)).width('100%').height(208).objectFit(ImageFit.Cover).draggable(false)
      Column({ space: 5 }) {
        Row({ space: 5 }) {
          StoryIcon({ name: 'pin', iconSize: 12, color: '#E3E2C9' })
          Text(this.node.location).fontSize(10).fontColor('#E3E2C9')
        }
        Text(this.node.title).fontSize(24).fontFamily('serif').fontWeight(FontWeight.Bold).fontColor('#F8F1DA').letterSpacing(1)
      }.width('100%').padding({ left: 22, right: 22, top: 24, bottom: 20 })
        .linearGradient({ angle: 180, colors: [['#0020393D', 0], ['#ED19343A', 1]] })
      if (this.hints) {
        ForEach(this.node.hotspots, (point: Hotspot) => {
          Button({ type: ButtonType.Circle }) {
            StoryIcon({ name: this.state.inspected.includes(point.id) ? 'check' : 'clue', iconSize: 16, color: '#F5E7BE' })
          }.width(32).height(32).backgroundColor('#BB35574F').border({ color: '#A9C5B496', width: 1 })
            .position({ x: point.x + '%', y: point.y + '%' }).accessibilityText('调查' + point.name)
            .onClick(() => { this.investigate(point); })
        }, (point: Hotspot) => point.id)
      }
    }.width('100%').height(208)
  }

  @Builder
  private readerStats() {
    Row() {
      Row({ space: 5 }) {
        StoryIcon({ name: 'clock', iconSize: 13, color: this.state.minutes > 70 ? '#A56243' : MUTED })
        Text(storyTime(this.state.minutes)).fontSize(11).fontColor(this.state.minutes > 70 ? '#A56243' : MUTED)
      }
      Blank()
      Text('信任 ' + this.state.trust + '/5').fontSize(10).fontColor(MUTED)
      Blank()
      Text('勇气 ' + this.state.courage + '/5').fontSize(10).fontColor(MUTED)
      Blank()
      Row({ space: 4 }) {
        StoryIcon({ name: 'clue', iconSize: 12, color: MUTED })
        Text(this.state.clues.length + '/12').fontSize(10).fontColor(MUTED)
      }.onClick(() => { this.reading = false; this.tab = 1; })
    }.height(42).width('100%').padding({ left: 23, right: 23 }).backgroundColor('#EEEFE3')
  }

  @Builder
  private puzzle() {
    Column({ space: 14 }) {
      Row({ space: 7 }) {
        StoryIcon({ name: this.node.puzzle === 'date' ? 'lock' : 'voice', iconSize: 18 })
        Text(this.node.puzzle === 'date' ? '打开四位数密码盒' : '发送三段联络呼号').fontSize(15).fontWeight(FontWeight.Medium).fontColor(INK)
      }.width('100%')
      if (this.node.puzzle === 'date') {
        TextInput({ text: this.answer, placeholder: '输入四位数字' }).id('puzzle-code').type(InputType.Number)
          .maxLength(4).height(56).fontSize(26).fontColor(GREEN).textAlign(TextAlign.Center)
          .backgroundColor('#E8EBDF').borderRadius(8).onChange((text: string) => { this.answer = text; this.puzzleFeedback = ''; })
      } else {
        Text(this.signal.length === 0 ? '○     ○     ○' : this.signal.split('').map((s: string) => s === '-' ? '—' : '●').join('     '))
          .fontSize(29).fontColor(GREEN).height(45).width('100%').textAlign(TextAlign.Center)
        Row({ space: 9 }) {
          Button('— 长音', { type: ButtonType.Normal }).layoutWeight(1).height(43).borderRadius(7).fontColor(GREEN).backgroundColor('#E4E9DA')
            .enabled(this.signal.length < 3).onClick(() => { this.signal += '-'; this.puzzleFeedback = ''; })
          Button('· 短音', { type: ButtonType.Normal }).layoutWeight(1).height(43).borderRadius(7).fontColor(GREEN).backgroundColor('#E4E9DA')
            .enabled(this.signal.length < 3).onClick(() => { this.signal += '.'; this.puzzleFeedback = ''; })
          Button('重输', { type: ButtonType.Normal }).height(43).borderRadius(7).fontSize(12).fontColor(MUTED).backgroundColor('#EFEFE5')
            .onClick(() => { this.signal = ''; })
        }.width('100%')
      }
      this.primaryButton(this.node.puzzle === 'date' ? '转动密码锁' : '接通频道', () => { this.solve(); }, 'check')
      if (this.puzzleFeedback) { Text(this.puzzleFeedback).fontSize(12).fontColor('#9B6047').lineHeight(21) }
      if (this.hints || this.state.puzzleAttempts >= 3) {
        Text(this.node.puzzle === 'date' ? (this.state.puzzleAttempts >= 3 ? '提示：船票日期为 03 月 17 日，密码是 0317。' : '提示：去线索簿翻看旧船票，也可以选择下方的其他办法。') : '提示：呼号 K 是“长、短、长”，依次按键后接通。')
          .fontSize(11).fontColor(MUTED).lineHeight(20)
      }
    }.padding(18).width('100%').backgroundColor('#EBEFE3').borderRadius(11).margin({ top: 6, bottom: 20 })
  }

  @Builder
  private choiceCard(option: StoryChoice, index: number) {
    Column({ space: 8 }) {
      Row({ space: 11 }) {
        Text(String.fromCharCode(65 + index)).fontSize(12).fontWeight(FontWeight.Medium).fontColor(GREEN)
          .width(27).height(27).textAlign(TextAlign.Center).backgroundColor('#E8EDDF').borderRadius(7)
        Text(option.text).fontSize(15).fontWeight(FontWeight.Medium).fontColor(INK).layoutWeight(1).lineHeight(24)
        StoryIcon({ name: this.engine.lockReason(option) ? 'lock' : 'arrow', iconSize: 17, color: '#8E9A84' })
      }.width('100%')
      Text(this.engine.lockReason(option) || option.detail).fontSize(11).fontColor(MUTED).lineHeight(19).width('100%')
      if (this.hints && !this.engine.lockReason(option)) {
        Row({ space: 12 }) {
          Text(option.minutes === 0 ? '即时选择' : '用时 ' + option.minutes + ' 分钟').fontSize(9).fontColor('#8E9584')
          if (option.trust !== 0) { Text('信任 ' + (option.trust > 0 ? '+' : '') + option.trust).fontSize(9).fontColor('#82916E') }
          if (option.courage > 0) { Text('勇气 +' + option.courage).fontSize(9).fontColor('#A19368') }
        }.width('100%')
      }
    }.width('100%').padding(16).margin({ bottom: 11 }).backgroundColor(CARD).borderRadius(10)
      .border({ width: 1, color: LINE }).opacity(this.engine.lockReason(option) ? 0.55 : 1)
      .accessibilityText(option.text + '。' + (this.engine.lockReason(option) || option.detail)).onClick(() => { this.choose(option); })
  }

  @Builder
  private endingSummary() {
    Column({ space: 15 }) {
      Row({ space: 8 }) {
        StoryIcon({ name: 'star', iconSize: 20, color: '#A18751' })
        Text('已解锁 · ' + (findEnding(this.node.ending)?.kind ?? '故事结局')).fontSize(13).fontColor('#8A784B')
      }
      Text(findEnding(this.node.ending)?.subtitle ?? '').fontSize(14).fontColor(INK).lineHeight(25).textAlign(TextAlign.Center)
      Row({ space: 26 }) {
        Column({ space: 4 }) {
          Text(this.state.clues.length + '/12').fontSize(22).fontColor(GREEN)
          Text('发现线索').fontSize(10).fontColor(MUTED)
        }
        Column({ space: 4 }) {
          Text(this.state.history.filter((r) => !r.choice.startsWith('inspect')).length + '').fontSize(22).fontColor(GREEN)
          Text('做出选择').fontSize(10).fontColor(MUTED)
        }
        Column({ space: 4 }) {
          Text(this.unlocked.length + '/5').fontSize(22).fontColor(GREEN)
          Text('解锁结局').fontSize(10).fontColor(MUTED)
        }
      }.margin({ top: 4, bottom: 5 })
      this.primaryButton('看看我走过的路', () => { this.reading = false; this.tab = 3; this.archiveTab = '足迹'; }, 'journey')
      Button('再走一次，发现另一种可能', { type: ButtonType.Normal }).fontSize(12).fontColor(GREEN).height(38).width('100%')
        .backgroundColor(Color.Transparent).onClick(() => { this.restart(); })
    }.width('100%').padding(20).backgroundColor('#E9EDDF').borderRadius(12).margin({ top: 18 })
  }

  @Builder
  private reader() {
    Column() {
      this.readerHeader()
      Scroll(this.readerScroller) {
        Column() {
          this.readerScene()
          this.readerStats()
          Column({ space: 21 }) {
            Row() {
              Text(this.node.ending ? '终章' : this.node.narrator).fontSize(10).fontColor('#8D937F').letterSpacing(1)
              Blank()
              Text(this.node.ending ? 'THE END' : 'CHAPTER ' + CHAPTERS[this.node.chapter].number).fontSize(9).fontColor('#A6A58E').letterSpacing(1)
            }.width('100%')
            ForEach(this.node.paragraphs, (paragraph: string) => {
              Text(paragraph).fontSize(this.fontSize).fontColor('#39483E').lineHeight(this.fontSize * 1.85).width('100%').letterSpacing(0.6)
            }, (paragraph: string) => paragraph)
            if (this.node.dialogue) {
              Column({ space: 10 }) {
                Text('“').fontSize(38).fontFamily('serif').fontColor('#B7B599').height(29)
                Text(this.node.dialogue).fontSize(this.fontSize - 1).fontColor('#52705A').lineHeight(30).fontFamily('serif')
                Text('— ' + this.node.speaker).fontSize(11).fontColor(MUTED).width('100%').textAlign(TextAlign.End)
              }.width('100%').padding({ left: 13, right: 13, bottom: 10 })
            }
          }.padding({ left: 25, right: 25, top: 24, bottom: 22 }).width('100%').alignItems(HorizontalAlign.Start)
          if (!this.node.ending) {
            Column() {
              if (this.node.hotspots.length > 0) {
                Column({ space: 10 }) {
                  Text('留意身边的细节').fontSize(11).fontColor(MUTED).width('100%')
                  ForEach(this.node.hotspots, (point: Hotspot) => {
                    Row({ space: 9 }) {
                      StoryIcon({ name: this.state.inspected.includes(point.id) ? 'check' : 'clue', iconSize: 17, color: GREEN })
                      Text(point.name).fontSize(13).fontColor(GREEN)
                      Blank()
                      Text(this.state.inspected.includes(point.id) ? '已调查' : '调查 · ' + point.minutes + ' 分钟').fontSize(10).fontColor(MUTED)
                    }.width('100%').padding(13).backgroundColor('#E8ECDF').borderRadius(8).onClick(() => { this.investigate(point); })
                  }, (point: Hotspot) => point.id)
                }.margin({ bottom: 22 })
              }
              if (this.node.puzzle) { this.puzzle() }
              Row({ space: 9 }) {
                Divider().layoutWeight(1).color(LINE)
                Text('你的选择').fontSize(11).fontColor(MUTED).letterSpacing(2)
                Divider().layoutWeight(1).color(LINE)
              }.width('100%').margin({ bottom: 17 })
              ForEach(this.node.choices, (option: StoryChoice, index: number) => { this.choiceCard(option, index) }, (option: StoryChoice) => option.id)
              Row({ space: 5 }) {
                StoryIcon({ name: 'archive', iconSize: 11, color: MUTED })
                Text(this.saveLabel + ' · 选择会改变故事的走向').fontSize(9).fontColor(MUTED)
              }.padding({ top: 10, bottom: 26 })
            }.width('100%').padding({ left: 22, right: 22 })
          } else {
            Column() { this.endingSummary() }.width('100%').padding({ left: 22, right: 22, bottom: 30 })
          }
        }.width('100%')
      }.layoutWeight(1).width('100%').scrollBar(BarState.Off).edgeEffect(EdgeEffect.Spring)
    }.width('100%').height('100%')
  }

  @Builder
  private detailSheet() {
    Scroll() {
      Column({ space: 19 }) {
        Row({ space: 13 }) {
          Column() { StoryIcon({ name: findClue(this.selectedClue)?.icon ?? 'letter', iconSize: 34 }) }
            .width(66).height(74).backgroundColor('#E8EDDF').borderRadius(10)
          Column({ space: 8 }) {
            Text(findClue(this.selectedClue)?.category ?? '线索').fontSize(11).fontColor(MUTED)
            Text(findClue(this.selectedClue)?.title ?? '').fontSize(22).fontWeight(FontWeight.Bold).fontColor(INK)
          }.alignItems(HorizontalAlign.Start)
        }.width('100%').margin({ top: 12 })
        Text(findClue(this.selectedClue)?.source ?? '').fontSize(11).fontColor(MUTED).width('100%')
        Divider().color(LINE)
        Text(findClue(this.selectedClue)?.description ?? '').fontSize(17).fontColor(INK).lineHeight(32).width('100%')
        if (this.hints) {
          Column({ space: 8 }) {
            Text('江舟的推想').fontSize(11).fontColor('#8D9679')
            Text(findClue(this.selectedClue)?.inference ?? '').fontSize(14).fontColor('#597158').lineHeight(26)
          }.width('100%').alignItems(HorizontalAlign.Start)
        }
        this.primaryButton('收好线索，继续探索', () => { this.sheetOpen = false; }, 'check')
      }.width('100%').padding({ left: 25, right: 25, top: 15, bottom: 35 }).alignItems(HorizontalAlign.Start)
    }.width('100%').scrollBar(BarState.Off)
  }

  @Builder
  private navItem(index: number, label: string, icon: string) {
    Column({ space: 5 }) {
      StoryIcon({ name: icon, iconSize: 21, color: this.tab === index ? GREEN : '#9BA38F' })
      Text(label).fontSize(10).fontColor(this.tab === index ? GREEN : '#9BA38F')
      Circle().width(3).height(3).fill(this.tab === index ? '#819574' : Color.Transparent)
    }.layoutWeight(1).height(62).justifyContent(FlexAlign.Center).onClick(() => {
      this.tab = index; this.pageScroller.scrollEdge(Edge.Top);
    }).accessibilityText(label).id('nav-' + icon)
  }

  build() {
    Column() {
      if (this.reading) { this.reader() }
      else {
        this.brandHeader()
        Scroll(this.pageScroller) {
          Column() {
            if (this.tab === 0) { this.home() }
            else {
              StoryLibrary({ page: this.tab, state: this.state, slots: this.slots, unlocked: this.unlocked,
                saveLabel: this.saveLabel, storageError: this.storageError, archiveTab: $archiveTab,
                fontSize: $fontSize, hints: $hints,
                onClue: (id: string) => { this.openClue(id); }, onContinue: () => { this.start(); },
                onSave: (index: number) => { this.requestSave(index); }, onRestore: (slot: SaveSlot) => { this.restore(slot); },
                onRestart: () => { this.restart(); }, onSettings: () => { this.persist(); } })
            }
          }.width('100%').constraintSize({ maxWidth: 600 })
        }.layoutWeight(1).width('100%').scrollBar(BarState.Off).edgeEffect(EdgeEffect.Spring)
        Row() {
          this.navItem(0, '旅程', 'journey')
          this.navItem(1, '线索', 'clue')
          this.navItem(2, '人物', 'people')
          this.navItem(3, '档案', 'archive')
        }.width('100%').backgroundColor(PAPER).border({ width: { top: 1 }, color: LINE })
      }
    }.width('100%').height('100%').backgroundColor(PAPER)
      .bindSheet($$this.sheetOpen, this.detailSheet(), { height: '72%', backgroundColor: PAPER, showClose: true })
  }
}
