import { PathShape } from "@ohos.arkui.shape"
import { Personal } from "../../../Data/Personal"

@ComponentV2
export struct DragCorner{
  @Param radius:number = 25
  @Param weight:number = 15
  @Param extra:number = 15 //超出圆角额外长度

  @Param angel:number = 0

  @Local private r:number = this.vp2px(this.radius)
  @Local private w:number = this.vp2px(this.weight)
  @Local private e:number = this.vp2px(this.extra)

  @Local private isHover:boolean = false
  private notTouch:boolean = false

  @Monitor("radius","weight","extra")
  onChange(){
    this.r = this.vp2px(this.radius)
    this.w = this.vp2px(this.weight)
    this.e = this.vp2px(this.extra)
  }

  build() {
    Divider()
      .color(Color.Transparent)
      .size({width:`${this.r+this.e+this.w}px`,height:`${this.r+this.e+this.w}px`})
      .clipShape(new PathShape({commands:this.path(this.r,this.w,this.e)}))
      .backgroundEffect({radius:40,saturation:1.4,brightness:1.5,color:"#34ffffff"})
      .shadow(ShadowStyle.OUTER_DEFAULT_XS)
      .rotate({angle:this.angel})
      .scale(this.isHover?{x:1.15,y:1.15}: undefined)
      .onHover((isHover: boolean, event: HoverEvent)=>{
        this.notTouch = isHover
        if(this.isHover != isHover){
          this.getUIContext().animateTo({duration:200,curve:Personal.springCurve},()=>{
            this.isHover = isHover
          })
        }
      })
      .onTouch((event)=>{
        if (this.notTouch) {
          return
        }
        const isHover = event.type == TouchType.Down || event.type == TouchType.Move
        if(this.isHover != isHover){
          this.getUIContext().animateTo({duration:200,curve:Personal.springCurve},()=>{
            this.isHover = isHover
          })
        }
      })

  }

  path(r:number,w:number,e:number){
    const h = w/2 //half
    let path = ""
    path += `M ${h+e} ${w + e + r}`//C1
    path += `q ${r + h} 0 ${r + h} -${r + h}`//C6,C5
    path += `v -${e}`//R5
    path += `q 0 -${h} -${h} -${h}`//R4,R3
    path += `q -${h} 0 -${h} ${h}`//R2,R1
    path += `v ${e}`//C4
    path += `q 0 ${r-h} -${r-h} ${r-h}`//C3,C2
    path += `h -${e}`
    path += `q -${h} 0 -${h} ${h}`//L3,L2
    path += `q 0 ${h} ${h} ${h}`//L1,L5
    path += `z`
    return path
  }

  vp2px(num:number){
    return Math.round(this.getUIContext().vp2px(num))
  }
}