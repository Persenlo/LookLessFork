import { deviceInfo } from "@kit.BasicServicesKit"
import WindowUtil from "../../../Util/WindowUtil"
import PathSack from "../../../Data/PathSatck"
import { Nav, NavBase } from "../../components/base/NavAnimateBaseV2"
import { CounterBox } from "../../components/base/CounterBox"
import { ActionBox } from "../../components/base/ActionBox"
import { ConfirmBox } from "../../components/base/ConfirmBox"
import { Desktop } from "../../../Class/Desktop"
import Global from "../../../Data/Global"
import Show from "../../../Data/Show"

const TAG = "AddDesk_Entry"

@ComponentV2
export struct AddDesk_Entry {
  @Local initDeviceViewWidth: number = 0
  @Local initDeviceViewHeight: number = 0
  @Local currDeviceViewWidth: number = 0
  @Local currDeviceViewHeight: number = 0

  aboutToAppear(): void {
    this.initDeviceViewWidth =
      this.currDeviceViewWidth = Math.floor(this.getUIContext().px2vp(WindowUtil.DisplayWidthPx) / 50) - 1;
    this.initDeviceViewHeight =
      this.currDeviceViewHeight = Math.floor(this.getUIContext().px2vp(WindowUtil.DisplayHeightPx) / 50) - 1;
  }

  build() {
    if (WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone") {
      NavBase({
        title: "新建桌面",
        pageStack: PathSack.Main,
        content: () => {
          this.phone()
        },
      })
    } else {
      Nav({
        Title: "新建桌面",
        pageStack: PathSack.Main,
        Content: () => {
          this.input()
        },
        PlaceHolder: () => {
          this.currant()
        }
      })
    }
  }

  @Builder
  phone() {
    Column({ space: 15 }) {
      this.currant()
      this.input()
    }
  }

  @Builder
  input() {
    Column({ space: 15 }) {
      CounterBox({
        num: this.currDeviceViewWidth,
        title: "宽度",
        onAdd: () => {
          this.currDeviceViewWidth++
        },
        onReduce: () => {
          this.currDeviceViewWidth--
        }
      })
      CounterBox({
        num: this.currDeviceViewHeight,
        title: "高度",
        onAdd: () => {
          this.currDeviceViewHeight++
        },
        onReduce: () => {
          this.currDeviceViewHeight--
        }
      })
      ConfirmBox({
        title:"确定",
        action:()=>{
          const desk = new Desktop()
          desk.size = { width: this.currDeviceViewWidth, height: this.currDeviceViewHeight }
          desk.save()
          Show.Sheet = false
          animateToImmediately({duration:200},()=>{
            Global.deskTops.push(desk)
          })
        }
      })
    }
    .size({ width: "100%" })
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  currant() {
    Column() {
      Stack() {
        Column()
          .size(this.calDeviceSize())
          .backgroundColor("#40000000")
          .borderRadius(15)
          .borderWidth(2)
          .borderColor($r("app.color.AdaptiveWB_Transparent"))
        Column()
          .size(this.calDesktopSize())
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
    .constraintSize((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone") ? { maxHeight: 250 } :
      undefined)
  }

  calDeviceSize(): Size {
    let rW = 0 // 手机面
    let rH = 0
    const pW = this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)
    const pH = this.getUIContext().px2vp(WindowUtil.DisplayHeightPx)
    if (pH > pW) {
      rW = pW / pH * 250
      rH = 250
    } else {
      rW = 250
      rH = pH / pW * 250
    }
    return { width: rW, height: rH }
  }

  calDesktopSize(): Size {
    let unitLen = 0;
    let rW = 0 // 手机面
    let rH = 0
    const pW = this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)
    const pH = this.getUIContext().px2vp(WindowUtil.DisplayHeightPx)
    if (pH > pW) {
      rW = pW / pH * 250
      rH = 250
      unitLen = 250 / this.initDeviceViewHeight;
    } else {
      rH = pH / pW * 250
      rW = 250
      unitLen = 250 / this.initDeviceViewWidth;
    }
    rW += (this.currDeviceViewWidth - this.initDeviceViewWidth) * unitLen;
    rH += (this.currDeviceViewHeight - this.initDeviceViewHeight) * unitLen;
    return { width: rW, height: rH }
  }
}
