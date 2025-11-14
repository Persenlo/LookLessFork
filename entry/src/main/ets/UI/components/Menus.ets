import { NodeCtrl } from "../../Class/NodeCtrl"
import { cLog } from "../../Util/cLog"
import { TextTimeMenu } from "./common/time"
import { DragCtrl } from "../pages/DragLayer"
import { BuilderNode, componentUtils} from "@kit.ArkUI"
import WindowUtil from "../../Util/WindowUtil"
import { NodeParam } from "../../Class/NodeParam"
import { ForeDrag } from "./base/ForeDrag"
import { Dot } from '../../Definition/base/Point'
import { Zone } from '../../Definition/base/Zone'
import { CPUUsageMenu } from "./common/performance/cpu"
import { PowerUsageMenu } from "./common/performance/power"

const TAG = "DragMenus"

export type MenuLayoutMode = "t" | "b" | "l" | "r"

const MenuRawSize: Map<string, Size> = new Map([
  ["TextTime", { width: 330, height: 250 } as Size],
  ["CPUUsage", { width: 150, height: 150 } as Size],
  ["PowerUsage", { width: 350, height: 250 } as Size],
  ["CloseApp", { width: 1, height: 1 } as Size],
  ["App", { width: 1, height: 1 } as Size],
  ["Live2D", { width: 1, height: 1 } as Size],
])

@Entry
@ComponentV2
export struct DragMenus {
  @Local w: number = 0
  @Local h: number = 0
  @Local horizon: HorizontalAlign = HorizontalAlign.Center
  @Local vertical: FlexAlign = FlexAlign.Center
  @Local offsets: Edges = {}
  @Local layoutMode: MenuLayoutMode = "t"

  build() {
    Column() {
      if (this.menuAlignInit(DragCtrl.menuShow)) {
        Column() {
          this.that()
        }
        // .backgroundColor("#270041ff")
        .defaultFocus(true)
        .offset(this.offsets)
        .focusable(true)
        .focusOnTouch(true)
        .onBlur(()=>{
          DragCtrl.closeMenu()
        })
      }
    }
    //.backgroundColor("#27ff0000")
    .size({ width: this.w.toString() + 'px', height: this.h.toString() + 'px' })
    .alignItems(this.horizon)
    .justifyContent(this.vertical)
  }

  @Builder
  that() {
    if (DragCtrl.currantNode == undefined) {
    } else if (DragCtrl.currantNode.type == "TextTime") {
      TextTimeMenu({ node: DragCtrl.currantNode, layoutMode: this.layoutMode })
    } else if (DragCtrl.currantNode.type == "Live2D") {
      Column()
        .size({ width: 300, height: 300 })
        .backgroundColor(Color.Pink)
    } else if (DragCtrl.currantNode.type == "CPUUsage") {
      CPUUsageMenu({ node: DragCtrl.currantNode, layoutMode: this.layoutMode })
    } else if (DragCtrl.currantNode.type == "PowerUsage") {
      PowerUsageMenu({ node: DragCtrl.currantNode, layoutMode: this.layoutMode })
    }
  }

