import { Personal } from "../../../Data/Personal"


@ComponentV2
export struct SymStd{
  @Require @Param symbol:Resource
  @Param fontColor:ResourceColor[] = [$r('app.color.AdaptiveTextColor')]
  @Param backColor:ResourceColor = $r('app.color.AdaptiveBW_Transparent')
  @Param hoverColor:ResourceColor|undefined = undefined
  @Param pressState:boolean = false
  @Param angle:number = 0
  @Param style:"circle"|"square" = "circle"
  @Param type:"normal"|"small"|"large" = "normal"
  @Param blendModE:BlendMode|undefined = undefined
  @Event OnClick:(event:ClickEvent)=>void = (event:ClickEvent)=>{}
  @Event OnHover:(isHover: boolean, event: HoverEvent) => void = (isHover: boolean, event: HoverEvent)=>{}

  @Local private isHover:boolean = false
  @Local private trigger:number = 0
  @Local private effect:SymbolEffect = new ScaleSymbolEffect(EffectScope.LAYER,EffectDirection.UP)
  private symbolV:Resource = $r("sys.symbol.checkmark")

  @Monitor("symbol")
  onSymbolChange(){
    this.effect = new HierarchicalSymbolEffect(EffectFillStyle.CUMULATIVE)
    this.symbolV = this.symbol
    this.trigger++
    this.effect = new ScaleSymbolEffect(EffectScope.LAYER,EffectDirection.UP)
  }

  aboutToAppear(): void {
    this.symbolV = this.symbol
  }

  build() {
    Button({stateEffect:this.pressState,type:ButtonType.Normal}){
      SymbolGlyph(this.symbolV)
        .fontSize(this.type == "normal"? 25 : ( this.type == "large"? 26 : 19))
        .fontWeight(400)
        .fontColor(this.fontColor)
        //.systemBarEffect()
        .rotate({angle:this.angle})
        .effectStrategy(SymbolEffectStrategy.HIERARCHICAL)
        .symbolEffect(this.effect,this.trigger)
        .scale(this.isHover?{x:1.15,y:1.15}: undefined)
        .blendMode(this.blendModE)
        .pixelRound({
          start : PixelRoundCalcPolicy.FORCE_CEIL,
          end : PixelRoundCalcPolicy.FORCE_CEIL,
          top : PixelRoundCalcPolicy.FORCE_CEIL,
          bottom : PixelRoundCalcPolicy.FORCE_CEIL
        })
    }
    .backgroundColor(this.isHover && this.hoverColor != undefined ? this.hoverColor: this.backColor)
    .size(this.type == "normal"?{width:37.5,height:37.5}:( this.type == "large"? {width:46,height:46} : {width:25,height:25} ))
    .borderRadius(this.style == "circle"? 25 : 10 )
    .pixelRound({
      start : PixelRoundCalcPolicy.FORCE_CEIL,
      end : PixelRoundCalcPolicy.FORCE_CEIL,
      top : PixelRoundCalcPolicy.FORCE_CEIL,
      bottom : PixelRoundCalcPolicy.FORCE_CEIL
    })
    .onClick((event)=>{
      this.trigger++
      this.OnClick(event)
    })
    .onHover((isHover: boolean, event: HoverEvent)=>{
      if(this.isHover != isHover){
        this.getUIContext().animateTo({duration:200,curve:Personal.springCurve},()=>{
          this.isHover = isHover
        })
      }
      this.OnHover(isHover, event)
    })
  }
}