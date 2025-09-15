import { ComposeListItem, IconType } from "@kit.ArkUI"
import { XRelativeAlignRules } from "../../base/XRelativeAlignRules";


@ComponentV2
export struct XCodePanel {
  @Builder
  customBuilder() {
  }
  @Param copyFunc: () => void = () => {
  }
  @BuilderParam customBuilderParam: () => void = this.customBuilder;
  @Param text: ResourceStr = ''
  @Param scrollToEnd: boolean = true
  @Param tip: string = ''

  build() {
    Column() {
      Column() {
        RelativeContainer() {
          Row() {
            Button({ type: ButtonType.Circle }).expandSafeArea()
              .height(15).backgroundColor('#ffcc321f').margin({ top: 5, left: 15 })
            Button({ type: ButtonType.Circle }).expandSafeArea()
              .height(15).backgroundColor('#ffcc9f1f').margin({ top: 5, left: 10 })
            Button({ type: ButtonType.Circle }).expandSafeArea()
              .height(15).backgroundColor('#ff2bcc1f').margin({ top: 5, left: 10 })
          }.alignRules(XRelativeAlignRules.topStart()).height(35).width('100%')

          Image($r('app.media.ic_public_copy'))
            .fillColor(Color.White)
            .draggable(false)
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
            .onClick(() => {
              // copyStrToPasteBoard(Log.get());
              this.copyFunc();
            })
            .height(20)
            .alignRules(XRelativeAlignRules.topEnd())
            .margin({ top: 10, right: 10 })
        }.height(35).expandSafeArea().backgroundColor('#ff4e4e4e')

        Scroll() {
          if (this.text != '') {
            Column() {
              if (this.tip != '') {
                Text(this.tip)
                  .padding(10)
                  .width('100%')
                  .fontColor('#ffcc9f1f')
              }
              Text(this.text)
                .padding(10)
                .width('100%')
                .fontColor(Color.White)
            }
          } else {
            this.customBuilder()
          }
        }.height(300).align(Alignment.TopStart)
        .initialOffset({ yOffset: this.scrollToEnd ? Number.MAX_SAFE_INTEGER : 0 })
      }
      .backgroundColor(Color.Black)
      .borderRadius(20)
      .expandSafeArea()
      .clip(true)
      .shadow({
        radius: 10,
        color: Color.Gray,
        offsetX: 0,
        offsetY: 0
      })
    }
  }
}