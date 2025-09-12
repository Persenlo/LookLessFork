import { netQuality } from "@kit.NetworkBoostKit"
import { batteryInfo, thermal } from "@kit.BasicServicesKit"
import { DeviceInfoUtil, PerformanceUtil } from "./util/InfoUtil"
import { bytesToMBGB } from "./util/ToolsUtil"
import { NodeParam } from "../../../../Class/NodeParam"
import { NodeCtrl } from "../../../../Class/NodeCtrl"
import { MenuLayoutMode } from "../../Menus"
import { DeskCtrl } from "../../../../Class/DeskCtrl"
import { cLog } from "../../../../Util/cLog"

const TAG = "CPUUsage"


@ObservedV2
export class CPUUsageParam extends NodeParam {
  override readonly type: string = "CPUUsage"
  @Trace color:ResourceColor = '#103fb6'

  constructor() {
    super()
    this.size = {width:3,height:3}
  }
}

@Builder
export function CPUUsageBuilder(param:NodeParam) {
  CPUUsage({param:param as CPUUsageParam})
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct CPUUsage{
  @Require @Param param:CPUUsageParam

  @Local minWidth: number = 0

  aboutToAppear(): void {
    PerformanceUtil.start()
    cLog.error(TAG,`cup ${JSON.stringify(this.param)}`)
  }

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
          .colors(this.param.color)
          .startAngle(220)
          .endAngle(140)
          .description(this.descriptionBuilder())

        Text(PerformanceUtil.cpuUsage.toFixed(1) + '%').maxFontSize(45).minFontSize(16).width('50%').textAlign(TextAlign.Center).fontWeight(FontWeight.Medium).maxLines(1).layoutWeight(1)
      }.aspectRatio(1)
    }
    .id(this.param.id)
    .size({width:this.param.size.width*50,height:this.param.size.height*50})
    .onAreaChange((_, newValue)=>{
      this.minWidth = Math.min(new Number(newValue.width).valueOf(), new Number(newValue.height).valueOf())
    })
  }
}

@ComponentV2
export struct CPUUsageMenu {
  @Require @Param node:NodeCtrl
  @Require @Param layoutMode:MenuLayoutMode

  @Local param:CPUUsageParam = this.node.param as CPUUsageParam
  @Local mode:"layout"|"font"|"color"|"other" = "layout"

  @Local _size:number = 0
  @Local _color:ResourceColor = "#34ffffff"

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  timer:number = 0

  aboutToAppear(): void {
    this.param = this.node.param as CPUUsageParam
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
    .alignItems(this.toHorizon(this.layoutMode))
    .onAreaChange((o,n)=>{
     // cLog.detail(TAG,`size: ${JSON.stringify(n)}`)
    })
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