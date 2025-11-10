import { netQuality } from "@kit.NetworkBoostKit"
import { batteryInfo, thermal } from "@kit.BasicServicesKit"
import { NodeParam } from "../../../Class/NodeParam"
import { CircleShape, curves } from "@kit.ArkUI"
import { DeskCtrl } from "../../../Class/DeskCtrl"

const TAG = "LiquidFlow"

export interface Scope{
  min:number
  max:number
}

@ObservedV2
class bool {
  @Trace size: number = this.random(300, 800)
  @Trace position: Position = { x: this.random(0, 500), y: this.random(0, 500) }
  @Trace color: ResourceColor = this.rdColor()

  updateP(re: Size) {
    this.position = { x: this.random(0, re.width) - this.size/2, y: this.random(0, re.height) - this.size/2 }
  }
  updateE(sc:Scope) {
    this.size = this.random(sc.min, sc.max)
    this.color = this.rdColor()
  }
  random(min: number, max: number) {
    return Math.random() * (max - min) + min
  }
  rdColor() {
    const nu = Math.floor(Math.random() * 4228250625) + 1
    return `#${nu.toString(16)}`
  }
}

@ObservedV2
export class LiquidFlowParam extends NodeParam {
  override readonly type: string = "LiquidFlow"
  @Trace isBack:boolean = true

  @Trace scope:Scope = {min:100,max:800}
  @Trace count:number = 10
  @Trace delay:number = 1500
  @Trace backColor:string = "#ffffffff"
  @Trace effect:BackgroundEffectOptions = {radius:40,saturation:1.4,brightness:1,color: "#00ffffff"}

  constructor() {
    super()
  }
}

@Builder
export function LiquidFlowBuilder(param:NodeParam) {
  LiquidFlow({param:param as LiquidFlowParam})
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct LiquidFlow{
  @Require @Param param:LiquidFlowParam

  @Local bs:bool[] = []
  timer = 0

  aboutToAppear(): void {
    if (this.param.delay == undefined || this.param.delay < 1000) {
      this.param.delay = 1000
    }
    for (let i = 0;i < this.param.count; i++){
      this.bs.push(new bool())
    }
    this.timer = setInterval(()=>{
      const re = this.getUIContext().getComponentUtils().getRectangleById(this.param.id).size
      const t:Size = {width:this.getUIContext().px2vp(re.width),height:this.getUIContext().px2vp(re.height)}
      this.bs.forEach((b,index)=>{
        setTimeout(()=>{
       //   console.info(`t: ${JSON.stringify(t)}`)
          this.getUIContext().animateTo({duration:this.param.delay - 500},()=>{
           b.updateE(this.param.scope)
          })
          this.getUIContext().animateTo({duration:this.param.delay},()=>{
            b.updateP(t)
          })
        },100*index)
      })
    },this.param.delay)
  }

  @Monitor("param.count")
  onChange(){
    if (this.param.count > this.bs.length) {
      while (this.param.count > this.bs.length) {
        const b = new bool()
        b.updateE(this.param.scope)
        this.bs.push()
        //console.error(`p:${this.param.count}  b:${this.bs.length}`)
      }
    }
    if (this.param.count < this.bs.length) {
      while (this.param.count < this.bs.length) {
        this.bs.pop()
      }
    }
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    RelativeContainer(){
      ForEach(this.bs,(b:bool)=>{
        Row()
          .zIndex(-b.size)
          .backgroundColor(b.color)
          //.aspectRatio(1)
          .size({width:b.size,height:b.size})
          .offset(b.position)
          .clipShape(new CircleShape({width:b.size,height:b.size}))
          .alignRules({
            top:{anchor:"__container__",align:VerticalAlign.Top},
            left:{anchor:"__container__",align:HorizontalAlign.Start}
          })
      },(b:bool,index:number)=>{return `${b.color}${b.size}${index}`})
      Row()
        .zIndex(10)
        .size({width:"100%",height:"100%"})
        .backgroundEffect(this.param.effect)
        .alignRules({
          top:{anchor:"__container__",align:VerticalAlign.Top},
          left:{anchor:"__container__",align:HorizontalAlign.Start}
        })
    }
    .id(this.param.id)
    .size({width:"100%",height:"100%"})
    .backgroundColor(this.param.backColor)
   // .foregroundBlurStyle(BlurStyle.Thin)
    .id(this.param.id)
    .layoutWeight(1)
    .size(this.param.isBack?undefined:{width:this.param.size.width*50,height:this.param.size.height*50})

  }
}
