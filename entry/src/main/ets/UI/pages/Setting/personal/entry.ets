import { SymbolGlyphModifier } from "@kit.ArkUI"
import { NavBase, NavDes } from "../../../components/base/NavAnimateBaseV2"

@Builder
export function Personal_EntryBuilder(){
  Personal_Entry()
}

@ComponentV2
export struct Personal_Entry{
  build() {
    NavDes({
      title:"个性化",
      content:()=>{this.content()}
    })
  }

  @Builder
  content(){
    Column({space:15}){
      this.rotateOn()
    }
    .layoutWeight(1)
  }

  @Builder
  rotateOn(){
    Row(){
      SymbolGlyph($r("sys.symbol.screen_rotation"))
        .fontSize(24)
        .fontColor(['#ff0a58f1'])
        .margin({right:8})
        .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
      Text("显示方向")
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
      Select([
        { value: '自动', symbolIcon: this.getSymbol($r("sys.symbol.arrow_2_circlepath")) },
        { value: '竖屏', symbolIcon: this.getSymbol($r("sys.symbol.rectangle_portrait_rotate")) },
        { value: '横屏', symbolIcon: this.getSymbol($r("sys.symbol.rectangle_rotate")) },
      ])
        .value('选择')
        .font({ size: 16, weight: 500 })
        .fontColor($r('app.color.AdaptiveGray'))
        .selectedOptionFont({ size: 16, weight: 400 })
        .optionFont({ size: 16, weight: 400 })
        .space(5)
        .arrowPosition(ArrowPosition.END)
        .menuAlign(MenuAlignType.START, { dx: 0, dy: 0 })
        .onSelect((index: number, text?: string | undefined) => {

        })
    }
    .size({height:56})
    .margin({left:15,right:15})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:16,right:16, top:10, bottom:10})
    .borderRadius(24)
  }


  getSymbol(icon:Resource){
    return new SymbolGlyphModifier(icon)
      .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
      .fontColor(['#ff0a58f1'])
  }
}