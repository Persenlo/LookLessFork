import { Blurs, BlurText } from "blurs";
import { ForeDrag } from "../base/ForeDrag";
import { NodeCtrl } from "../../../Class/NodeCtrl";
import { NodeParam } from "../../../Class/NodeParam";
import { cLog } from "../../../Util/cLog";
import { SymStd } from "../base/SymStd";
import { Personal } from "../../../Data/Personal";
import { MenuLayoutMode } from "../Menus";
import { SolarDay } from "tyme4oh";
import { DeskCtrl } from "../../../Class/DeskCtrl";

const TAG = "TextTime"


export interface customOptions {
  timeMuti:number
  dateMuti:number

  hourAlign:AlignRuleOption
  minuteAlign:AlignRuleOption
  solarAlign:AlignRuleOption
  lunarAlign:AlignRuleOption
  weekAlign:AlignRuleOption
  signatureAlign:AlignRuleOption
  pointAlign:AlignRuleOption
}

@ObservedV2
export class TextTimeParam extends NodeParam {
  override readonly type: string = "TextTime"

  @Trace style:string = 'Horizon_mess:2'
  @Trace fontSize:number = 25
  @Trace font:string = "default"
  @Trace signature:string = ''
  @Trace effect:BackgroundEffectOptions = {radius:0,saturation:1.3,brightness:1.4,color:"#34ffffff"}//{radius:40,saturation:1.3,brightness:1.4,color:"#34ffffff"}
  @Trace custom:customOptions|undefined = undefined

  constructor(style?:string) {
    super()
    this.style = style??'Horizon_mess:2'
  }
}

