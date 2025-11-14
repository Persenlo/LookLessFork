import { DeskCtrl } from "../../../Class/DeskCtrl"
import { ActionBox } from "../../components/base/ActionBox"
import WindowUtil from "../../../Util/WindowUtil"
import { Nav, NavDes } from "../../components/base/NavAnimateBaseV2"
import { NodeCtrl } from "../../../Class/NodeCtrl"
import { LiquidFlowParam, Scope } from "../../components/background/liquidFlow"
import { CounterBox } from "../../components/base/CounterBox"
import { SliderBox } from "../../components/base/SliderBox"

const TAG = "Background_LiquidFlow"

@Builder
export function Background_LiquidFlowBuilder(){
  Background_LiquidFlow()
}

@ComponentV2
export struct Background_LiquidFlow{
  @Local param:LiquidFlowParam = new LiquidFlowParam()
  @Local node:NodeCtrl = new NodeCtrl(this.param)
  @Local edited:boolean = false

  timer:number = 0

  aboutToAppear(): void {
    if (DeskCtrl.deskCurrant.background.node.param.type == "LiquidFlow") {
      const p = DeskCtrl.deskCurrant.background.node.param as LiquidFlowParam
      this.param.scope = {min:p.scope.min,max:p.scope.max}
      this.param.count = p.count
      this.param.delay = p.delay
      this.param.backColor = p.backColor
      this.param.effect = {
        radius:p.effect.radius,
        saturation:p.effect.saturation,
        brightness:p.effect.brightness,
        color:p.effect.color
      }
    }
  }

  build() {
    NavDes({
      title:"水球",
      content:()=>{this.context()}
    })
  }

  @Builder
  context(){
   Column(){
     Scroll(){
       Column({space:10}){
         Column(){
           NodeContainer(this.node)
             .clip(true)
             .scale({x:0.3,y:0.3})
             .size({width:WindowUtil.DisplayWidthPx+"px",height:WindowUtil.DisplayHeightPx+"px"})
             .offset({bottom:this.getUIContext().px2vp(WindowUtil.DisplayHeightPx*0.3)+40})
             .borderRadius(70)
         }
         .size({width:this.getUIContext().px2vp(WindowUtil.DisplayWidthPx*0.3),height:this.getUIContext().px2vp(WindowUtil.DisplayHeightPx*0.3)})
         .margin(25)
         if (DeskCtrl.deskCurrant.background.node.param.type !== "LiquidFlow"){
           this.apply()
         }

         CounterBox({
           num:this.param.count,
           title:"球体数量",
           onAdd:()=>{
             this.edited = true
             if (this.param.count < 100) {
               this.param.count ++
             }
           },
           onReduce:()=>{
             this.edited = true
             if (this.param.count > 0) {
               this.param.count --
             }
           }
         })
         SliderBox({
           title:"最大半径",
           describe:"当前数值："+this.param.scope.max,
           value:this.param.scope.max,
           step:10,
           min:10,
           max:1000,
           onchange:(value)=>{
             this.edited = true
             if (value < this.param.scope.min) {
               this.param.scope.min = value - 10
             }
             this.param.scope = {max:value,min:this.param.scope.min}
           }
         })
         SliderBox({
           title:"最小半径",
           describe:"当前数值："+this.param.scope.min,
           value:this.param.scope.min,
           step:10,
           min:10,
           max:990,
           onchange:(value)=>{
             this.edited = true
             if (value >= this.param.scope.max) {
               this.param.scope.max = value + 10
             }
             this.param.scope = {max:this.param.scope.max,min:value}
           }
         })

         SliderBox({
           title:"模糊半径",
           describe:"当前数值："+this.param.effect.radius,
           value:this.param.effect.radius,
           step:1,
           min:0,
           max:150,
           onchange:(value)=>{
             this.edited = true
             this.param.effect = {radius:value,saturation:this.param.effect.saturation,brightness:this.param.effect.brightness,color:this.param.effect.color}
           }
         })
         SliderBox({
           title:"饱和度",
           describe:"当前数值："+this.param.effect.saturation?.toFixed(1),
           value:this.param.effect.saturation,
           step:0.1,
           min:0,
           max:5,
           onchange:(value)=>{
             this.edited = true
             this.param.effect = {radius:this.param.effect.radius,saturation:value,brightness:this.param.effect.brightness,color:this.param.effect.color}
           }
         })
         SliderBox({
           title:"亮度",
           describe:"当前数值："+this.param.effect.brightness?.toFixed(2),
           value:this.param.effect.brightness,
           step:0.01,
           min:0,
           max:2,
           onchange:(value)=>{
             this.edited = true
             this.param.effect = {radius:this.param.effect.radius,saturation:this.param.effect.saturation,brightness:value,color:this.param.effect.color}
           }
         })
         SliderBox({
           title:"播放速度",
           describe:"当前数值："+this.param.delay?.toFixed(0)+"毫秒",
           value:this.param.delay,
           step:100,
           min:1000,
           max:20000,
           onchange:(value)=>{
             this.edited = true
             this.param.delay = value
           }
         })

         this.colorInput()

         if (this.edited){
           this.apply()
         }
       }
     }
     .edgeEffect(EdgeEffect.Spring)
     .layoutWeight(1)
   }
   .layoutWeight(1)
  }

  @Builder
  apply(){
    ActionBox({
      icon:$r('sys.symbol.desktop'),
      title:"应用至当前",
      action:()=>{
        DeskCtrl.deskCurrant.background.node = new NodeCtrl(this.param) //this.node
        DeskCtrl.deskCurrant.save()
        this.edited = false
      }
    })
  }

  @Builder
  colorInput(){
    Row(){
      Column(){
        Text("背景色")
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      TextArea({placeholder:"背景色",text:this.param.backColor})
        .placeholderColor($r("app.color.AdaptiveTextColor"))
        .placeholderFont({size:18})
        .textAlign(TextAlign.Center)
        .fontColor($r("app.color.AdaptiveTextColor"))
        .fontSize(16)
        .backgroundColor('#27000000')
        .size({width:"50%",height:27})
        .constraintSize({maxWidth:150})
        .borderRadius(15)
        .padding({left:10,right:10,top:3,bottom:3})
        .onChange((str)=>{
          this.edited = true
          clearTimeout(this.timer)
          this.param.backColor = str
          this.timer = setTimeout(()=>{
            DeskCtrl.deskCurrant.save()
          },100)
        })
    }
    .size({height:56})
    .margin({left:15,right:15})
    .padding({left:16,right:16, top:10, bottom:10})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .borderRadius(24)
  }

}
