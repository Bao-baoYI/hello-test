
import { CHAPTERS, CHARACTERS, CLUES, ENDINGS, findNode } from '../model/StoryData';
import { newSnapshot, storyTime } from '../model/StoryEngine';
import { Character, ChoiceRecord, Clue, Ending, SaveSlot, StorySnapshot } from '../model/StoryTypes';
import { CARD, GREEN, INK, LINE, MUTED, PAPER, sceneResource, StoryIcon } from './StoryVisuals';

@Component
export struct StoryLibrary {
  @Prop page: number = 1;
  @Prop state: StorySnapshot = newSnapshot();
  @Prop slots: SaveSlot[] = [];
  @Prop unlocked: string[] = [];
  @Prop saveLabel: string = '';
  @Prop storageError: string = '';
  @Link archiveTab: string;
  @Link fontSize: number;
  @Link hints: boolean;
  @State private clueFilter: string = '已收集';
  onClue: (id: string) => void = () => {};
  onContinue: () => void = () => {};
  onSave: (index: number) => void = () => {};
  onRestore: (slot: SaveSlot) => void = () => {};
  onRestart: () => void = () => {};
  onSettings: () => void = () => {};

  private slot(index: number): SaveSlot | undefined { return this.slots.find((s) => s.index === index); }
  private slotTitle(index: number): string { const slot = this.slot(index); return slot ? findNode(slot.state.nodeId).title : '空白的书签'; }
  private slotInfo(index: number): string {
    const slot = this.slot(index);
    return slot ? '第 ' + CHAPTERS[findNode(slot.state.nodeId).chapter].number + ' 章 · ' + storyTime(slot.state.minutes) : '在重要的选择前，留下一个书签。';
  }
  private slotDate(index: number): string {
    const slot = this.slot(index);
    if (!slot) return '给另一个可能留一个位置。';
    const d = new Date(slot.savedAt);
    return (d.getMonth() + 1) + '/' + d.getDate() + ' ' + d.getHours() + ':' + (d.getMinutes() < 10 ? '0' : '') + d.getMinutes();
  }
  private met(person: Character): boolean { return person.appears.some((id: string) => this.state.visited.includes(id)); }
  private visibleClues(): Clue[] { return this.clueFilter === '全部' ? CLUES : CLUES.filter((c: Clue) => this.state.clues.includes(c.id)); }

  @Builder
  private title(text: string, subtitle: string) {
    Column({ space: 7 }) {
      Text(text).fontSize(28).fontWeight(FontWeight.Bold).fontColor(INK).letterSpacing(1)
      Text(subtitle).fontSize(12).fontColor(MUTED).lineHeight(20)
    }.width('100%').alignItems(HorizontalAlign.Start).margin({ bottom: 22 })
  }

  @Builder
  private filters(items: string[], current: string, action: (value: string) => void) {
    Row({ space: 6 }) {
      ForEach(items, (item: string) => {
        Button(item, { type: ButtonType.Normal }).height(34).fontSize(12).padding({ left: 17, right: 17 })
          .fontColor(item === current ? '#F8F5E9' : MUTED).backgroundColor(item === current ? GREEN : '#EAEDDF')
          .borderRadius(7).onClick(() => { action(item); })
      }, (item: string) => item)
    }.width('100%').margin({ bottom: 19 })
  }

  @Builder
  private continueButton(text: string) {
    Button({ type: ButtonType.Normal }) {
      Row() {
        Text(text).fontSize(14).fontColor('#FFFBEF')
        Blank()
        StoryIcon({ name: 'arrow', iconSize: 19, color: '#FFFBEF' })
      }.width('100%')
    }.height(46).width('100%').padding({ left: 17, right: 17 }).backgroundColor('#3D6557')
      .borderRadius(8).onClick(this.onContinue)
  }

