
import { GREEN, INK, MUTED, PAPER, sceneResource, StoryIcon } from '../components/StoryVisuals';

@Entry
@Component
struct About {
  build() {
    Column() {
      Row({ space: 12 }) {
        Button({ type: ButtonType.Circle }) { StoryIcon({ name: 'back' }) }
          .width(36).height(36).backgroundColor('#E7EBDF').onClick(() => { this.getUIContext().getRouter().back(); })
        Text('关于这段旅程').fontSize(17).fontColor(INK).fontWeight(FontWeight.Medium)
      }.width('100%').height(65).padding({ left: 20 })
      Scroll() {
        Column({ space: 24 }) {
          Image(sceneResource('dawn')).width('100%').height(230).objectFit(ImageFit.Cover).borderRadius(12)
          Text('雾港来信').fontSize(32).fontFamily('serif').fontWeight(FontWeight.Bold).fontColor(INK).letterSpacing(4)
          Text('每一个选择，都有回声。').fontSize(13).fontColor(MUTED)
          Text('你是江舟。七年前，调查记者姐姐江屿在一场沉船事故后失踪。某一天，一封署着她名字的信把你带回海边小城雾港。在午夜潮水到来以前，你需要找到失落的证据，也找到她留下的答案。')
            .fontSize(16).fontColor(INK).lineHeight(31).width('100%')
          Text('慢慢阅读，自由选择').fontSize(19).fontColor(GREEN).fontWeight(FontWeight.Medium).width('100%')
          Text('阅读不会消耗时间。调查、行动与解谜会推进故事中的时钟。线索、勇气和人与人的信任一起影响后续选择。没有必须一次选对的路，你可以用手动书签回到分岔的时刻。')
            .fontSize(15).fontColor(MUTED).lineHeight(29).width('100%')
          Text('六个章节 · 五种结局 · 十二件线索').fontSize(12).fontColor(GREEN)
          Text('本作品为原创虚构故事。\n愿每个在雾里赶路的人，都能找到回家的灯。').fontSize(12).fontColor(MUTED).lineHeight(25).textAlign(TextAlign.Center)
          Text('FOG HARBOR LETTERS / 1.0').fontSize(9).fontColor('#A6AC96').letterSpacing(2)
        }.width('100%').padding({ left: 25, right: 25, top: 15, bottom: 40 }).constraintSize({ maxWidth: 600 })
      }.layoutWeight(1).width('100%').scrollBar(BarState.Off)
    }.height('100%').width('100%').backgroundColor(PAPER)
  }
}
