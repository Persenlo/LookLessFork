import { netQuality } from "@kit.NetworkBoostKit"
import { batteryInfo, thermal } from "@kit.BasicServicesKit"
import { NodeParam } from "../../../Class/NodeParam"
import { curves } from "@kit.ArkUI"
import { DeskCtrl } from "../../../Class/DeskCtrl"

const TAG = "Album"


@ObservedV2
export class AlbumParam extends NodeParam {
  override readonly type: string = "Album"

  @Trace isBack:boolean = true
  @Trace interval:number = 8000

  constructor() {
    super()
  }
}

@Builder
export function AlbumBuilder(param:NodeParam) {
  Album({param:param as AlbumParam})
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct Album{
  @Require @Param param:AlbumParam

  aboutToAppear(): void {}

  build() {
    Swiper(){
      ForEach(DeskCtrl.deskCurrant.background.pictures,(picPath:string)=>{
        Image("file://"+picPath)
          .draggable(false)
          .size({width:"100%",height:"100%"})
      })
    }
    .id(this.param.id)
    .layoutWeight(1)
    .size(this.param.isBack?undefined:{width:this.param.size.width*50,height:this.param.size.height*50})
    .interval(this.param.interval)
    .autoPlay(true)
    .loop(true)
    .duration(400)
    .curve(curves.springMotion(0.560,1.1))
    .indicator(false)

  }
}
