import { deviceInfo } from '@kit.BasicServicesKit'

@ObservedV2
class _backgroundBlur implements AttributeModifier<CommonAttribute> {
  @Trace public isBlur_UI:boolean = true
  @Trace public isDark:boolean = false
  @Trace public BlurNum:number = 0
  @Trace private backgroundColor:ResourceColor = Color.White

  applyNormalAttribute(instance: CommonAttribute): void {
    if (this.isBlur_UI && this.isDark) {
      this.backgroundColor = "#80292929" //模糊背景黑
    }else if (this.isBlur_UI && !this.isDark){
      this.backgroundColor = "#4de7e9ec" //模糊背景白
    }else if (!this.isBlur_UI && this.isDark){
      this.backgroundColor = "#ff282828" //非模糊背景黑
    }else if (!this.isBlur_UI && !this.isDark){
      this.backgroundColor = '#4de7e9ec' //非模糊背景白
    }

    if(deviceInfo.deviceType =="2in1" || deviceInfo.deviceType == "PC"){
      instance
        .useEffect(true,EffectType.WINDOW_EFFECT)
    }else {
      instance
        .backgroundEffect({radius:this.isBlur_UI? this.BlurNum : 0,saturation:1.2,brightness:this.isDark? 0.9 : 1.1,color:this.backgroundColor})
        .useEffect(true)
    }
  }
}
const PCBackBlur = new _backgroundBlur()
export default PCBackBlur