@Builder
export function TextTimeParamBuilder(param:NodeParam) {
  TextTime_({param:param as TextTimeParam})
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct TextTime_{
  @Require @Param param:TextTimeParam

  @Local update:number = 0
  @Local style:string = ''

  @Local timeMuti:number = 7
  @Local dateMuti:number = 1

  @Local hourAlign:AlignRuleOption = {}
  @Local minuteAlign:AlignRuleOption = {}
  @Local solarAlign:AlignRuleOption = {}
  @Local lunarAlign:AlignRuleOption = {}
  @Local weekAlign:AlignRuleOption = {}
  @Local signatureAlign:AlignRuleOption = {}
  @Local pointAlign:AlignRuleOption = {}

  lunarStr:string = ''

  aboutToAppear(): void {
    cLog.detail(TAG,`TextTimeContent init`)
    const now = new Date(Date.now())
    const solar = SolarDay.fromYmd(now.getFullYear(),time.Month(),time.Day())
    this.lunarStr = solar.getLunarDay().toString().split("年")[1]
    setInterval(()=>{
      this.update++
    },1000)
    this.onStyleChange()
  }

  @Monitor("param.style","param.custom")
  onStyleChange(){
    this.hourAlign = {}
    this.minuteAlign = {}
    this.weekAlign = {}
    this.solarAlign = {}
    this.lunarAlign = {}
    this.signatureAlign = {}
    this.pointAlign = {}
    this.timeMuti = 7
    this.dateMuti = 1
    const pa = this.param.style.split(":")
    this.style = pa[0]
    this.toAlign(pa[0])
    this.toSize(pa[0],Number(pa[1]))
  }

  toAlign(style:string){
    switch (style){
      case "custom" : this.custom();break
      case "Vertical_text2bottom" : this.Vertical_text2bottom();break
      case "Vertical_text2middle" : this.Vertical_text2middle();break
      case "Horizon_normal" : this.Horizon_normal();break
      case "Horizon_mutiple" : this.Horizon_mutiple();break
      case "Horizon_timeAndDate" : this.Horizon_timeAndDate();break
      case "Horizon_date2left" : this.Horizon_date2left();break
      case "Horizon_dateInTime" : this.Horizon_dateInTime();break
      case "Horizon_mess" : this.Horizon_mess();break
    }
  }

  toSize(style:string,size:number){
    switch (style){
      case "custom" :
        this.dateMuti = this.param.custom?.dateMuti??1
        this.timeMuti = this.param.custom?.timeMuti??7
        break
      case "Vertical_text2bottom" :
        if (size == 1) {
          this.param.size = {width:3,height:4}
          this.param.fontSize = 12
          this.timeMuti = 6
        }
        if (size == 2) {
          this.param.size = {width:3,height:6}
          this.param.fontSize = 15
          this.timeMuti = 7
        }
        if (size == 3) {
          this.param.size = {width:5,height:9}
          this.param.fontSize = 25
        }
        break
      case "Vertical_text2middle" :
        if (size == 1) {
          this.param.size = {width:3,height:4}
          this.param.fontSize = 13
          this.timeMuti = 6
        }
        if (size == 2) {
          this.param.size = {width:4,height:7}
          this.param.fontSize = 20
        }
        if (size == 3) {
          this.param.size = {width:5,height:9}
          this.param.fontSize = 25
        }
        break
      case "Horizon_normal" :
        if (size == 1) {
          this.param.size = {width:4,height:2}
          this.param.fontSize = 12
          this.timeMuti = 5
        }
        if (size == 2) {
          this.param.size = {width:6,height:3}
          this.param.fontSize = 14
        }
        if (size == 3) {
          this.param.size = {width:10,height:5}
          this.param.fontSize = 25
        }
        break
      case "Horizon_mutiple" :
        if (size == 1) {
          this.param.size = {width:4,height:2}
          this.param.fontSize = 12
          this.timeMuti = 5
        }
        if (size == 2) {
          this.param.size = {width:6,height:3}
          this.param.fontSize = 14
        }
        if (size == 3) {
          this.param.size = {width:10,height:5}
          this.param.fontSize = 25
        }
        break
      case "Horizon_timeAndDate" :
        if (size == 1) {
          this.param.size = {width:5,height:3}
          this.param.fontSize = 18
          this.dateMuti = 3
          this.timeMuti = 3
        }
        if (size == 2) {
          this.param.size = {width:7,height:4}
          this.param.fontSize = 25
          this.dateMuti = 3
          this.timeMuti = 3
        }
        if (size == 3) {
          this.param.size = {width:9,height:5}
          this.param.fontSize = 35
          this.dateMuti = 2.5
          this.timeMuti = 2.5
        }
        break
      case "Horizon_date2left" :
        if (size == 1) {
          this.param.size = {width:4,height:2}
          this.param.fontSize = 12
          this.timeMuti = 5
        }
        if (size == 2) {
          this.param.size = {width:7,height:4}
          this.param.fontSize = 20
          this.dateMuti = 2
          this.timeMuti = 6
        }
        if (size == 3) {
          this.param.size = {width:10,height:6}
          this.param.fontSize = 25
          this.dateMuti = 2
          this.timeMuti = 7
        }
        break
      case "Horizon_dateInTime" :
        if (size == 1) {
          this.param.size = {width:5,height:2}
          this.param.fontSize = 12
          this.timeMuti = 6
        }
        if (size == 2) {
          this.param.size = {width:6,height:3}
          this.param.fontSize = 16
          this.timeMuti = 6
        }
        if (size == 3) {
          this.param.size = {width:9,height:4}
          this.param.fontSize = 24
          this.timeMuti = 6
        }
        break
      case "Horizon_mess" :
        if (size == 1) {
          this.param.size = {width:3,height:3}
          this.param.fontSize = 12
          this.dateMuti = 2
          this.timeMuti = 5
        }
        if (size == 2) {
          this.param.size = {width:6,height:6}
          this.param.fontSize = 25
          this.dateMuti = 2
          this.timeMuti = 5
        }
        if (size == 3) {
          this.param.size = {width:9,height:8}
          this.param.fontSize = 30
          this.dateMuti = 2
          this.timeMuti = 6
        }
        break
    }
  }

  custom(){
    this.hourAlign = this.param.custom?.hourAlign??{}
    this.minuteAlign = this.param.custom?.minuteAlign??{}
    this.solarAlign = this.param.custom?.solarAlign??{}
    this.lunarAlign = this.param.custom?.lunarAlign??{}
    this.weekAlign = this.param.custom?.weekAlign??{}
    this.signatureAlign = this.param.custom?.signatureAlign??{}
    this.pointAlign = this.param.custom?.pointAlign??{}
  }

  Vertical_text2bottom(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'middle': { 'anchor': '__container__', 'align': HorizontalAlign.Center }
    }
    this.minuteAlign = {
      'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
      'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
    }
    if (this.param.signature.length > 0) {
      this.solarAlign = {
        'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
        'right': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.Start }
      }
      this.weekAlign = {
        'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }
      this.lunarAlign = {
        'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.End }
      }
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }
    }else {
      this.solarAlign = {
        'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
        'right': { 'anchor': 'Y', 'align': HorizontalAlign.Start }
      }
      this.weekAlign = {
        'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'Y', 'align': HorizontalAlign.End }
      }
      this.lunarAlign = {
        'top': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }
    }

  }

  Vertical_text2middle(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'middle': { 'anchor': '__container__', 'align': HorizontalAlign.Center }
    }

    if (this.param.signature.length > 0) {
      this.weekAlign = {
        'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.Center }
      }
      this.solarAlign = {
        'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
        'right': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.Start }
      }
      this.lunarAlign = {
        'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.End }
      }
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }
      this.minuteAlign = {
        'top': { 'anchor': 'TextTimeContent_signature', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }
    }
    else {
      this.weekAlign = {
        'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'Y', 'align': HorizontalAlign.End }
      }
      this.solarAlign = {
        'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
        'right': { 'anchor': 'Y', 'align': HorizontalAlign.Start }
      }
      this.lunarAlign = {
        'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }
      this.minuteAlign = {
        'top': { 'anchor': 'TextTimeContent_lunar', 'align': VerticalAlign.Bottom },
        'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
      }

    }

  }

  Horizon_normal(){
    this.pointAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
    }
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'right': { 'anchor': 'TextTimeContent_point', 'align': HorizontalAlign.Start }
    }
    this.minuteAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_point', 'align': HorizontalAlign.End }
    }
    this.solarAlign = {
      'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
      'right': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.Start }
    }
    this.weekAlign = {
      'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
      'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
    }
    this.lunarAlign = {
      'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.End }
    }
    this.signatureAlign = {
      'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
      'middle': { 'anchor': 'Y', 'align': HorizontalAlign.Center }
    }
  }

  Horizon_mutiple(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
    }
    this.pointAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.End }
    }
    this.minuteAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_point', 'align': HorizontalAlign.End }
    }
    this.solarAlign = {
      'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.Start }
    }
    this.weekAlign = {
      'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.End }
    }
    if (this.param.signature.length > 0) {
      this.lunarAlign = {
        'top': { 'anchor': 'TextTimeContent_minute', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'TextTimeContent_week', 'align': HorizontalAlign.End }
      }
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
      }
    }else {
      this.lunarAlign = {
        'top': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
      }
    }

  }

  Horizon_timeAndDate(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
    }
    this.pointAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.End }
    }
    this.minuteAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_point', 'align': HorizontalAlign.End }
    }
    this.solarAlign = {
      'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
    }
    this.weekAlign = {
      'bottom': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Center },
      'left': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.End }
    }
    this.lunarAlign = {
      'top': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Center },
      'left': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.End }
    }
    if (this.param.signature.length > 0) {
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
      }
    }

  }

  Horizon_date2left(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'right': { 'anchor': 'TextTimeContent_point', 'align': HorizontalAlign.Start }
    }
    this.pointAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'middle': { 'anchor': '__container__', 'align': HorizontalAlign.Center }
    }
    this.minuteAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_point', 'align': HorizontalAlign.End }
    }
    this.solarAlign = {
      'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.Start }
    }
    this.weekAlign = {
      'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
      'right': { 'anchor': 'TextTimeContent_minute', 'align': HorizontalAlign.End }
    }
    this.lunarAlign = {
      'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
      'right': { 'anchor': 'TextTimeContent_minute', 'align': HorizontalAlign.End }
    }
    if (this.param.signature.length > 0) {
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.Start }
      }
    }

  }

  Horizon_dateInTime(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
    }
    this.minuteAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'left': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.End }
    }
    this.weekAlign = {
      'middle': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.Center },
      'bottom': { 'anchor': 'TextTimeContent_solar', 'align': VerticalAlign.Top },
    }
    this.solarAlign = {
      'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Center },
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.End },
    }
    this.lunarAlign = {
      'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': '__container__', 'align': HorizontalAlign.Start }
    }
    if (this.param.signature.length > 0) {
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
        'left': { 'anchor': 'TextTimeContent_solar', 'align': HorizontalAlign.Start }
      }
    }

  }

  Horizon_mess(){
    this.hourAlign = {
      'top': { 'anchor': '__container__', 'align': VerticalAlign.Top },
      'right': { 'anchor': 'Y', 'align': HorizontalAlign.Start }
    }
    this.minuteAlign = {
      'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.End }
    }
    this.weekAlign = {
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.End },
      'bottom': { 'anchor': 'TextTimeContent_hour', 'align': VerticalAlign.Bottom },
    }
    this.solarAlign = {
      'left': { 'anchor': 'TextTimeContent_hour', 'align': HorizontalAlign.End },
      'bottom': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Top },
    }
    this.lunarAlign = {
      'top': { 'anchor': 'TextTimeContent_week', 'align': VerticalAlign.Bottom },
      'right': { 'anchor': 'TextTimeContent_minute', 'align': HorizontalAlign.Start }
    }
    if (this.param.signature.length > 0) {
      this.signatureAlign = {
        'top': { 'anchor': 'TextTimeContent_lunar', 'align': VerticalAlign.Bottom },
        'right': { 'anchor': 'TextTimeContent_minute', 'align': HorizontalAlign.Start }
      }
    }

  }

  build() {
    RelativeContainer(){
      this.hour()
      this.minute()
      this.week()
      this.solar()
      this.lunar()
      this.signature()
      if (
         this.style == "Horizon_normal"
      || this.style == "Horizon_mutiple"
      || this.style == "Horizon_timeAndDate"
      || this.style == "Horizon_date2left"
      ){
        this.point()
      }
      // Row(){
      //   BlurText({
      //     text:"123abcABC液态(（,，",
      //     fontSize:40
      //   })
      //   Row()
      //     .size({width:40,height:40})
      //     .backgroundColor(Color.Black)
      // }
    }
    .id(this.param.id)
    .padding(10)
    .hitTestBehavior(HitTestMode.Transparent)
    //.overlay(this.back,{align:Alignment.TopStart})
    .size({width:this.param.size.width*50,height:this.param.size.height*50})
    .guideLine([
      { id: `X`, direction: Axis.Horizontal, position: { start: this.param.size.height*50/2 - 10 } },
      { id: `Y`, direction: Axis.Vertical, position: { start: this.param.size.width*50/2 - 10} }
    ])
    .onAppear(()=>{
      this.param.updateRectangle(this.getUIContext())
    })
  }

  @Builder
  hour(){
    BlurText({
      text:time.Hours(this.update),
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize*this.timeMuti
    })
      .id("TextTimeContent_hour")
      .alignRules(this.hourAlign)
  }

  @Builder
  minute(){
    BlurText({
      text:time.Minutes(this.update),
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize*this.timeMuti
    })
      .id("TextTimeContent_minute")
      .alignRules(this.minuteAlign)
  }

  @Builder
  point(){
    BlurText({
      text:":",
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize*this.timeMuti
    })
      .id("TextTimeContent_point")
      .alignRules(this.pointAlign)
  }

  @Builder
  week(){
    BlurText({
      text:time.WeekDay(this.update),
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize
    })
      .id("TextTimeContent_week")
      .alignRules(this.weekAlign)
  }

  @Builder
  solar(){
    BlurText({
      text:time.MonthAndDay(
        this.style == "Horizon_timeAndDate" || this.style == "Horizon_mess",
        this.update
      ),
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize*this.dateMuti
    })
      .id("TextTimeContent_solar")
      .alignRules(this.solarAlign)
  }

  @Builder
  lunar(){
    BlurText({
      text:this.lunarStr,
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize
    })
      .id("TextTimeContent_lunar")
      .alignRules(this.lunarAlign)
  }

  @Builder
  signature(){
    BlurText({
      text:this.param.signature,
      font:this.param.font,
      effect:this.param.effect,
      fontSize:this.param.fontSize,
    })
      .id("TextTimeContent_signature")
      .alignRules(this.signatureAlign)
  }

  // @Builder
  // back(){
  //   ForeDrag({Show:this.param.isDrag})
  //     .size({width:`calc(${this.param.rectangle?.size.width}px + 10vp)`,height:`calc(${this.param.rectangle?.size.height}px + 10vp)`})
  // }

}

