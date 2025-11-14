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
import { Nav, NavDes } from "../../components/base/NavAnimateBaseV2"
import PathSack from "../../../Data/PathSatck"
import backgroundBlurModifier from "../../effects/backGroundEffect"
import { AlbumParam } from "../../components/background/album"
import { NodeCtrl } from "../../../Class/NodeCtrl"
import { SliderBox } from "../../components/base/SliderBox"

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
  @Local param:AlbumParam = new AlbumParam()
 // @Local node:NodeCtrl = new NodeCtrl(this.param)
  @Local edited:boolean = false

  timer:number = 0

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

    if (DeskCtrl.deskCurrant.background.node.param.type == "Album") {
      const p = DeskCtrl.deskCurrant.background.node.param as AlbumParam
      cLog.error(TAG,`pa:${JSON.stringify(this.param)},npa:${JSON.stringify(DeskCtrl.deskCurrant.background.node.param)}`)
      this.param.interval = p.interval??800
    }
  }


  build() {
    NavDes({
      title:"相册",
      content:()=>{this.context()}
    })
  }

  @Builder
  context(){
    Column({space:10}){
      ActionBox({
        icon:$r('sys.symbol.picture_on_square'),
        title:"从图库添加",
        describe:"点击图片以删除",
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

      SliderBox({
        title:"播放时延",
        describe:"当前数值："+this.param.interval.toFixed(0)+"毫秒",
        value:this.param.interval,
        step:100,
        min:500,
        max:100000,
        onchange:(value)=>{
          this.edited = true
          this.param.interval = value
        }
      })

      if (DeskCtrl.deskCurrant.background.node.param.type !== "Album" || this.edited){
        ActionBox({
          icon:$r('sys.symbol.desktop'),
          title:"应用至当前",
          action:()=>{
            DeskCtrl.deskCurrant.background.node = new NodeCtrl(this.param)
            DeskCtrl.deskCurrant.save()
          }
        })
      }

      WaterFlow(){
        ForEach(Back.pictures,(path:string)=>{
          FlowItem(){
            toDelete({path:path,pictures:Back.pictures})
          }
          .constraintSize({maxWidth:deviceInfo.deviceType == "phone"?140:200})
          .margin(5)
        })
      }
      .layoutWeight(1)
      .columnsTemplate(deviceInfo.deviceType == "phone"?'repeat(auto-fill,150)':'repeat(auto-fill,210)')
    }
    .padding({top:20})
    .size({width:"100%",height:"100%"})
  }

}


@ComponentV2
struct toDelete{
  @Require @Param path:string
  @Require @Param pictures:string[]

  @Local de:boolean = false
  theDialogID:number = 0

  build() {
   Stack(){
     Image("file://"+this.path)
       .draggable(false)
       .borderRadius(15)
       .borderWidth(2)
       .layoutWeight(1)
       .foregroundBlurStyle(this.de?BlurStyle.Thin:BlurStyle.NONE)
       .borderColor("#32ffffff")
       .onClick(()=>{
         this.getUIContext().animateTo({duration:300},()=>{
           this.de = !this.de
         })
       })
       // .gesture(
       //   LongPressGesture({ repeat: false })
       //     .onAction((event: GestureEvent) => {
       //       this.getUIContext().animateTo({duration:300},()=>{
       //         this.de = !this.de
       //       })
       //     })
       // )

    if (this.de){
      this.delete()
    }
   }
   .layoutWeight(1)
    .focusable(true)
    .focusOnTouch(true)
  }

  @Builder
  delete(){
    Column(){
      Button({type:ButtonType.Capsule}){
        Text("  删除  ")
          .fontSize(18)
          .fontColor(Color.White)
      }
      .hitTestBehavior(HitTestMode.Block)
      .backgroundColor(Color.Red)
      .padding(7)
      .onClick(()=>{
        promptAction.openCustomDialog({builder:()=>{this.theDeleteDialog()}})
          .then((id)=>{
            this.theDialogID = id
          })
      })
    }
    .hitTestBehavior(HitTestMode.Transparent)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
  }

  @Builder
  theDeleteDialog(){
    ConfirmDialog_Builder({
      operation:'删除',
      yesFunc:()=>{
        fs.unlink(this.path).then(()=>{
          DeskCtrl.deskCurrant.background.pictures.splice(DeskCtrl.deskCurrant.background.pictures.indexOf(this.path),1)
          this.pictures.splice(this.pictures.indexOf(this.path),1)
          promptAction.closeCustomDialog(this.theDialogID)
          promptAction.showToast({message:'删除成功！'})
        }).catch((err:Error)=>{
          promptAction.closeCustomDialog(this.theDialogID)
          promptAction.showToast({message:`删除失败！err：${JSON.stringify(err)}`})
        })
      },
      notFunc:()=>{
        promptAction.closeCustomDialog(this.theDialogID)
      },
      Symbol:$r('sys.symbol.picture'),
      item:"这张图片"
    })
  }

}