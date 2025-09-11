
@ComponentV2
export struct ActionBox{
  @Require @Param icon:Resource
  @Require @Param title:string
  @Param describe?:string = undefined
  @Event action?:()=>void

  build() {

      Row(){
        SymbolGlyph(this.icon)
          .fontSize(24)
          .fontColor(['#ff0a58f1'])
          .margin({right:8})
          .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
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
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(24)
          .fontColor([$r('app.color.AdaptiveTextColor')])
      }
      .size({width:'100%,',height:56})
      .margin({left:15,right:15})
      .backgroundColor($r('app.color.AdaptiveWB_Color'))
      .padding({left:16,right:16, top:10, bottom:10})
      .borderRadius(24)
      .onClick(this.action)
  }
}