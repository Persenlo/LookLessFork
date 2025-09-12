import curves from "@ohos.curves"
import { TextTimeParam } from "../../component/common/time"
import { DragCtrl } from "../../component/DragLayer"
import Show from "../../../Data/Show"
import { deviceInfo } from "@kit.BasicServicesKit"
import WindowUtil from "../../../Util/WindowUtil"
import { AniOverlayCtrl } from "../entry"
import { DeskCtrl } from "../../../Class/DeskCtrl"
import { NodeCtrl } from "../../../Class/NodeCtrl"
import { NavDes } from "../../component/base/NavAnimateBaseV2"
import { Personal } from "../../../Data/Personal"

export interface ComponentOption{
  node:NodeCtrl|undefined
  title:string
  description:string
}


@ComponentV2
export struct ComponentPreview{
  @Param title:string = ""
  @Param nodes:ComponentOption[] = []

  @Event onAdd?:(nodes:NodeCtrl)=>void

  build() {
    NavDes({
      title:this.title,
      content:()=>{this.content()}
    })
  }

  @Builder
  content(){
    Swiper(){
      ForEach(this.nodes,(op:ComponentOption)=>{
        that({ op:op,onAdd:this.onAdd })
      })
    }
    .size({width:"100%",height:"100%"})
    .loop(true)
    .duration(400)
    .indicator(false)
  }


}

@ComponentV2
struct that{
  @Require @Param op:ComponentOption
  @Local node:NodeCtrl|undefined
  @Event onAdd?:(nodes:NodeCtrl)=>void
  title:string = ""
  description:string = ""

  aboutToAppear(): void {
    this.node = this.op.node
    this.title = this.op.title
    this.description = this.op.description
  }

  build() {
    Column(){
      Text(this.title)
        .fontSize(26)
        .fontWeight(500)
      Column(){
        NodeContainer(this.node)
          .id("ComponentPreview"+this.title)
        //.constraintSize({minHeight:400})
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)

      Button(){
        Text("添加")
          .fontSize(24)
          .fontWeight(500)
          .fontColor(Color.White)
      }
      .size({width:"80%",height:45})
      .onClick(()=>{
        if (this.node !== undefined) {
          const re = this.getUIContext().getComponentUtils().getRectangleById("ComponentPreview"+this.title)
          Show.AniOverlay = true
          AniOverlayCtrl.currantNode = this.node
          this.node = undefined
          AniOverlayCtrl.x = re.screenOffset.x
          AniOverlayCtrl.y = re.screenOffset.y + WindowUtil.DisplayHeightPx*(deviceInfo.deviceType !== "phone" ? 0.07 :0.2)
          Show.Sheet = false
          setTimeout(()=>{
            this.getUIContext().animateTo({
              duration:400,
              curve:Personal.springCurve,
              onFinish:()=>{
                const node = AniOverlayCtrl.currantNode
                AniOverlayCtrl.currantNode = undefined
                if (node !== undefined) {
                  node.param.position = {x:0,y:0}
                }
                if (this.onAdd !== undefined) {
                  this.onAdd(node)
                }
                DeskCtrl.deskCurrant.nodes.push(node)
                Show.AniOverlay = false
                DeskCtrl.deskCurrant.save()
              }
            },()=>{
              Show.preview = false
              AniOverlayCtrl.x = (WindowUtil.DisplayWidthPx - this.getUIContext().vp2px(DeskCtrl.deskCurrant.size.width*50))/2
              AniOverlayCtrl.y = (WindowUtil.DisplayHeightPx - this.getUIContext().vp2px(DeskCtrl.deskCurrant.size.height*50))/2
            })
          },100)
        }
      })
    }
    .padding({top:25,bottom:25})
    .size({width:"100%",height:"100%"})
  }
}