  @Builder
  private clues() {
    this.title('线索簿', '海不会说话，但每件遗留的东西都有回声。')
    Row({ space: 14 }) {
      StoryIcon({ name: 'clue', iconSize: 30, color: '#D8DCBC' })
      Column({ space: 5 }) {
        Text('已发现 ' + this.state.clues.length + ' / 12 件线索').fontSize(17).fontColor('#F6F0D9').fontWeight(FontWeight.Medium)
        Text('把碎片拼起来，真相就会有轮廓。').fontSize(10).fontColor('#BDCEB9')
      }.alignItems(HorizontalAlign.Start)
    }.width('100%').padding(20).backgroundColor(GREEN).borderRadius(12).margin({ bottom: 21 })
    this.filters(['已收集', '全部'], this.clueFilter, (value: string) => { this.clueFilter = value; })
    if (this.visibleClues().length === 0) {
      Column({ space: 15 }) {
        StoryIcon({ name: 'letter', iconSize: 47, color: '#9AA58A' })
        Text('第一条线索，在那封信里。').fontSize(15).fontColor(INK)
        Text('开启旅程，点击场景中的调查点。\n你找到的线索会被好好收在这里。').fontSize(12).fontColor(MUTED).lineHeight(23).textAlign(TextAlign.Center)
        this.continueButton('去拆开来信')
      }.width('100%').padding({ left: 20, right: 20, top: 35, bottom: 40 })
    }
    ForEach(this.visibleClues(), (clue: Clue) => {
      Row({ space: 14 }) {
        Column() {
          StoryIcon({ name: this.state.clues.includes(clue.id) ? clue.icon : 'lock', iconSize: 25,
            color: this.state.clues.includes(clue.id) ? GREEN : '#A7AC98' })
        }.width(55).height(65).backgroundColor('#E9ECDF').borderRadius(6)
        Column({ space: 7 }) {
          Text(this.state.clues.includes(clue.id) ? clue.category : '未发现').fontSize(9).fontColor('#8C967B')
          Text(this.state.clues.includes(clue.id) ? clue.title : '还未揭开的线索').fontSize(15).fontWeight(FontWeight.Medium).fontColor(INK)
          Text(this.state.clues.includes(clue.id) ? clue.source : '继续探索，让故事给你答案。').fontSize(10).fontColor(MUTED)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        if (this.state.clues.includes(clue.id)) { StoryIcon({ name: 'arrow', iconSize: 16, color: '#9AA28D' }) }
      }.width('100%').padding(15).backgroundColor(CARD).borderRadius(10).margin({ bottom: 11 })
        .border({ color: LINE, width: 1 }).onClick(() => { this.onClue(clue.id); })
    }, (clue: Clue) => clue.id)
  }

  @Builder
  private people() {
    this.title('雾中之人', '你遇见的每个人，都藏着另一个故事。')
    ForEach(CHARACTERS, (person: Character) => {
      Column({ space: 16 }) {
        Row({ space: 14 }) {
          Stack() {
            Circle().width(58).height(58).fill(this.met(person) ? person.color : '#A6AF9C')
            Text(this.met(person) ? person.initial : '?').fontSize(25).fontFamily('serif').fontColor('#F7F2DB')
          }
          Column({ space: 6 }) {
            Text(this.met(person) ? person.name : '尚未相遇').fontSize(19).fontWeight(FontWeight.Bold).fontColor(INK)
            Text(this.met(person) ? person.role : '有人正在故事的转角等你。').fontSize(10).fontColor(MUTED)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          StoryIcon({ name: this.met(person) ? 'check' : 'lock', iconSize: 17, color: '#95A083' })
        }.width('100%')
        if (this.met(person)) {
          Text(person.quote).fontSize(14).fontColor('#60725A').fontFamily('serif').lineHeight(25).width('100%')
          Text(person.description).fontSize(12).fontColor(MUTED).lineHeight(23).width('100%')
          if (person.id === 'lin') {
            Divider().color(LINE)
            Row() {
              Text('与你的关系').fontSize(10).fontColor(MUTED)
              Blank()
              Text((this.state.trust >= 4 ? '并肩同行' : this.state.trust >= 2 ? '渐渐靠近' : '仍有距离') + ' · ' + this.state.trust + '/5')
                .fontSize(11).fontColor(GREEN)
            }.width('100%')
            Progress({ value: this.state.trust, total: 5, type: ProgressType.Linear }).color('#93A285').backgroundColor('#E3E8D9').height(4).width('100%')
          }
        }
      }.width('100%').padding(20).backgroundColor(CARD).borderRadius(12).border({ color: LINE, width: 1 }).margin({ bottom: 15 })
    }, (person: Character) => person.id)
  }

  @Builder
  private saveCard(index: number) {
    Column({ space: 15 }) {
      Row({ space: 11 }) {
        Text('0' + index).fontSize(25).fontFamily('serif').fontColor(this.slot(index) ? GREEN : '#B9BDAB')
        Column({ space: 5 }) {
          Text(this.slotTitle(index)).fontSize(15).fontWeight(FontWeight.Medium).fontColor(INK)
          Text(this.slotInfo(index)).fontSize(10).fontColor(MUTED)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        StoryIcon({ name: this.slot(index) ? 'book' : 'archive', iconSize: 20, color: '#A1AB91' })
      }.width('100%')
      Row({ space: 9 }) {
        Text(this.slotDate(index)).fontSize(10).fontColor(MUTED).layoutWeight(1)
        Button('存入', { type: ButtonType.Normal }).height(32).fontSize(11).fontColor(GREEN).backgroundColor('#E6ECDD').borderRadius(6)
          .onClick(() => { this.onSave(index); })
        Button('读取', { type: ButtonType.Normal }).height(32).fontSize(11).fontColor(this.slot(index) ? '#F8F4E8' : '#A5AC99')
          .backgroundColor(this.slot(index) ? GREEN : '#E8EBDF').borderRadius(6).enabled(this.slot(index) !== undefined)
          .onClick(() => { const slot = this.slot(index); if (slot) this.onRestore(slot); })
      }.width('100%')
    }.padding(17).width('100%').backgroundColor(CARD).borderRadius(11).border({ color: LINE, width: 1 }).margin({ bottom: 13 })
  }

  @Builder
  private saves() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        StoryIcon({ name: 'archive', iconSize: 18, color: '#D8DFC0' })
        Text('自动存档').fontSize(14).fontColor('#FCF5DC')
        Blank()
        Text(this.saveLabel).fontSize(10).fontColor('#CCD8B9')
      }.width('100%')
      Text(this.state.started ? findNode(this.state.nodeId).title : '等待第一封来信').fontSize(19).fontWeight(FontWeight.Medium).fontColor('#FCF5DC').width('100%')
      Text(this.state.started ? '第 ' + CHAPTERS[findNode(this.state.nodeId).chapter].number + ' 章 · ' + storyTime(this.state.minutes) + ' · 已收集 ' + this.state.clues.length + ' 件线索' : '每次行动后保存进度，关闭后也能回来。')
        .fontSize(11).fontColor('#BBCAB7').width('100%')
      this.continueButton(this.state.started ? '回到故事' : '开启故事')
    }.width('100%').padding(19).backgroundColor(GREEN).borderRadius(12).margin({ bottom: 23 })
    if (this.storageError) { Text(this.storageError).fontSize(12).fontColor('#9A694D').lineHeight(22).width('100%').margin({ bottom: 15 }) }
    Text('手动书签').fontSize(16).fontWeight(FontWeight.Bold).fontColor(INK).width('100%').margin({ bottom: 13 })
    ForEach([1, 2, 3], (index: number) => { this.saveCard(index) }, (index: number) => index.toString())
    Text('手动书签独立保存，不会随当前进度前进。读取书签后，你可以做出不同选择。').fontSize(11).fontColor(MUTED).lineHeight(23).width('100%').margin({ top: 4 })
  }

