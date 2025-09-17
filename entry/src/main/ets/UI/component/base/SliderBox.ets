
@ComponentV2
export struct SliderBox{

  @Require @Param title:string

  @Require @Param value:number
  @Require @Param min:number
  @Require @Param max:number
  @Require @Param step:number

  @Param icon?:Resource = undefined
  @Param describe?:string = undefined
  @Event onchange?:(value:number)=>void

  build() {

    Row(){
      if (this.icon != undefined){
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
      Slider({
        value: this.value,
        min:this.min,
        max:this.max,
        step:this.step,
        style: SliderStyle.InSet
      })
        .width("50%")
        .constraintSize({maxWidth:150})
        .blockColor('#ffffffff')
        .trackColor('#19626262')
        .selectedColor('#4d7e7e7e')
        .onChange(this.onchange)
    }
    .size({height:56})
    .margin({left:15,right:15})
    .padding({left:16,right:16, top:10, bottom:10})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .borderRadius(24)

  }
}