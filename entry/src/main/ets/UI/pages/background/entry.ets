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
import { Nav } from "../../component/base/NavAnimateBaseV2"
import PathSack from "../../../Data/PathSatck"
import backgroundBlurModifier from "../../Effect/backGroundEffect"

const TAG = "Background_Entry"

@ObservedV2
class Back{
  @Trace static pictures:string[] = []
}

@ComponentV2
export struct Background_Entry{

  build() {
    if (WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone"){
      Column({space:10}){
        ActionBox({
          icon:$r('sys.symbol.picture_on_square'),
          title:"从图库添加",
          action:()=>{``
            ImageUtil.get5ImagesFromPicker(DeskCtrl.deskCurrant.path+"Pictures/",(paths,err)=>{
              promptAction.showToast({message:"导入成功！"})
              if (paths!==undefined) {
                paths.forEach((path)=>{
                  DeskCtrl.deskCurrant.background.pictures.push(path)
                  Back.pictures.push(path)
                })
              }
            })
          }
        })
        this.currant()
      }
      .padding({top:20})
      .attributeModifier(backgroundBlurModifier)
      .size({width:"100%",height:"100%"})
    }else {
      Nav({
        Title:"壁纸",
        pageStack:PathSack.Main,
        Content:this.select,
        PlaceHolder:this.currant
      })
    }
  }

  @Builder
  select(){
    Column(){
      ActionBox({
        icon:$r('sys.symbol.picture_on_square'),
        title:"从图库添加",
        action:()=>{``
          ImageUtil.get5ImagesFromPicker(DeskCtrl.deskCurrant.path+"Pictures/",(paths,err)=>{
            promptAction.showToast({message:"导入成功！"})
            if (paths!==undefined) {
              paths.forEach((path)=>{
                DeskCtrl.deskCurrant.background.pictures.push(path)
                Back.pictures.push(path)
              })
            }
          })
        }
      })
    }
    .size({width:"100%",height:"100%"})
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  currant(){
    PicFlow()
  }
}


@ComponentV2
struct PicFlow{
  theDialogID:number = 0

  aboutToAppear(): void {
    Back.pictures = []
    const list = fs.listFileSync(DeskCtrl.deskCurrant.path+"Pictures")
    cLog.info(TAG,`pics: ${JSON.stringify(list)}`)
    list.forEach((str)=>{
      Back.pictures.push(DeskCtrl.deskCurrant.path+`Pictures/${str}`)
    })
  }

  build() {
    Column(){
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
      .size({width:"100%",height:"100%"})
      .columnsTemplate(deviceInfo.deviceType == "phone"?'repeat(auto-fill,150)':'repeat(auto-fill,210)')
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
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
  theDialogID:number = 0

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