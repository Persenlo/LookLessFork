import { netQuality } from "@kit.NetworkBoostKit"
import { batteryInfo, thermal } from "@kit.BasicServicesKit"
import { DeviceInfoUtil, PerformanceUtil } from "./util/InfoUtil"
import { bytesToMBGB } from "./util/ToolsUtil"
import { Personal } from "../../../../Data/Personal"

@ComponentV2
export struct CPUItem{

  @Local minWidth: number = 0

  @Builder
  descriptionBuilder() {
    Text('CPU')
      .maxFontSize(20)
      .minFontSize(14)
      .size({width: '80%', height: '100%'})
      .textAlign(TextAlign.Center)
      .maxLines(1)
      .textOverflow({overflow: TextOverflow.Ellipsis})
  }

  build() {
    Row(){
      Stack(){
        Gauge({
          min: 0,
          max: 100,
          value: PerformanceUtil.cpuUsage
        })
          .strokeWidth(Math.max(5, Math.min(20, this.minWidth / 15)))
          .colors(Personal.ThemeColor)
          .startAngle(220)
          .endAngle(140)
          .description(this.descriptionBuilder())

        Text(PerformanceUtil.cpuUsage.toFixed(1) + '%').maxFontSize(45).minFontSize(16).width('50%').textAlign(TextAlign.Center).fontWeight(FontWeight.Medium).maxLines(1).layoutWeight(1)
      }.aspectRatio(1)
    }.onAreaChange((_, newValue)=>{
      this.minWidth = Math.min(new Number(newValue.width).valueOf(), new Number(newValue.height).valueOf())
    })
  }
}

@ComponentV2
export struct PowerItem{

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

    }.width('100%').height(200)
  }
}

@ComponentV2
export struct TemperatureItem{

  getThermalString(thermalLevel: thermal.ThermalLevel){
    switch (thermalLevel){
      case thermal.ThermalLevel.COOL:
        return '低温'
      case thermal.ThermalLevel.NORMAL:
        return '正常'
      case thermal.ThermalLevel.WARM:
        return '温热'
      case thermal.ThermalLevel.HOT:
        return '热'
      case thermal.ThermalLevel.OVERHEATED:
        return '过热'
      case thermal.ThermalLevel.WARNING:
        return '警告'
      case thermal.ThermalLevel.EMERGENCY:
        return '紧急'
      case thermal.ThermalLevel.ESCAPE:
        return '要爆炸了'
      default:
        return '未知'
    }
  }

  build() {
    Flex({justifyContent: FlexAlign.SpaceBetween, alignItems: ItemAlign.Center}){
      Text(PerformanceUtil.temperature / 10 + '℃').maxFontSize(30).minFontSize(20).fontWeight(FontWeight.Medium)
      Text(this.getThermalString(PerformanceUtil.thermalLevel)).fontSize(18).fontWeight(FontWeight.Medium).fontColor(PerformanceUtil.thermalLevel > 3? $r('sys.color.warning'): $r('sys.color.font')).opacity(0.6)
    }
  }
}

@ComponentV2
export struct MemItem{

  build() {
    Column({space: 7}){
      Column(){
        Row(){
          Text('RAM').fontSize(18).fontWeight(FontWeight.Medium)
          Text(bytesToMBGB(parseInt((DeviceInfoUtil.totalRAM - PerformanceUtil.availableRAM).toString()) * 1000) + '/' + bytesToMBGB(parseInt(DeviceInfoUtil.totalRAM.toString()) * 1000)).maxFontSize(16).minFontSize(12).width('70%').maxLines(1).textAlign(TextAlign.End)
        }.justifyContent(FlexAlign.SpaceBetween).alignItems(VerticalAlign.Bottom).width('100%')
        Row({space: 5}){
          Text((parseInt((DeviceInfoUtil.totalRAM - PerformanceUtil.availableRAM).toString()) /  parseInt(DeviceInfoUtil.totalRAM.toString()) * 100).toFixed(1) + '%').fontSize(14).opacity(0.7)
          Progress({
            value: parseInt((DeviceInfoUtil.totalRAM - PerformanceUtil.availableRAM).toString()) / 1000,
            total: parseInt(DeviceInfoUtil.totalRAM.toString()) / 1000
          })
            .layoutWeight(1)
            .style({
              strokeWidth: 8
            })
            .color(Personal.ThemeColor)
        }
      }

      Column(){
        Row(){
          Text('ROM').fontSize(18).fontWeight(FontWeight.Medium)
          Text(bytesToMBGB(DeviceInfoUtil.freeROM) + '/' + bytesToMBGB(DeviceInfoUtil.totalROM)).maxFontSize(16).minFontSize(12).width('70%').maxLines(1).textAlign(TextAlign.End)
        }.justifyContent(FlexAlign.SpaceBetween).alignItems(VerticalAlign.Bottom).width('100%')
        Row({space: 5}){
          Text(((1 - DeviceInfoUtil.freeROM / DeviceInfoUtil.totalROM) * 100).toFixed(1) + '%').fontSize(14).opacity(0.7)
          Progress({
            value: DeviceInfoUtil.freeROM / 1000000,
            total: DeviceInfoUtil.totalROM / 1000000
          })
            .layoutWeight(1)
            .style({
              strokeWidth: 8
            })
            .color(Personal.ThemeColor)
        }
      }
    }
  }
}

@ComponentV2
export struct NetworkItem{

  @Local upSpeed: number = 0
  @Local downSpeed: number = 0
  @Local isWifi: boolean = true

  aboutToAppear(): void {
    netQuality.on('netQosChange', (info)=>{
      this.upSpeed = info[0]?.linkUpRate
      this.downSpeed = info[0]?.linkDownRate
      this.isWifi = (info[0]?.pathType == netQuality.PathType.WIFI_PRIMARY || info[0]?.pathType == netQuality.PathType.WIFI_SECONDARY)
    })
  }

  aboutToDisappear(): void {
    netQuality.off('netQosChange')
  }

  build() {
    Row({space: 10}){
      Column({space: 5}){
        Row({space: 5}){
          SymbolGlyph($r('sys.symbol.chevron_up')).fontColor([$r('sys.color.font')]).fontSize(18).opacity(0.8)
          Text((bytesToMBGB(this.upSpeed) ?? '0KB') + 'ps').fontSize(17)
        }

        Row({space: 5}){
          SymbolGlyph($r('sys.symbol.chevron_down')).fontColor([$r('sys.color.font')]).fontSize(18).opacity(0.8)
          Text((bytesToMBGB(this.downSpeed) ?? '0KB') + 'ps').fontSize(17)
        }
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)

      SymbolGlyph(this.isWifi? $r('sys.symbol.wifi'): $r('sys.symbol.signal')).fontSize(25).fontColor([$r('sys.color.font')]).padding(5).opacity(0.8)
    }.width('100%').justifyContent(FlexAlign.SpaceBetween)
  }
}