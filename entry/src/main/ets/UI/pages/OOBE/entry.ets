import PathSack from "../../../Data/PathSatck";
import { Personal } from "../../../Data/Personal";
import { OOBEBase } from "./Base";

@ComponentV2
export struct OOBE_Entry{
  de = 300

  build() {
    OOBEBase({
      title:"",
      pageStack:PathSack.OOBE,
      content:this.Content,
      onNext:()=>{
        PathSack.OOBE.pushPathByName("OOBE_Agreement","")
      }
    })
  }

  @Builder
  Content(){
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
     Text("LookLess")
       .fontSize(25)
       .fontWeight(500)
       .transition(
         TransitionEffect.scale({x:0.0,y:0.0})
           .combine(TransitionEffect.opacity(0))
           .combine(TransitionEffect.translate({y:-150}))
           .animation({delay:this.de+150,duration:400,curve:Personal.springCurve})
       )
     Text("一个桌搭摆件")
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
