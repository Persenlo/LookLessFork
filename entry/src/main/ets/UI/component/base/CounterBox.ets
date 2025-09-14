import { SymStd } from "./SymStd"

@ComponentV2
export struct CounterBox{
  @Require @Param num:number
  @Require @Param title:string
  @Param icon?:Resource = undefined
  @Param describe?:string = undefined
  @Event onAdd:()=>void = ()=>{}
  @Event onReduce:()=>void = ()=>{}

  build() {
    Row(){
      if (this.icon !== undefined){
        SymbolGlyph(this.icon)
          .fontSize(24)
          .fontColor(['#ff0a58f1'])
          .margin({right:8})
          .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
      }
      Column(){
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
        Text(this.describe)
          .fontSize(14)
          .fontColor(Color.Gray)
          .fontWeight(FontWeight.Regular)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      SymStd({
        symbol:$r("sys.symbol.plus"),
        type:"small",
        OnClick:this.onAdd
      })
      Text(String(this.num))
       .fontSize(16)
       .margin({left:10,right:10})
      SymStd({
        symbol:$r("sys.symbol.minus"),
        type:"small",
        OnClick:this.onReduce
      })
    }
    .size({width:'100%,',height:56})
    .margin({left:15,right:15})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:16,right:16, top:10, bottom:10})
    .borderRadius(24)
  }
}