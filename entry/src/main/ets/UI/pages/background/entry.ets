import { DeskCtrl } from "../../../Class/DeskCtrl"
import Global from "../../../Data/Global"
import { ImageUtil } from "../../../Util/imageUtil"
import { ActionBox } from "../../components/base/ActionBox"
import { fileIo as fs } from '@kit.CoreFileKit'
import { cLog } from "../../../Util/cLog"
import promptAction from "@ohos.promptAction"
import { ConfirmDialog_Builder } from "../../components/base/theDiaLogs"
import { deviceInfo } from "@kit.BasicServicesKit"
import WindowUtil from "../../../Util/WindowUtil"
import { Nav } from "../../components/base/NavAnimateBaseV2"
import PathSack from "../../../Data/PathSatck"
import backgroundBlurModifier from "../../effects/backGroundEffect"

const TAG = "Background_Entry"

@ObservedV2
class Back{
  @Trace static pictures:string[] = []
}

@ComponentV2
export struct Background_Entry{

  build() {
    Nav({
      Title:"壁纸",
      pageStack:PathSack.Main,
      Content:this.select,
      PlaceHolder:this.currant
    })
  }

  @Builder
  select(){
    Column({space:10}){
      ActionBox({
        icon:$r('sys.symbol.picture_2'),
        title:"相册",
        check:DeskCtrl.deskCurrant.background.node.type == "Album",
        action:()=>{PathSack.Main.pushPathByName("Background_Album","")}
      })

      ActionBox({
        icon:$r('sys.symbol.camera_mode_slow'),
        title:"水球",
        check:DeskCtrl.deskCurrant.background.node.type == "LiquidFlow",
        action:()=>{PathSack.Main.pushPathByName("Background_LiquidFlow","")}
      })
    }
    .size({width:"100%",height:"100%"})
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  currant(){
    Column(){
      Text("选择你想要的壁纸样式~ヾ(≧▽≦*)o")
        .fontSize(23)
        .fontWeight(500)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}
