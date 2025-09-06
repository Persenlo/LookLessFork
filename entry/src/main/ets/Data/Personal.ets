import { curves } from "@kit.ArkUI"
import PCBackBlur from "../UI/Effect/PCWindowBackBlur"

@ObservedV2
class _Personal{
  //@Trace ThemeColor:ResourceColor = $r('app.color.CloudWhite')
  @Trace BlurNum:number = 0
  @Trace isBlur_Background:boolean = true
  @Trace isBlur_UI:boolean = true
  @Trace isShowServerExtraInfo:boolean = true
  @Trace isOpenThinking:boolean = true
  @Trace springCurve:curves.ICurve = curves.springMotion(0.500,0.625)

  backEffect:BackgroundEffectOptions = {radius:80,brightness:1.07,saturation:1.2}
  public forVersion:string = ''

  @Monitor("isBlur_Background")
  onIsBlur_Background(){
    PCBackBlur.isBlur_UI = this.isBlur_Background
  }
  @Monitor("BlurNum")
  onBlurNum(){
    PCBackBlur.BlurNum = this.BlurNum
  }
}

export let Personal = new _Personal()