@ComponentV2
export struct ToggleBox{
  @Param icon?:Resource = undefined
  @Param title:string = ""
  @Require @Param Ison:boolean
  @Event onChange:(isOn: boolean)=>void
  build() {
    Row(){
      if (this.icon!= undefined){
        SymbolGlyph(this.icon)
          .fontSize(24)
          .fontColor(['#ff0a58f1'])
          .margin({right:8})
          .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
      }
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: this.Ison })
        .selectedColor('#ff0a58f1')
        .switchPointColor('#ffffffff')
        .onChange(this.onChange)
    }
    .size({height:56})
    .margin({left:15,right:15})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:16,right:16, top:10, bottom:10})
    .borderRadius(24)
  }
}