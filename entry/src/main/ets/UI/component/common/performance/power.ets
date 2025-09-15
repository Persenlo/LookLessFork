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
import { SymStd } from "../../base/SymStd"

const TAG = "PowerUsage"


@ObservedV2
export class PowerUsageParam extends NodeParam {
  override readonly type: string = "PowerUsage"

  @Trace fontColor:ResourceColor = '#ff000000'
  @Trace barColor:ResourceColor = '#103fb6'

  @Trace isBlur:boolean = true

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

  aboutToAppear(): void {
    PerformanceUtil.start()
    //cLog.error(TAG,`cup ${JSON.stringify(this.param)}`)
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
          .color(this.param.barColor)
          .layoutWeight(1)
        if(PerformanceUtil.pluggedState > 0){
          SymbolGlyph(this.getPluggedTypeIcon(PerformanceUtil.pluggedState)).fontSize(18).fontColor([$r('sys.color.font')]).opacity(0.6).padding({left: 5})
        }
      }
      .alignSelf(ItemAlign.Start)

      Text(PerformanceUtil.power.toFixed(2) + 'W').maxFontSize(40).minFontSize(20).fontWeight(FontWeight.Medium)
        .alignSelf(ItemAlign.Center).maxLines(1).fontColor(this.param.fontColor)

      Row(){
        Text((PerformanceUtil.voltage / 1000000).toFixed(2) + 'V').maxFontSize(18).minFontSize(14).opacity(0.7).layoutWeight(1).textAlign(TextAlign.Start).maxLines(1)
        Text(PerformanceUtil.current + 'mA').maxFontSize(18).minFontSize(14).opacity(0.7).layoutWeight(1).textAlign(TextAlign.End).maxLines(1)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .alignSelf(ItemAlign.End)

    }
    .id(this.param.id)
    .padding({top:10,bottom:10,right:15,left:15})
    .backgroundEffect(this.param.isBlur?Personal.backEffect:undefined)
    .borderRadius(25)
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
  @Local mode:"react"|"color"|"other" = "react"

  @Local _size:Size = {width:1,height:1}

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  timer:number = 0

  aboutToAppear(): void {
    this.param = this.node.param as PowerUsageParam
    this._size = {width:this.param.size.width,height:this.param.size.height}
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
      if ( this.layoutMode == 'b'){
        this.select()
      }

      Row(){
        if (this.mode == "react"){
          this.react()
        }else if (this.mode == "color"){
          this.colors()
        }else if (this.mode == "other"){
          this.others()
        }
      }
      .clip(true)
      .borderRadius(15)
      .backgroundEffect(Personal.backEffect)

      if ( this.layoutMode != 'b'){
        this.select()
      }
    }
    .alignItems(this.toHorizon(this.layoutMode))
  }

  @Builder
  select(){
    Row({space:10}){
      SymStd({
        symbol:$r("sys.symbol.rectangle_4_group_fill"),
        style:"square",
        backColor:this.mode == "react" ? "#27ffffff" : Color.Transparent,
        fontColor:[Color.White],
        OnClick:()=>{
          animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
            this.mode = "react"
          })
        }
      })
      SymStd({
        symbol:$r("sys.symbol.paintpalette_fill"),
        style:"square",
        backColor:this.mode == "color" ? "#25ffffff" : Color.Transparent,
        fontColor:[Color.White],
        OnClick:()=>{
          animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
            this.mode = "color"
          })
        }
      })
      SymStd({
        symbol:$r("sys.symbol.circle_grid_2x2"),
        style:"square",
        backColor:this.mode == "other" ? "#25ffffff" : Color.Transparent,
        fontColor:[Color.White],
        OnClick:()=>{
          animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
            this.mode = "other"
          })
        }
      })
    }
    .padding(10)
    .borderRadius(15)
    .backgroundEffect(Personal.backEffect)
  }

  @Builder
  react(){
    Row({space:5}){
        Column(){
          Text(`宽:`+this._size.width.toFixed(0))
            .text4slider()
          Slider({
            value: this._size.width,
            min:2,
            max:6,
            step:1,
            style: SliderStyle.InSet
          })
            .theSlider()
            .onChange((value: number, mode: SliderChangeMode) => {
              this._size.width = Math.round(value)
              this.param.size = {width:this._size.width,height:this._size.height}
              DeskCtrl.deskCurrant.save()
            })
        }.alignItems(HorizontalAlign.Start)

        Column(){
          Text(`高:`+this._size.height.toFixed(0))
            .text4slider()
          Slider({
            value: this._size.height,
            min:1,
            max:5,
            step:1,
            style: SliderStyle.InSet
          })
            .theSlider()
            .onChange((value: number, mode: SliderChangeMode) => {
              this._size.height = Math.round(value)
              this.param.size = {width:this._size.width,height:this._size.height}
              DeskCtrl.deskCurrant.save()
            })
        }.alignItems(HorizontalAlign.Start)

      }
    .padding(15)
  }

  @Builder
  colors(){
    Row({space:10}){
        Column(){
          Text("字体颜色")
            .text4slider()
          TextInput({placeholder:"HEX颜色字符串",text:(this.param.fontColor??'').toString()})
            .placeholderColor('#59000000')
            .placeholderFont({size:13})
            .fontColor('#59000000')
            .fontSize(14)
            .backgroundColor('#27000000')
            .size({width:130,height:20})
            .borderRadius(15)
            .padding({left:10,right:10,top:0,bottom:0})
            .onChange((str)=>{
              this.param.fontColor = str
              DeskCtrl.deskCurrant.save()
            })
        }.alignItems(HorizontalAlign.Start)

        Column(){
          Text("电量条颜色")
            .text4slider()
          TextInput({placeholder:"HEX颜色字符串",text:(this.param.barColor??"").toString()})
            .placeholderColor('#59000000')
            .placeholderFont({size:13})
            .fontColor('#59000000')
            .fontSize(14)
            .backgroundColor('#27000000')
            .size({width:130,height:20})
            .borderRadius(15)
            .padding({left:10,right:10,top:0,bottom:0})
            .onChange((str)=>{
              this.param.barColor = str
              DeskCtrl.deskCurrant.save()
            })
        }.alignItems(HorizontalAlign.Start)

      }
    .padding(15)
  }

  @Builder
  others(){
    Column(){
      Text(`是否背景模糊`)
        .fontSize(14)
        .fontColor(Color.White)
        .fontWeight(500)
      Toggle({
        isOn: this.param.isBlur,
        type: ToggleType.Switch
      })
        .width(70)
        .onChange((isOn)=>{
          this.param.isBlur = isOn
          DeskCtrl.deskCurrant.save()
        })
    }
    .alignItems(HorizontalAlign.Center)
    .padding(15)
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