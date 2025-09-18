import { PathShape } from "@ohos.arkui.shape"
import { DeskCtrl } from "../../../Class/DeskCtrl"
import { NodeCtrl } from "../../../Class/NodeCtrl"
import Global from "../../../Data/Global"
import Show from "../../../Data/Show"
import { cLog } from "../../../Util/cLog"
import { DragCorner } from "./DragCorner"
import { ConfirmDialog_Builder } from "./theDiaLogs"
import promptAction from "@ohos.promptAction"
import { DragCtrl } from "../../pages/DragLayer"

const TAG = 'ForeDrag'
@ComponentV2
export struct ForeDrag{
  @Param Show:boolean = true
  @Param node:NodeCtrl|undefined = undefined
  @Local Scale:number = 1
  @Local _Show:boolean = true

  theDialogID = 0

  aboutToAppear(): void {
    this.onChange()
  }

  @Monitor("Show")
  onChange(){
    if(this.Show){
      this._Show = true
    }else {
      setTimeout(()=>{
        if(!this.Show){
          this._Show = false
        }
      },200)
    }
  }

  build() {
    if(this._Show) {
      Column(){
          DragCorner({
            angel: 0,
            radius:25
          })
            .gesture(
              LongPressGesture({ repeat: false })
                .onAction((event: GestureEvent) => {
                  cLog.detail(TAG,'press')
                  if (event && this.node!== undefined) {
                    promptAction.openCustomDialog({builder:()=>{this.theDeleteDialog(this.node)}})
                      .then((id)=>{
                        this.theDialogID = id
                      })
                  }
                })
            )
      }
      .size({width:"100%",height:"100%"})
      .alignItems(HorizontalAlign.End)
      .justifyContent(FlexAlign.End)
      //.hitTestBehavior(HitTestMode.Transparent)
      .opacity(this.Show ? 1 : 0)
      .animation({
        duration:300,
        curve: Curve.Friction,
      })
    }
  }

  @Builder
  theDeleteDialog(node:NodeCtrl){
    ConfirmDialog_Builder({
      operation:'删除',
      yesFunc:()=>{
        let index = -1
        let i = 0
        DeskCtrl.deskCurrant.nodes.forEach((n)=>{
          if (n == undefined) {
            DeskCtrl.deskCurrant.nodes.splice(i,1)
            index = i
          }
          i++
        })
        if (index !== -1){
          animateToImmediately({duration:200},()=>{
            DragCtrl.currantNode = undefined
          })
          DeskCtrl.deskCurrant.save()
          promptAction.closeCustomDialog(this.theDialogID)
          promptAction.showToast({message:"删除成功！"})
        }else {
          promptAction.showToast({message:"删除失败！"})
        }
      },
      notFunc:()=>{
        promptAction.closeCustomDialog(this.theDialogID)
      },
      item:"这个组件"
    })
  }
}



