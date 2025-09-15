import { LiquidLogo } from "./LiquidLogo"
import { PathShape } from "@kit.ArkUI"
import { BlurText } from "blurs"
import { cLog } from "../../../Util/cLog"

const commands = `M 72.91 15.95 Q 86.19 0.44 99.12 15.37 Q 39.53 69.56 66 107 Q 86 135 120 127 Q 112 133 106 135 Q 87 142 67 135 Q 34 121 32 85 Q 31.51 55.81 72.18 16.56 M 97 29 Q 104 23 111 29 Q 145.74 61.4 143 85 Q 141.51 96.77 136 104 Q 133.24 99.92 130.12 96.73 Q 133.57 90.3 134 85 Q 136.55 66.78 109 41 Q 104 38 100 41 Q 70.59 68.91 74.9 85.5 Q 78 105 98 111 Q 109.25 112 114 110 Q 114.3 115.21 117.31 118.24 Q 108.47 120.85 104.92 120.53 Q 96.75 120.72 89.71 117.74 Q 65.85 106.49 65 82 Q 64.37 59.12 97 29 M 123.03 96.52 Q 125.69 93.38 128.27 96.54 Q 136.4 104.37 136.25 110.45 Q 135.69 117.41 128.96 120.14 Q 124.55 121.22 121.98 119.96 Q 115.76 117.41 115.06 110.63 Q 114.33 105.26 122.98 96.5`

@AnimatableExtend(Circle)
function adjustColor(c:number){
  .fill("#"+c.toString(16))
}

const TAG = "LiqD"

@ComponentV2
export struct LiqD{

  @Local s1:Size = {width:0,height:0}
  @Local c1:number = 0

  aboutToAppear(): void {
    const A = "123456"
    cLog.detail(TAG,A)
    cLog.detail(TAG,A)
    setInterval(()=>{
      this.getUIContext().animateTo({duration:2000},()=>{
        this.c1 = Math.floor(Math.random()*4228250625)+1
      })
    },3000)
  }


  build() {
    Stack(){
      RelativeContainer(){
        Circle()
          .size({width:200,height:200})
          .adjustColor(this.c1)
      }
        .layoutWeight(1)
        .foregroundBlurStyle(BlurStyle.Thin)

      Row(){
        Column(){
          Column()
            .backgroundEffect({radius:80,brightness:1.05,saturation:1.1,color:"#00000000"})
            .shadow(ShadowStyle.OUTER_DEFAULT_XS)
            .clipShape(new PathShape({commands:commands}))
            .offset({x:-5})
            .size({width:80,height:80})
        }
        BlurText({
          text:"LiqD",
          fontSize:80
        })
      }
    }
    .id("LiqD")
    .alignContent(Alignment.Center)
    .clip(true)
    .borderRadius(25)
    .backgroundColor(Color.White)
    .size({width:"100%",height:130})
  }

  random(min:number,max:number){
    return Math.random()*(max - min) + min
  }

  rdColor(){
    //Math.floor(Math.random()*4228250625)+1
    const nu = Math.floor(Math.random()*16581375)+1
    return `#${nu.toString(16)}`
  }

}


class AniColor extends String implements AnimatableArithmetic<AniColor>{

  constructor(color:number) {
    super(`#${Math.min(Math.max(color,0),16581375).toString(16)}`)
  }
  plus(rhs: AniColor): AniColor {
    return new AniColor(1)
    // const clamp = (v:number) => Math.min(255, Math.max(0, v))
    // const channels = (hex:string) => hex?.match(/\w\w/g).map(c => parseInt(c, 16))
    //
    // const [r1, g1, b1] = channels(hex1)
    // const [r2, g2, b2] = channels(hex2)
    //
    // return new AniColor(
    //   `#${[ clamp(r1 + r2),
    //     clamp(g1 + g2),
    //     clamp(b1 + b2) ]
    //     .map(n => n.toString(16).padStart(2, '0'))
    //     .join('')}`
    // )
  }

  subtract(rhs: AnimatableArithmetic<AniColor>): AnimatableArithmetic<AniColor> {
    throw new Error("Method not implemented.")
  }

  multiply(scale: number): AnimatableArithmetic<AniColor> {
    throw new Error("Method not implemented.")
  }

  equals(rhs: AnimatableArithmetic<AniColor>): boolean {
    throw new Error("Method not implemented.")
  }

}