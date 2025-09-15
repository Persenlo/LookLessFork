import { XRelativeAlignRules } from "../base/XRelativeAlignRules"
import { bigVersionLog, versions_v2 } from "../models/VersionInfo"

@ComponentV2
export struct BigVersion {
  @Param inBindSheet: boolean = false

  @Builder
  PixelArtisanVersion() {
    RelativeContainer() {
      Image($r('app.media.ScoreBoardTitle')).draggable(false).height('100%').alignRules(XRelativeAlignRules.center())
        .offset({ y: -20, x: 10 })

      Column() {
        Text(versions_v2[0].subVersionInfo[0].version)
          .fontSize(15)
          .fontColor('#ffab4141')
          .fontWeight('bold')
      }.alignRules(XRelativeAlignRules.center())
      .offset({ y: 50 })
    }
    .height(230)
    .backgroundColor('#ff5e5e')
    .borderRadius(20)
    .clip(true)
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
    .shadow({
      radius: this.inBindSheet ? 10 : 0,
      color: Color.Gray,
      offsetX: 0,
      offsetY: 0
    })
  }

  @Builder
  BigVersionDetail() {
    Column() {
      Text('版本详情')
        .textAlign(TextAlign.Start)
        .width('100%')
        .fontWeight('bold')
        .fontSize(14)
        .constraintSize({ maxWidth: 570 })
      Text(versions_v2[0].des)
        .textAlign(TextAlign.Start)
        .width('100%')
        .fontColor($r('app.color.font_2nd'))
        .fontSize(14)
        .margin({ top: 5 })
        .constraintSize({ maxWidth: 570 })

      ForEach(versions_v2[0].logs, (item: bigVersionLog, index: number) => {
        Column() {
          Row() {
            RelativeContainer() {
              Image(item.iconFg)
                .width('70%')
                .height('70%')
                .fillColor(Color.White)
                .alignRules(XRelativeAlignRules.center())
            }.width(27).height(27).backgroundColor(item.iconBgColor).borderRadius(8)

            Text(item.title).fontSize(18).margin({ left: 10 }).fontWeight(600)
          }.margin({ top: 15 })

          Text(item.info)
            .textAlign(TextAlign.Start)
            .width('100%')
            .fontColor($r('app.color.font_2nd'))
            .fontSize(14)
            .margin({ top: 5 })
        }.alignItems(HorizontalAlign.Start).width('100%').constraintSize({ maxWidth: 570 })
      })
    }
    .constraintSize({ maxWidth: 600 })
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(20)
    .padding(15)
    .margin({ top: 15 })
    .shadow({
      radius: this.inBindSheet ? 10 : 0,
      color: Color.Gray,
      offsetX: 0,
      offsetY: 0
    })
  }

  build() {
    Column() {
      if (this.inBindSheet) {
        Blank(10)
      }
      this.PixelArtisanVersion()
      this.BigVersionDetail()
      if (this.inBindSheet) {
        Blank(30)
      }
    }
  }
}