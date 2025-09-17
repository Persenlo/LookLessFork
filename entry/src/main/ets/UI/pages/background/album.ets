import { DeskCtrl } from "../../../Class/DeskCtrl"
import Global from "../../../Data/Global"
import { ImageUtil } from "../../../Util/imageUtil"
import { ActionBox } from "../../component/base/ActionBox"
import { fileIo as fs } from '@kit.CoreFileKit'
import { cLog } from "../../../Util/cLog"
import promptAction from "@ohos.promptAction"
import { ConfirmDialog_Builder } from "../../component/base/theDiaLogs"
import { deviceInfo } from "@kit.BasicServicesKit"
import WindowUtil from "../../../Util/WindowUtil"
import { Nav, NavDes } from "../../component/base/NavAnimateBaseV2"
import PathSack from "../../../Data/PathSatck"
import backgroundBlurModifier from "../../Effect/backGroundEffect"
import { AlbumParam } from "../../component/background/album"
import { NodeCtrl } from "../../../Class/NodeCtrl"

const TAG = "Background_Album"

@Builder
export function Background_AlbumBuilder(){
  Background_Album()
}

@ObservedV2
class Back{
  @Trace static pictures:string[] = []
}

@ComponentV2
export struct Background_Album{

  aboutToAppear(): void {
    Back.pictures = []
    if (!fs.accessSync(DeskCtrl.deskCurrant.path+"Pictures")) {
      cLog.detail(TAG,`12121: ${DeskCtrl.deskCurrant.path+"Pictures"}`)
      fs.mkdirSync(DeskCtrl.deskCurrant.path+"Pictures")
    }
    const list = fs.listFileSync(DeskCtrl.deskCurrant.path+"Pictures")
    cLog.info(TAG,`pics: ${JSON.stringify(list)}`)
    list.forEach((str)=>{
      Back.pictures.push(DeskCtrl.deskCurrant.path+`Pictures/${str}`)
    })
  }

  build() {
    NavDes({
      title:"相册",
      content:this.context
    })
  }

  @Builder
  context(){
    Column({space:10}){

      if (DeskCtrl.deskCurrant.background.node.param.type !== "Album"){
        ActionBox({
          icon:$r('sys.symbol.desktop'),
          title:"应用至当前",
          action:()=>{
            DeskCtrl.deskCurrant.background.node = new NodeCtrl(new AlbumParam())
            DeskCtrl.deskCurrant.save()
          }
        })
      }

      ActionBox({
        icon:$r('sys.symbol.picture_on_square'),
        title:"从图库添加",
        action:()=>{``
          ImageUtil.get5ImagesFromPicker(DeskCtrl.deskCurrant.path+"Pictures/",(paths,err)=>{
            if (paths!==undefined) {
              paths.forEach((path)=>{
                DeskCtrl.deskCurrant.background.pictures.push(path)
                Back.pictures.push(path)
              })
              promptAction.showToast({message:"导入成功！"})
            }
          })
        }
      })

      WaterFlow(){
        ForEach(Back.pictures,(path:string)=>{
          FlowItem(){
            Image("file://"+path)
              .draggable(false)
              .borderRadius(15)
              .borderWidth(2)
              .borderColor("#32ffffff")
          }
          .constraintSize({maxWidth:deviceInfo.deviceType == "phone"?140:200})
          .margin(5)
          .bindContextMenu(this.deleteMenu(path),ResponseType.LongPress,{
            placement:Placement.BottomRight,
            backgroundBlurStyle:BlurStyle.Thin
          })
        })
      }
     // .size({width:"100%",height:"100%"})
      .layoutWeight(1)
      .columnsTemplate(deviceInfo.deviceType == "phone"?'repeat(auto-fill,150)':'repeat(auto-fill,210)')
    }
    .padding({top:20})
    .size({width:"100%",height:"100%"})
  }

  @Builder
  deleteMenu(path:string){
    deleteMenu({path:path,pictures:Back.pictures})
  }
}


@ComponentV2
struct deleteMenu{
  @Require @Param path:string
  @Require @Param pictures:string[]

  build() {
    Column(){
      Text("删除")
        .fontSize(19)
        .margin({right:15,left:15,top:7,bottom:7})
    }
    .onClick(()=>{
      cLog.error(TAG,"99999")
      fs.unlinkSync(this.path)
      DeskCtrl.deskCurrant.background.pictures.splice(DeskCtrl.deskCurrant.background.pictures.indexOf(this.path),1)
      this.pictures.splice(this.pictures.indexOf(this.path),1)
    })
  }

}