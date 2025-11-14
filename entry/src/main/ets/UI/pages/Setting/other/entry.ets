import PathSack from "../../../../Data/PathSatck";
import { NavDes } from "../../../components/base/NavAnimateBaseV2";

@Builder
export function Setting_OtherBuilder(){
  Setting_Other()
}

@ComponentV2
export struct Setting_Other{
  build() {
    NavDes({
      content:()=>{this.Content()},
      title:'其他',
    })
  }

  @Builder
  Content(){
    Scroll(){
      Column({space:10}){
        this.Box_nor("sys.symbol.doc_filled_on_doc","运行日志",()=>{
          PathSack.Main.pushPathByName("Setting_Log","")
        })
      }
    }
    .Scroll_S()
  }

  @Builder
  Box_nor(iconStart:string,name:string,CallBack:Function, describe?:string){
    Row(){
      SymbolGlyph($r(iconStart))
        .fontSize(24)
        .fontColor(['#ff0a58f1'])
        .margin({right:8})
        .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
      Column(){
        Text(name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
        Text(describe)
          .fontSize(14)
          .fontColor(Color.Gray)
          .fontWeight(FontWeight.Regular)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(24)
        .fontColor([$r('app.color.AdaptiveTextColor')])
    }
    .size({width:'100%,',height:56})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:16,right:16, top:10, bottom:10})
    .borderRadius(24)
    .onClick(()=>{
      CallBack()
    })
  }

  @Styles Box_S(){
    .width('100%')
    .height(56)
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:12,right:12, top:10, bottom:10})
    .borderRadius(24)
  }

}

@Extend(Scroll) function Scroll_S(){
  .height('100%') // 当内容高度没有大于页面高度，底部空白无法滑动
  .backgroundColor(Color.Transparent)
  .padding({left:16,right:16})
  .margin({top:8})
  .align(Alignment.Top) // 对齐
  .expandSafeArea([SafeAreaType.SYSTEM]) // 安全区扩充
  .edgeEffect(EdgeEffect.Spring,{alwaysEnabled:true})
  .scrollBar(BarState.Off)

}