  menuAlignInit(show: boolean): boolean {
    if (show == false) {
      return false
    }
    if (DragCtrl.menu == undefined) {
      return false
    }
    if (DragCtrl.currantNode == undefined) {
      return false
    }

    this.offsets = {}
    const s = MenuRawSize.get(DragCtrl.currantNode.type) ?? { width: 0, height: 0 }
    cLog.detail(TAG, `MenuSize: ${JSON.stringify(s)}`)
    this.w = this.getUIContext().vp2px(s.width)
    this.h = this.getUIContext().vp2px(s.height)
    DragCtrl.menu.resize(this.w, this.h)
    // 此函数内统一使用 px 为单位

    // Menu
    const M = MenuRawSize.get(DragCtrl.currantNode.type) ?? { width: 0, height: 0 }
    const Mw = this.getUIContext().vp2px(M.width)
    const Mh = this.getUIContext().vp2px(M.height)
    // 屏幕宽高
    const Dw = WindowUtil.DisplayWidthPx
    const Dh = WindowUtil.DisplayHeightPx
    // 组件宽高位置信息
    const Re = DragCtrl.currantNode.param.rectangle as componentUtils.ComponentInfo
    // 可用区域
    const tR: Zone.rectangle = {
      TL: {
        x: 0,
        y: 0
      },
      BR: {
        x: Dw,
        y: Re.screenOffset.y
      }
    }
    const bR: Zone.rectangle = {
      TL: {
        x: 0,
        y: Re.screenOffset.y + Re.size.height
      },
      BR: {
        x: Dw,
        y: Dh
      }
    }
    const lR: Zone.rectangle = {
      TL: {
        x: 0,
        y: 0
      },
      BR: {
        x: Re.screenOffset.x,
        y: Dh
      }
    }
    const rR: Zone.rectangle = {
      TL: {
        x: Re.screenOffset.x + Re.size.width,
        y: 0
      },
      BR: {
        x: Dw,
        y: Dh
      }
    }
    // 菜单区域
    const sX: number = Re.screenOffset.x
    const sY: number = Re.screenOffset.y
    const cX: number = (Re.size.width - Mw) / 2 + sX
    const cY: number = (Re.size.height - Mh) / 2 + sY
    cLog.detail(TAG, `s: {x:${sX},y:${sY}}` + "\n" + `c: {x:${cX},y:${cY}}`)
    const tMR: Zone.rectangle = {
      TL: {
        x: cX + 1,
        y: sY - Mh + 1
      },
      BR: {
        x: cX + Mw - 1,
        y: sY - 1
      }
    }
    const bMR: Zone.rectangle = {
      TL: {
        x: cX + 1,
        y: sY + Re.size.height + 1
      },
      BR: {
        x: cX + Mw - 1,
        y: sY + Re.size.height + Mh - 1
      }
    }
    const lMR: Zone.rectangle = {
      TL: {
        x: sX - Mw + 1,
        y: cY + 1
      },
      BR: {
        x: sX - 1,
        y: cY + Mh - 1
      }
    }
    const rMR: Zone.rectangle = {
      TL: {
        x: sX + Re.size.width + 1,
        y: cY + 1
      },
      BR: {
        x: sX + Re.size.width + Mw - 1,
        y: cY + Mh - 1
      }
    }

    if (tMR.TL.x < 0 || bMR.TL.x < 0) {
      const delta = -tMR.TL.x + this.getUIContext().vp2px(10)
      tMR.TL.x += delta
      tMR.BR.x += delta
      bMR.TL.x += delta
      bMR.BR.x += delta
    }


    const toTop = () => {
      DragCtrl.menu?.moveWindowTo(tMR.TL.x, tMR.TL.y);
      this.horizon = HorizontalAlign.Center
      this.vertical = FlexAlign.End
      this.offsets = { bottom: 15 }
      this.layoutMode = "t"
    }
    const toLeft = () => {
      DragCtrl.menu?.moveWindowTo(lMR.TL.x, lMR.TL.y);
      DragCtrl.currantNode
      this.horizon = HorizontalAlign.End
      this.vertical = FlexAlign.Center
      this.offsets = { right: 15 }
      this.layoutMode = "l"
    }
    const toRight = () => {
      DragCtrl.menu?.moveWindowTo(rMR.TL.x, rMR.TL.y);
      this.horizon = HorizontalAlign.Start
      this.vertical = FlexAlign.Center
      this.offsets = { left: 10 }
      this.layoutMode = "r"
    }
    const toBottom = () => {
      DragCtrl.menu?.moveWindowTo(bMR.TL.x, bMR.TL.y);
      this.horizon = HorizontalAlign.Center
      this.vertical = FlexAlign.Start
      this.offsets = { top: 15 }
      this.layoutMode = "b"
    }


    if (Zone.contain(tMR, tR, { x: true, y: false })) {
      cLog.detail(TAG, "in TOP !!!")
      toTop()
    } else if (Zone.contain(rMR, rR, { x: true, y: false }) && Zone.contain(lMR, lR, { x: true, y: false })) {
      if (sX > (Dw - sX - Re.size.width)) {
        cLog.detail(TAG, "in Left !!!")
        toLeft()
      } else {
        cLog.detail(TAG, "in Right !!!")
        toRight()
      }
    } else if (Zone.contain(rMR, rR, { x: true, y: false })) {
      cLog.detail(TAG, "in Right !!!")
      toRight()
    } else if (Zone.contain(lMR, lR, { x: true, y: false })) {
      cLog.detail(TAG, "in Left !!!")
      toLeft()
    } else if (Zone.contain(bMR, bR, { x: true, y: false })) {
      cLog.detail(TAG, "in Bottom !!!")
      cLog.detail(TAG, `bMR: ${JSON.stringify(bMR)}` + "\n" + `bR: ${JSON.stringify(bR)}`)
      toBottom()
    } else {
      cLog.detail(TAG, `无法容纳菜单`)
      toTop()
    }


    return show
  }
}

