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
import { DeskCtrl } from "../../../Class/DeskCtrl"

const TAG = "Setting_Entry"

@ComponentV2
export struct Setting_Entry {

  aboutToAppear(): void {

  }

  build() {
    Nav({
      Title: "设置",
      pageStack: PathSack.Main,
      Content: () => {
        this.content()
      },
      PlaceHolder: () => {
        this.lay()
      }
    })
  }


  @Builder
  content() {
    Column({ space: 15 }) {
      // ActionBox({
      //   title:"个性化",
      //   icon:$r("sys.symbol.brush_fill"),
      //   describe:"显示方向等",
      //   action:()=>{
      //     PathSack.Main.pop()
      //     PathSack.Main.pushPathByName("Personal_Entry",'')
      //   }
      // })

      ActionBox({
        title:"其他",
        icon:$r("sys.symbol.mask_badge_nosign"),
        describe:"运行日志等",
        action:()=>{
          PathSack.Main.pop()
          PathSack.Main.pushPathByName("Setting_Other",'')
        }
      })

      ActionBox({
        title:"关于",
        icon:$r("sys.symbol.info_circle"),
        action:()=>{
          PathSack.Main.pop()
          PathSack.Main.pushPathByName("Setting_About",'')
        }
      })
    }
    .size({ width: "100%" })
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  lay() {
    Column() {

    }
    .padding(15)
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }

}
