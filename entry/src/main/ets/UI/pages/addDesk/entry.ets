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
import PathSack from "../../../Data/PathSatck"
import { Nav, NavBase } from "../../component/base/NavAnimateBaseV2"
import { CounterBox } from "../../component/base/CounterBox"

const TAG = "AddDesk_Entry"

@ComponentV2
export struct AddDesk_Entry{
  @Local tW:number = 0
  @Local tH:number = 0



  aboutToAppear(): void {
    this.tW = Math.floor(this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)/50)-1
    this.tH = Math.floor(this.getUIContext().px2vp(WindowUtil.DisplayHeightPx)/50)-1
  }


  build() {
    if (WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone"){
      NavBase({
        title:"新建桌面",
        pageStack:PathSack.Main,
        content:()=>{this.phone()},
      })
    }else {
      Nav({
        Title:"新建桌面",
        pageStack:PathSack.Main,
        Content:()=>{this.input()},
        PlaceHolder:()=>{this.currant()}
      })
    }
  }

  @Builder
  phone(){
    Column({space:15}){
      this.currant()
      this.input()
    }
  }

  @Builder
  input(){
    Column({space:15}){
      CounterBox({
        num:this.tW,
        title:"宽度",
        onAdd:()=>{
          this.tW++
        },
        onReduce:()=>{
          this.tW--
        }
      })
      CounterBox({
        num:this.tH,
        title:"高度",
        onAdd:()=>{
          this.tH++
        },
        onReduce:()=>{
          this.tH--
        }
      })
    }
    .size({width:"100%"})
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  currant(){
    Column(){
      Stack(){
        Column()
          .size(this.calP(this.tW*50,this.tH*50))
          .backgroundColor("#40000000")
          .borderRadius(15)
          .borderWidth(2)
          .borderColor($r("app.color.AdaptiveWB_Transparent"))
        Column()
          .size(this.calV(this.tW*50,this.tH*50))
          .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
          .borderRadius(15)
          .borderWidth(2)
          .borderColor($r("app.color.AdaptiveWB_Color"))
      }
      .alignContent(Alignment.Center)
      .layoutWeight(1)
    }
    .padding(15)
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .constraintSize((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")?{maxHeight:250}:undefined)
  }

  calP(vW:number,vH:number):Size{
    let rW = 0 // 手机面
    let rH = 0
    const pW = this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)
    const pH = this.getUIContext().px2vp(WindowUtil.DisplayHeightPx)
    if ( pH > pW) {
      rW = pW/pH * 250
      rH = 250
    }else {
      rW = 250
      rH = pH/pW * 250
    }
    return {width:rW,height:rH}
  }

  calV(vW:number,vH:number):Size{
    let dW = 0 // 桌面
    let dH = 0
    if ( vH > vW) {
      dW = vW/vH * 250
      dH = 250
    }else {
      dW = 250
      dH = vH/vW * 250
    }
    return {width:dW,height:dH}
  }

  cal(vW:number,vH:number){
    let rW = 0
    let rH = 0
    const pW = this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)
    const pH = this.getUIContext().px2vp(WindowUtil.DisplayHeightPx)

    const P = this.calP(vW,vH)
    const V = this.calV(vW,vH)

    if (vW >= pW) {

    }


  }

}