@ComponentV2
export struct TextTimeMenu {
  @Require @Param node:NodeCtrl
  @Require @Param layoutMode:MenuLayoutMode

  @Local param:TextTimeParam = new TextTimeParam()
  @Local mode:"layout"|"font"|"color"|"other" = "layout"

  @Local _radius:number = 0
  @Local _saturation:number = 0
  @Local _brightness:number = 0
  @Local _color:ResourceColor = "#34ffffff"

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  timer:number = 0

  aboutToAppear(): void {
    this.param = this.node.param as TextTimeParam
    this._radius = this.param.effect.radius
    this._saturation = this.param.effect.saturation??0
    this._brightness = this.param.effect.brightness??0
    this._color = this.param.effect.color??"#34ffffff"
    //this.param.effect.blurOptions
    Blurs.fonts.forEach((v,k)=>{
      this.fonts.push(k)
    })
    cLog.detail(TAG,`fonts: ${JSON.stringify(this.fonts)}`)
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
        if (this.mode == "layout"){
          this.layout()
        }else if (this.mode == "font"){
          this.font()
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
    .onAreaChange((o,n)=>{
      cLog.detail(TAG,`size: ${JSON.stringify(n)}`)
    })
  }

  @Builder
  select(){
    Row({space:10}){
      SymStd({
        symbol:$r("sys.symbol.rectangle_4_group_fill"),
        style:"square",
        backColor:this.mode == "layout" ? "#27ffffff" : Color.Transparent,
        fontColor:[Color.White],
        OnClick:()=>{
            animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
              this.mode = "layout"
            })
        }
      })
      SymStd({
        symbol:$r("sys.symbol.textformat_size_square_fill"),
        style:"square",
        backColor:this.mode == "font" ? "#25ffffff" : Color.Transparent,
        fontColor:[Color.White],
        OnClick:()=>{
          animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
            this.mode = "font"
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
  layout(){
    List({space:15}){
      ForEach([
        "Vertical_text2bottom","Vertical_text2middle","Horizon_normal","Horizon_mutiple",
        "Horizon_timeAndDate","Horizon_date2left","Horizon_dateInTime","Horizon_mess"],(style:string)=>{
        ListItem(){
          Image($r('app.media.'+style))
            .size({width:50,height:50})
            .objectFit(ImageFit.Contain)
            .opacity(0.7)
            .draggable(false)
            .interpolation(ImageInterpolation.Medium)
            .onClick(()=>{
              this.getUIContext().animateTo({duration:200},()=>{
                this.param.style = `${style}:${this.param.style.split(":")[1]}`
                DeskCtrl.deskCurrant.save()
              })
            })
        }
        .clip(true)
        .padding(5)
        .borderRadius(7)
        .size({width:60,height:60})
        .backgroundColor("#0dffffff")
        .borderWidth(this.param.style.split(":")[0] == style ? 3 : 0)
        .borderColor("#65ffffff")
      })
    }
    .padding(15)
    .size({width:315,height:165})
    .lanes(2,'15vp')
    .listDirection(Axis.Horizontal)
  }

  @Builder
  font(){
    List({space:15}){
      ForEach(this.fonts,(font:string,index:number)=>{
        ListItem(){
          BlurText({
            text:"18",
            fontSize:35,
            font:font
          })
        }
        .borderRadius(7)
        .size({width:60,height:60})
        .backgroundColor("#0dffffff")
        .borderWidth(this.param.font == font ? 3 : 0)
        .borderColor("#65ffffff")
      })
    }
    .padding(15)
    .size({width:315,height:90})
    .lanes(2,'15vp')
    .listDirection(Axis.Horizontal)
  }

  @Builder
  colors(){
    Column({space:10}){
      Row({space:5}){
        Column(){
          Text(`模糊半径: ${this._radius.toFixed(0)}`)
            .text4slider()
          Slider({
            value: this._radius,
            min:0,
            max:150,
            step:1,
            style: SliderStyle.InSet
          })
            .theSlider()
            .onChange((value: number, mode: SliderChangeMode) => {
              this._radius = value
              this.toTime()
            })
        }.alignItems(HorizontalAlign.Start)

        Column(){
          Text(`饱和度: ${this._saturation.toFixed(1)}`)
            .text4slider()
          Slider({
            value: this._saturation,
            min:0,
            max:10,
            step:0.1,
            style: SliderStyle.InSet
          })
            .theSlider()
            .onChange((value: number, mode: SliderChangeMode) => {
              this._saturation = value
              this.toTime()
            })
        }.alignItems(HorizontalAlign.Start)

      }

      Row({space:10}){
        Column(){
          Text(`亮度: ${this._brightness.toFixed(2)}`)
            .text4slider()
          Slider({
            value: this._brightness,
            min:0,
            max:2,
            step:0.01,
            style: SliderStyle.InSet
          })
            .theSlider()
            .onChange((value: number, mode: SliderChangeMode) => {
              this._brightness = value
              this.toTime()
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
              this.toTime()
            })
        }.alignItems(HorizontalAlign.Start)

      }
    }
    .alignItems(HorizontalAlign.Start)
    .padding(15)
  }

  @Builder
  others(){
    Column({space:10}){
      Column(){
          Text(`签名`)
            .text4slider()
          TextArea({placeholder:"您的签名",text:this.param.signature})
            .placeholderColor('#59000000')
            .placeholderFont({size:16})
            .fontColor('#59000000')
            .fontSize(16)
            .backgroundColor('#27000000')
            .size({width:230,height:45})
            .borderRadius(15)
            .margin({top:5})
            .padding({left:10,right:10,top:3,bottom:3})
            .onChange((str)=>{
              clearTimeout(this.timer)
              this.param.signature = str
              this.timer = setTimeout(()=>{
                DeskCtrl.deskCurrant.save()
              },100)
            })
        }.alignItems(HorizontalAlign.Start)

      Column(){
        Text("尺寸")
          .text4slider()
        Row({space:5}){
          Text("小")
            .text4slider()
          Checkbox()
            .select(this.param.style.split(":")[1] == "1")
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
                  this.param.style = this.param.style.split(":")[0] + ":1"
                  DeskCtrl.deskCurrant.save()
                })
              }
            })

          Text("中")
            .text4slider()
          Checkbox()
            .select(this.param.style.split(":")[1] == "2")
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
                  this.param.style = this.param.style.split(":")[0] + ":2"
                  DeskCtrl.deskCurrant.save()
                })
              }
            })

          Text("大")
            .text4slider()
          Checkbox()
            .select(this.param.style.split(":")[1] == "3")
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
                  this.param.style = this.param.style.split(":")[0] + ":3"
                  DeskCtrl.deskCurrant.save()
                })
              }
            })

        }
        .justifyContent(FlexAlign.Start)
        .margin({top:5})
      }.alignItems(HorizontalAlign.Start)
    }
    .alignItems(HorizontalAlign.Start)
    .padding(15)
  }

  toTime(){
    this.param.effect = {radius:this._radius,saturation:this._saturation,brightness:this._brightness,color:this._color}
    DeskCtrl.deskCurrant.save()
  }

}

