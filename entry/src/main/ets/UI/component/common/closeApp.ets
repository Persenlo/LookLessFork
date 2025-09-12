import { netQuality } from "@kit.NetworkBoostKit"
import { batteryInfo, thermal } from "@kit.BasicServicesKit"
import { DeviceInfoUtil, PerformanceUtil } from "./performance/util/InfoUtil"
import { bytesToMBGB } from "./performance/util/ToolsUtil"
import { NodeParam } from "../../../Class/NodeParam"
import { NodeCtrl } from "../../../Class/NodeCtrl"
import { DeskCtrl } from "../../../Class/DeskCtrl"
import { cLog } from "../../../Util/cLog"
import { Personal } from "../../../Data/Personal"
import { BlurText } from "blurs"
import { XRelativeAlignRules } from "../../../Util/XRelativeAlignRules"
import { XContext } from "../../../Util/XContext"

const TAG = "PowerUsage"


@ObservedV2
export class CloseAppUsageParam extends NodeParam {
  override readonly type: string = "CloseAppUsage"
  @Trace color: ResourceColor = '#103fb6'

  constructor() {
    super()
    this.size = { width: 4, height: 1.5 }
  }
}

@Builder
export function CloseAppUsageBuilder(param: NodeParam) {
  CloseAppUsage({ param: param as CloseAppUsageParam })
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct CloseAppUsage {
  @Require @Param param: CloseAppUsageParam
  @Local minWidth: number = 0

  aboutToAppear(): void {
    PerformanceUtil.start()
    cLog.error(TAG, `cup ${JSON.stringify(this.param)}`)
  }

  getPluggedTypeIcon(pluggedType: batteryInfo.BatteryPluggedType) {
    switch (pluggedType) {
      case batteryInfo.BatteryPluggedType.AC:
        return $r('sys.symbol.bolt_1')
      case batteryInfo.BatteryPluggedType.WIRELESS:
        return $r('sys.symbol.bolt_1_wave_2')
      case batteryInfo.BatteryPluggedType.USB:
        return $r('sys.symbol.wired_projection')
      default:
        return undefined
    }
  }

  build() {
    RelativeContainer() {
      SymbolGlyph($r('sys.symbol.house_fill'))
        .fontSize(80)
        .fontColor([Personal.ThemeColor])
        .alignRules(XRelativeAlignRules.bottomStart())
        .offset({ x: -10, y: 10 })
        .opacity(0.1)
      Row() {
        Text('一键退出')
          .fontSize(18)
          .fontWeight('bold')

        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.house_fill'))
            .fontSize(20)
            .fontColor([Color.White])
        }
        .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
        .backgroundColor(Personal.ThemeColor)
        .width(40)
        .height(40)
      }
      .alignRules(XRelativeAlignRules.center())
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    .id(this.param.id)
    .padding(10)
    .backgroundEffect(Personal.backEffect)
    .borderRadius(15)
    .borderWidth(2)
    .borderColor("#27ffffff")
    .size({ width: this.param.size.width * 50, height: this.param.size.height * 50 })
    .clip(true)
    .onClick(() => {
      XContext.kill();
    })
  }
}

@Extend(Text)
function text4slider() {
  .fontSize(14)
  .fontColor(Color.White)
  .fontWeight(500)
  .margin({ left: 10 })
}

@Extend(Slider)
function theSlider() {
  .width(140)
  .blockColor('#ffffffff')
  .trackColor('#27000000')
  .selectedColor('#59000000')
}