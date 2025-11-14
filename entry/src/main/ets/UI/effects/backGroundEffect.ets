import PCBackBlur from "./PCWindowBackBlur"
import { deviceInfo } from "@kit.BasicServicesKit"
import { Personal } from "../../Data/Personal"
import WindowUtil from "../../Util/WindowUtil"

@ObservedV2
class _backgroundBlurModifier implements AttributeModifier<CommonAttribute> {
  @Trace isBlur_UI:boolean = Personal.isBlur_UI
  @Trace isDark:boolean = false
  @Trace backgroundColor:ResourceColor = Color.White

  applyNormalAttribute(instance: CommonAttribute): void {
    if (this.isBlur_UI && this.isDark) {
      this.backgroundColor = "#b2292929" //模糊背景黑
    }else if (this.isBlur_UI && !this.isDark){
      this.backgroundColor = '#b2e7e9ec' //模糊背景白
    }else if (!this.isBlur_UI && this.isDark){
      this.backgroundColor = "#ff282828" //非模糊背景黑
    }else if (!this.isBlur_UI && !this.isDark){
      this.backgroundColor = '#ffe7e9ec' //非模糊背景白
    }
    if (WindowUtil.layoutMode =="PC") {
      if(deviceInfo.deviceType == "2in1"|| deviceInfo.deviceType == "PC" ){
        instance
          .backgroundEffect({radius:this.isBlur_UI? 120 : 0,saturation:1.2,brightness:this.isDark? 0.9 : 1.1,color:this.backgroundColor})
          .useEffect(true,EffectType.WINDOW_EFFECT)
      }else {
        instance
          .backgroundEffect({radius:this.isBlur_UI? 120 : 0,saturation:1.2,brightness:this.isDark? 0.9 : 1.1,color:this.backgroundColor})
          .useEffect(true)
      }
    }else{
      instance
        .backgroundEffect({radius:this.isBlur_UI? 120 : 0,saturation:1.2,brightness:this.isDark? 0.9 : 1.1,color:this.backgroundColor})
        .useEffect(true)
    }
  }


  @Monitor("isDark")
  onChange(){
    PCBackBlur.isDark = this.isDark
  }
}

let backgroundBlurModifier:_backgroundBlurModifier = new _backgroundBlurModifier()

export default backgroundBlurModifier
