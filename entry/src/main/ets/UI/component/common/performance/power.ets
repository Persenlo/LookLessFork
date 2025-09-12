import { netQuality } from "@kit.NetworkBoostKit"
import { batteryInfo, thermal } from "@kit.BasicServicesKit"
import { DeviceInfoUtil, PerformanceUtil } from "./util/InfoUtil"
import { bytesToMBGB } from "./util/ToolsUtil"
import { NodeParam } from "../../../../Class/NodeParam"
import { NodeCtrl } from "../../../../Class/NodeCtrl"
import { MenuLayoutMode } from "../../Menus"
import { DeskCtrl } from "../../../../Class/DeskCtrl"
import { cLog } from "../../../../Util/cLog"
import { Personal } from "../../../../Data/Personal"
import { BlurText } from "blurs"

const TAG = "PowerUsage"


@ObservedV2
export class PowerUsageParam extends NodeParam {
  override readonly type: string = "PowerUsage"
  @Trace color:ResourceColor = '#103fb6'

  constructor() {
    super()
    this.size = {width:4,height:3}
  }
}

@Builder
export function PowerUsageBuilder(param:NodeParam) {
  PowerUsage({param:param as PowerUsageParam})
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct PowerUsage{
  @Require @Param param:PowerUsageParam

  @Local minWidth: number = 0

  aboutToAppear(): void {
    PerformanceUtil.start()
    cLog.error(TAG,`cup ${JSON.stringify(this.param)}`)
  }

  getPluggedTypeIcon(pluggedType: batteryInfo.BatteryPluggedType){
    switch (pluggedType){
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
    Flex({direction: FlexDirection.Column, justifyContent: FlexAlign.SpaceBetween}){
      Row({space: 5}){
        Text(PerformanceUtil.batteryLevel + '%').fontSize(15)
        Progress({
          value: PerformanceUtil.batteryLevel,
          total: 100
        })
          .style({
            strokeWidth: 8
          })
          .color(Personal.ThemeColor)
          .layoutWeight(1)
        if(PerformanceUtil.pluggedState > 0){
          SymbolGlyph(this.getPluggedTypeIcon(PerformanceUtil.pluggedState)).fontSize(18).fontColor([$r('sys.color.font')]).opacity(0.6).padding({left: 5})
        }
      }
      .alignSelf(ItemAlign.Start)

      Text(PerformanceUtil.power.toFixed(2) + 'W').maxFontSize(40).minFontSize(20).fontWeight(FontWeight.Medium)
        .alignSelf(ItemAlign.Center).maxLines(1)

      Row(){
        Text((PerformanceUtil.voltage / 1000000).toFixed(2) + 'V').maxFontSize(18).minFontSize(14).opacity(0.7).layoutWeight(1).textAlign(TextAlign.Start).maxLines(1)
        Text(PerformanceUtil.current + 'mA').maxFontSize(18).minFontSize(14).opacity(0.7).layoutWeight(1).textAlign(TextAlign.End).maxLines(1)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .alignSelf(ItemAlign.End)

    }
    .id(this.param.id)
    .padding(10)
    .backgroundEffect(Personal.backEffect)
    .borderRadius(15)
    .borderWidth(2)
    .borderColor("#27ffffff")
    .size({width:this.param.size.width*50,height:this.param.size.height*50})
  }
}

@ComponentV2
export struct PowerUsageMenu {
  @Require @Param node:NodeCtrl
  @Require @Param layoutMode:MenuLayoutMode

  @Local param:PowerUsageParam = this.node.param as PowerUsageParam
  @Local mode:"layout"|"font"|"color"|"other" = "layout"

  @Local _size:number = 0
  @Local _color:ResourceColor = "#34ffffff"

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  timer:number = 0

  aboutToAppear(): void {
    this.param = this.node.param as PowerUsageParam
    this._color = this.param.color??"#34ffffff"
  }

  toHorizon(mode:MenuLayoutMode):HorizontalAlign{
    switch (mode){
      case "t" : return HorizontalAlign.Center
      case "b" : return HorizontalAlign.Center
      case "l" : return HorizontalAlign.End
      case "r" : return HorizontalAlign.Start
      default :return HorizontalAlign.Center
    }
  }


  build() {
    Column({space:10}){
      Column(){
        Text(`尺寸: ${this._size.toFixed(0)}**`)
          .text4slider()
        Slider({
          value: this._size,
          min:3,
          max:5,
          step:1,
          style: SliderStyle.InSet
        })
          .theSlider()
          .onChange((value: number, mode: SliderChangeMode) => {
            this._size = Math.round(value)
            this.param.size = {width:this._size,height:this._size}
            DeskCtrl.deskCurrant.save()
          })
      }.alignItems(HorizontalAlign.Start)

      Column(){
        Text("颜色")
          .text4slider()
        TextInput({placeholder:"HEX颜色字符串",text:this._color.toString()})
          .placeholderColor('#59000000')
          .placeholderFont({size:13})
          .fontColor('#59000000')
          .fontSize(14)
          .backgroundColor('#27000000')
          .size({width:130,height:20})
          .borderRadius(15)
          .padding({left:10,right:10,top:0,bottom:0})
          .onChange((str)=>{
            this._color = str
            this.param.color = str
            DeskCtrl.deskCurrant.save()
          })
      }.alignItems(HorizontalAlign.Start)
    }
    .padding(10)
    .borderRadius(15)
    .backgroundEffect(Personal.backEffect)
    .alignItems(this.toHorizon(this.layoutMode))
  }

}

@Extend(Text)
function text4slider(){
  .fontSize(14)
  .fontColor(Color.White)
  .fontWeight(500)
  .margin({left:10})
}

@Extend(Slider)
function theSlider(){
  .width(140)
  .blockColor('#ffffffff')
  .trackColor('#27000000')
  .selectedColor('#59000000')
}