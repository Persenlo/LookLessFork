import Global from "../../../Data/Global";
import PathSack from "../../../Data/PathSatck";
import { Personal } from "../../../Data/Personal";
import Show from "../../../Data/Show";
import neoPreferencesUtil from "../../../Util/PreferanceUtil";
import { OOBEBase, OOBEDesBase } from "./Base";

@Builder
export function OOBE_WelcomeBuilder(){
  OOBE_Welcome()
}

@ComponentV2
export struct OOBE_Welcome {
  build() {
    OOBEDesBase({
      content:this.Content,
      onBack:()=>{
        PathSack.OOBE.pop()
        return true
      },
      onNext:()=>{
        neoPreferencesUtil.putPreferencesValue('LookLess','OOBE',true )
        Global.isOOBE = true
        Show.Sheet = false
      }
    })
  }

  @Builder
  Content(){
   Content()
  }
}

@ComponentV2
struct Content{
  de = 300
  @Local welcome:string = "欢迎"

  aboutToAppear(): void {
    setInterval(()=>{
      this.getUIContext().animateTo({duration:400,curve:Personal.springCurve},()=>{
        if (this.welcome == "欢迎") {
          this.welcome = "Welcome"
        }else {
          this.welcome = "欢迎"
        }
      })
    },2000)



  }

  build() {
    Column(){
      Image($r("app.media.startIcon"))
        .size({width:80,height:80})
        .margin({bottom:15})
        .borderRadius(20)
        .transition(
          TransitionEffect.scale({x:1.0,y:1.0})
            .combine(TransitionEffect.opacity(0))
            .combine(TransitionEffect.translate({y:-150}))
            .animation({delay:this.de,duration:400,curve:Personal.springCurve})
        )
      Text(this.welcome)
        .fontSize(25)
        .fontWeight(500)
        .transition(
          TransitionEffect.scale({x:0.0,y:0.0})
            .combine(TransitionEffect.opacity(0))
            .combine(TransitionEffect.translate({y:-150}))
            .animation({delay:this.de+150,duration:400,curve:Personal.springCurve})
        )
      Text("欢迎使用LookLess！")
        .fontSize(18)
        .fontWeight(400)
        .transition(
          TransitionEffect.scale({x:0.0,y:0.0})
            .combine(TransitionEffect.opacity(0))
            .combine(TransitionEffect.translate({y:-150}))
            .animation({delay:this.de+300,duration:400,curve:Personal.springCurve})
        )

    }
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
  }
}
