import { XContext } from "../../base/XContext"

export enum XComposeType {
  Arrow,
  // Button,
  Switch,
  Text,
  Counter
}

export enum XComposeArrowDirection {
  Right,
  Bottom,
  Left,
  Top
}

@ComponentV2
export struct XCompose {
  @Param @Once type: XComposeType = XComposeType.Text
  @Param @Once themeColor: ResourceStr = $r('app.color.light')
  @Param @Once action: () => void = () => {
  }
  @Param @Once primaryText: ResourceStr = ''
  @Param @Once secondaryText: ResourceStr = ''
  @Param @Once icons: ResourceStr[] = []
  @Param @Once symbols: Resource[] = []
  @Param @Once currentIndex: number = 0
  @Param @Once iconScale: number = 1
  @Param @Once endText: ResourceStr[] = []
  @Param @Once onSwitchChange: (isOn: boolean) => void = () => {
  }
  @Param @Once defaultValue: boolean | number = false
  @BuilderParam builder: () => void
  @Param @Once onInc: () => void = () => {
  }
  @Param @Once onDec: () => void = () => {
  }
  @Param @Once counterMinValue: number = 0
  @Param @Once counterMaxValue: number = 100
  @Param @Once arrowDirection: () => XComposeArrowDirection = () => {
    return XComposeArrowDirection.Right;
  }
  @Local isTouching: boolean = false

  build() {
    Column() {
      Row() {
        Row() {
          if (this.symbols.length > 0) {
            SymbolGlyph(this.symbols[this.currentIndex])
              .margin({ left: 15, right: 15 })
              .fontSize(24)
              .flexShrink(1)
              .width(24)
              .height(24)
              .fontColor([$r('app.color.font_2nd')])
              .scale({ x: Math.min(1, this.iconScale), y: Math.min(1, this.iconScale) })
          } else if (this.icons.length > 0) {
            Image(this.icons[this.currentIndex])
              .width(24)
              .height(24)
              .draggable(false)
              .flexShrink(1)
              .fillColor($r('app.color.font_2nd'))
              .margin({ left: 15, right: 15 })
              .scale({ x: Math.min(1, this.iconScale), y: Math.min(1, this.iconScale) })
          } else {
            Blank(15)
          }
          Column() {
            Text(this.primaryText)
              .maxLines(1)
              .fontWeight(600)
              .textAlign(TextAlign.Start)
              .constraintSize({ maxWidth: '65%' })
            if (this.secondaryText !== '' && this.secondaryText !== undefined) {
              Text(this.secondaryText)
                .fontColor($r('app.color.font_2nd'))
                .fontSize(13)
                .textAlign(TextAlign.Start)
                .constraintSize({ maxWidth: '65%' })
                .margin({ top: 5 })
            }
          }.flexShrink(0).width('auto')
          .alignItems(HorizontalAlign.Start)
        }

        Row() {
          if (this.endText?.length > 0 && (this.type === XComposeType.Text)) {
            Text(this.endText[this.currentIndex])
              .fontSize(14)
              .textAlign(TextAlign.End)
              .fontColor($r('app.color.font_2nd'))
          } else if (this.type === XComposeType.Switch) {
            Toggle({ type: ToggleType.Switch, isOn: this.defaultValue as boolean })
              .selectedColor($r('app.color.light'))
              .onChange((isOn) => {
                this.onSwitchChange(isOn);
              })
          } else if (this.type === XComposeType.Counter) {
            Column() {
              Counter() {
                Text((this.defaultValue as number).toString())
              }
              .onInc(() => {
                if (this.defaultValue as number + 1 <= this.counterMaxValue) {
                  this.onInc();
                } else {
                  XContext.getPromptAction().showToast({ message: $r('app.string.count_is_max') });
                }
                this.defaultValue = Math.min(this.counterMaxValue, this.defaultValue as number + 1);
              })
              .onDec(() => {
                if (this.defaultValue as number - 1 >= this.counterMinValue) {
                  this.onDec();
                } else {
                  XContext.getPromptAction().showToast({ message: $r('app.string.count_is_min') });
                }
                this.defaultValue = Math.max(this.counterMinValue, this.defaultValue as number - 1);
              })
              .layoutWeight(1)
            }.height(30)
          } else if (this.type === XComposeType.Arrow) {
            SymbolGlyph($r('sys.symbol.chevron_right'))
              .fontColor(['#ffbfbfbf'])
              .fontSize(21)
              .rotate({ angle: this.arrowDirection() * 90 })
          }
        }.margin({ right: 15 })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding({ top: 15, bottom: 15 })
    .clickEffect({ scale: 0.9, level: ClickEffectLevel.LIGHT })
    .onHover((isHover) => {
      this.isTouching = isHover;
    })
    .onClick((event) => {
      this.action();
    })
    .parallelGesture(
      LongPressGesture({ repeat: true, duration: 100 })
        .onAction((event: GestureEvent) => {
          if (event && event.repeat) {
            this.isTouching = true;
          }
        })
        .onActionEnd((event: GestureEvent) => {
          this.isTouching = false;
        })
    )
    .backgroundColor(this.isTouching ? $r('app.color.card_touch_background') : Color.Transparent)
    .borderRadius(15)
  }
}