  @Builder
  private endings() {
    Text('已抵达 ' + this.unlocked.length + ' / 5 种结局').fontSize(12).fontColor(MUTED).width('100%').margin({ bottom: 16 })
    ForEach(ENDINGS, (ending: Ending, index: number) => {
      Row({ space: 15 }) {
        Stack() {
          Image(sceneResource(ending.id === 'tide' ? 'tunnel' : ending.id === 'silence' ? 'station' : 'dawn'))
            .width(61).height(77).objectFit(ImageFit.Cover).borderRadius(6)
          if (!this.unlocked.includes(ending.id)) {
            Column() { StoryIcon({ name: 'lock', iconSize: 19, color: '#D7DCC4' }) }
              .width(61).height(77).backgroundColor('#AA20383B').borderRadius(6)
          }
        }
        Column({ space: 7 }) {
          Text(this.unlocked.includes(ending.id) ? ending.kind : '未寄达的结局 ' + (index + 1)).fontSize(9).fontColor('#9A967C')
          Text(this.unlocked.includes(ending.id) ? ending.name : '雾里还有另一种可能').fontSize(16).fontWeight(FontWeight.Medium).fontColor(INK)
          Text(this.unlocked.includes(ending.id) ? ending.subtitle : '在不同选择里，寻找属于你的答案。').fontSize(11).fontColor(MUTED).lineHeight(20)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      }.width('100%').padding(15).backgroundColor(CARD).borderRadius(10).border({ color: LINE, width: 1 }).margin({ bottom: 12 })
    }, (ending: Ending) => ending.id)
    Text('新旅程保留已解锁结局。手动存档让你回到分岔路口。').fontSize(11).fontColor(MUTED).lineHeight(22).margin({ top: 6, bottom: 18 })
  }

  @Builder
  private trail() {
    if (this.state.history.length === 0) {
      Column({ space: 14 }) {
        StoryIcon({ name: 'journey', iconSize: 40, color: '#A1AD90' })
        Text('你的足迹还没有落在雾港。').fontSize(14).fontColor(MUTED)
      }.width('100%').padding({ top: 45, bottom: 45 })
    }
    ForEach(this.state.history.slice().reverse(), (record: ChoiceRecord, index: number) => {
      Row({ space: 13 }) {
        Column({ space: 7 }) {
          Circle().width(7).height(7).fill(index === 0 ? GREEN : '#BDC5AE')
          Divider().vertical(true).height(64).color(LINE)
        }.width(10)
        Column({ space: 7 }) {
          Row() {
            Text(record.title).fontSize(10).fontColor(MUTED)
            Blank()
            Text(storyTime(record.minute)).fontSize(10).fontColor('#9B9E89')
          }.width('100%')
          Text(record.text).fontSize(14).fontColor(INK).lineHeight(24)
        }.layoutWeight(1).alignItems(HorizontalAlign.Start).padding({ bottom: 24 })
      }.width('100%').alignItems(VerticalAlign.Top)
    }, (record: ChoiceRecord, index: number) => record.node + record.choice + index)
  }

  @Builder
  private settings() {
    Column({ space: 20 }) {
      Column({ space: 14 }) {
        Text('阅读字号').fontSize(15).fontWeight(FontWeight.Medium).fontColor(INK)
        Row({ space: 8 }) {
          ForEach([16, 18, 20, 22], (size: number) => {
            Button(size + '', { type: ButtonType.Normal }).height(43).layoutWeight(1).fontSize(size - 2)
              .fontColor(this.fontSize === size ? '#FCF7E6' : GREEN).backgroundColor(this.fontSize === size ? GREEN : '#E6EBDE')
              .borderRadius(7).onClick(() => { this.fontSize = size; this.onSettings(); })
          }, (size: number) => size.toString())
        }.width('100%')
        Text('海风经过纸页，故事由你慢慢读。').fontSize(this.fontSize).fontColor(INK).lineHeight(this.fontSize * 1.8)
      }.alignItems(HorizontalAlign.Start).width('100%')
      Divider().color(LINE)
      Row() {
        Column({ space: 6 }) {
          Text('探索提示').fontSize(15).fontColor(INK)
          Text('场景标记、选择影响与线索推想').fontSize(10).fontColor(MUTED)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.hints }).selectedColor('#65846B')
          .onChange((value: boolean) => { this.hints = value; this.onSettings(); })
      }.width('100%')
      Divider().color(LINE)
      Text('夜从 22:30 开始，午夜之后潮水会封住去路。阅读本身不计时，调查、行动与错误解谜会消耗故事时间。').fontSize(12).fontColor(MUTED).lineHeight(24)
      Button('关于这段旅程', { type: ButtonType.Normal }).fontSize(13).fontColor(GREEN).height(42).width('100%')
        .backgroundColor('#E8ECDF').borderRadius(7).onClick(() => { this.getUIContext().getRouter().pushUrl({ url: 'pages/About' }); })
      Button('开启新的旅程', { type: ButtonType.Normal }).fontSize(13).fontColor('#8D6B4A').height(42).width('100%')
        .backgroundColor('#EFE8D8').borderRadius(7).onClick(this.onRestart)
    }.padding(20).width('100%').backgroundColor(CARD).borderRadius(12).border({ color: LINE, width: 1 })
  }

  build() {
    Column() {
      if (this.page === 1) { this.clues() }
      else if (this.page === 2) { this.people() }
      else {
        this.title('旅人档案', '为重要的选择，留下一枚书签。')
        this.filters(['存档', '结局', '足迹', '设置'], this.archiveTab, (value: string) => { this.archiveTab = value; })
        if (this.archiveTab === '存档') { this.saves() }
        else if (this.archiveTab === '结局') { this.endings() }
        else if (this.archiveTab === '足迹') { this.trail() }
        else { this.settings() }
      }
    }.width('100%').padding({ left: 22, right: 22, top: 12, bottom: 30 }).alignItems(HorizontalAlign.Start)
  }
}
