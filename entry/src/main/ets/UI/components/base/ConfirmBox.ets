
@ComponentV2
export struct ConfirmBox{
  @Param icon?:Resource = undefined
  @Require @Param title:string
  @Param describe?:string = undefined
  @Event action?:()=>void

  build() {
    Row (){
      SymbolGlyph(this.icon)
        .fontSize(24)
        .fontColor(['#ff0a58f1'])
        .margin({right:5})
        .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)

      Column({space:5}){
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        if (this.describe !== undefined){
          Text(this.describe)
            .fontSize(13)
            .fontColor(Color.Gray)
            .fontWeight(FontWeight.Regular)
        }
      }
      .layoutWeight(1)


    }
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .size({height:56})
    .margin({left:15,right:15})
    .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
    .borderWidth(3)
    .borderColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:16,right:16, top:10, bottom:10})
    .borderRadius(24)
    .onClick(this.action)
  }
}