class time {
  static date:Date = new Date()

  static Hours(num?:number): string{
    time.date.setTime(Date.now())
    return time.check(time.date.getHours())
  }

  static Minutes(num?:number): string{
    time.date.setTime(Date.now())
    return time.check(time.date.getMinutes())
  }

  static Seconds(num?:number): string{
    time.date.setTime(Date.now())
    return time.check(time.date.getSeconds())
  }

  static Month(num?:number): string{
    time.date.setTime(Date.now())
    const d = time.date.toLocaleDateString().split("/")
    return `${d[0]}`
  }

  static Day(num?:number): string{
    time.date.setTime(Date.now())
    const d = time.date.toLocaleDateString().split("/")
    return `${d[1]}`
  }

  static MonthAndDay(toOtherType:boolean,num?:number): string{
    time.date.setTime(Date.now())
    const d = time.date.toLocaleDateString().split("/")
    return toOtherType?
      `${time.check(Number(d[0]))}/${time.check(Number(d[1]))}` :
      `${d[0]}月${d[1]}日`
  }

  static WeekDay(num?:number): string{
    time.date.setTime(Date.now())
    switch (time.date.getDay()){
      case 1 : return '星期一'
      case 2 : return '星期二'
      case 3 : return '星期三'
      case 4 : return '星期四'
      case 5 : return '星期五'
      case 6 : return '星期六'
      case 0 : return '星期天'
      default  : return `星期？`
    }

  }


  static check(num:number){
    if (num<10) {
      return `0${num}`
    }
    return num.toString()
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