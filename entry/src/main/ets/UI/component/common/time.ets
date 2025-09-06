import { Blurs, BlurText } from "blurs";
import { BuilderNode, componentUtils, NodeController } from "@kit.ArkUI";
import { ForeDrag } from "../base/ForeDrag";
import { NodeCtrl } from "../../../Class/NodeCtrl";
import { NodeParam } from "../../../Class/NodeParam";
import { cLog } from "../../../Util/cLog";
import { SymStd } from "../base/SymStd";
import { Personal } from "../../../Data/Personal";
import { MenuLayoutMode } from "../Menus";

const TAG = "TextTime"

@ObservedV2
export class TextTimeParam extends NodeParam{
  override type: string = "TextTime"
  @Trace fontSize:number = 25
  @Trace signature:string = ''
  @Trace align:HorizontalAlign = HorizontalAlign.Center
  @Trace textAlign:TextAlign = TextAlign.Start
  @Trace effect:BackgroundEffectOptions = {radius:40,saturation:1.3,brightness:1.4,color:"#34ffffff"}

  constructor() {
    super()
    this.size.width = 4
    this.size.height = 8
  }
}

@ComponentV2
export struct TextTime_ {
  @Require @Param param:TextTimeParam
  @Local modifier:BlurTime = new BlurTime()

  @Monitor("param.size","param.align","param.textAlign","param.effect",'param.signature')
  onChange(){
    this.modifier.size = this.param.fontSize
    this.modifier.align = this.param.align
    this.modifier.textAlign = this.param.textAlign
    this.modifier.effect = this.param.effect
    this.modifier.signature = this.param.signature
  }

  aboutToAppear(): void {
    this.param.fontSize = (this.param.size.height*50)/16/1.25
    this.onChange()
  }

  build() {
    TextClock()
      .id(this.param.id)
      .size({width:this.param.size.width*50,height:this.param.size.height*50})
      .contentModifier(this.modifier)
      .overlay(this.back,{align:Alignment.TopStart})
      .hitTestBehavior(HitTestMode.Transparent)
      .onAppear(()=>{
        this.param.rectangle = this.getUIContext().getComponentUtils().getRectangleById(this.param.id)
      })
  }

  @Builder
  back(){
    ForeDrag({Show:this.param.isDrag})
      .size({width:`calc(${this.param.rectangle?.size.width}px + 10vp)`,height:`calc(${this.param.rectangle?.size.height}px + 10vp)`})
  }

}

@Builder
function Builder_(param:TextTimeParam) {
  TextTime_({param:param})
}

export class TextTimeNodeCtrl extends NodeCtrl {
  public override type: string = "TextTime"
  public override node: BuilderNode<[TextTimeParam]> | null = null;
  public override param:TextTimeParam


  constructor(param:TextTimeParam) {
    super(param);
    this.param = param
    this.param.id = this.id
  }

  makeNode(context: UIContext): FrameNode | null {
    this.node = new BuilderNode(context);
    this.node.build(wrapBuilder<[TextTimeParam]>(Builder_),this.param)
    return this.node.getFrameNode();
  }
}

@ObservedV2
class BlurTime implements ContentModifier<TextClockConfiguration> {
  @Trace size:number = 25
  @Trace signature:string = ''
  @Trace align:HorizontalAlign = HorizontalAlign.End
  @Trace textAlign:TextAlign = TextAlign.End
  @Trace effect:BackgroundEffectOptions = {radius:40,saturation:1.3,brightness:1.4,color:"#34ffffff"}
  constructor() {}

  applyContent(): WrappedBuilder<[TextClockConfiguration]> {
    new Date(Date.now())
    return wrapBuilder(buildTextClock);
  }

}

@Builder
function buildTextClock(config: TextClockConfiguration) {
    Column() {
      BlurText({
        text:time.Hours(),
        effect:(config.contentModifier as BlurTime).effect,
        fontSize:(config.contentModifier as BlurTime).size*7
      })
      Row({space:(config.contentModifier as BlurTime).size/2}){
        BlurText({
          text:time.MonthAndDay(),
          effect:(config.contentModifier as BlurTime).effect,
          fontSize:(config.contentModifier as BlurTime).size
        })
        BlurText({
          text:time.WeekDay(),
          effect:(config.contentModifier as BlurTime).effect,
          fontSize:(config.contentModifier as BlurTime).size
        })
        BlurText({
          text:time.Seconds()+"秒",
          effect:(config.contentModifier as BlurTime).effect,
          fontSize:(config.contentModifier as BlurTime).size
        })
      }
      BlurText({
        text:(config.contentModifier as BlurTime).signature,
        effect:(config.contentModifier as BlurTime).effect,
        fontSize:(config.contentModifier as BlurTime).size,
        textAlign:(config.contentModifier as BlurTime).textAlign,
        maxWidth:(config.contentModifier as BlurTime).size*12,
      })
      BlurText({
        text:time.Minutes(),
        effect:(config.contentModifier as BlurTime).effect,
        fontSize:(config.contentModifier as BlurTime).size*7
      })
    }
    .alignItems((config.contentModifier as BlurTime).align)
}

class time {
  static date:Date = new Date()

  static Hours(): string{
    time.date.setTime(Date.now())
    return time.check(time.date.getHours())
  }

  static Minutes(): string{
    time.date.setTime(Date.now())
    return time.check(time.date.getMinutes())
  }

  static Seconds(): string{
    time.date.setTime(Date.now())
    return time.check(time.date.getSeconds())
  }

  static MonthAndDay(): string{
    time.date.setTime(Date.now())
    const d = time.date.toLocaleDateString().split("/")
    return `${d[0]}月${d[1]}日`
  }

  static WeekDay(): string{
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

//

@ComponentV2
export struct TextTimeMenu {
  @Require @Param node:TextTimeNodeCtrl
  @Require @Param layoutMode:MenuLayoutMode

  @Local mode:"layout"|"font"|"color"|"other" = "layout"

  @Local _radius:number = 0
  @Local _saturation:number = 0
  @Local _brightness:number = 0
  @Local _color:ResourceColor = "#34ffffff"

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  aboutToAppear(): void {
    this._radius = this.node.param.effect.radius
    this._saturation = this.node.param.effect.saturation??0
    this._brightness = this.node.param.effect.brightness??0
    this._color = this.node.param.effect.color??"#34ffffff"
    //this.node.param.effect.blurOptions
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

      this.select()
    }
    .alignItems(this.toHorizon(this.layoutMode))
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
      ForEach([0,0,0,0, 0,0,0,0],()=>{
        ListItem(){
        }
        .borderRadius(7)
        .size({width:70,height:70})
        .backgroundColor("#0dffffff")
      })
    }
    .padding(15)
    .size({width:355,height:185})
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
        .size({width:70,height:70})
        .backgroundColor("#0dffffff")
      })
    }
    .padding(15)
    .size({width:355,height:100})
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
      Row({space:5}){
        Column(){
          Text(`签名`)
            .text4slider()
          TextArea({placeholder:"您的签名",text:this.node.param.signature})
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
              this.node.param.signature = str

            })
        }.alignItems(HorizontalAlign.Start)
      }

      Column(){
        Text("签名对齐")
          .text4slider()
        Row({space:5}){
          Text("左")
            .text4slider()
          Checkbox()
            .select(this.node.param.textAlign == TextAlign.Start)
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                this.node.param.textAlign = TextAlign.Start
              }
            })

          Text("中")
            .text4slider()
          Checkbox()
            .select(this.node.param.textAlign == TextAlign.Center)
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                this.node.param.textAlign = TextAlign.Center
              }
            })

          Text("右")
            .text4slider()
          Checkbox()
            .select(this.node.param.textAlign == TextAlign.End)
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                this.node.param.textAlign = TextAlign.End
              }
            })

        }
        .justifyContent(FlexAlign.Start)
        .margin({top:5})
      }.alignItems(HorizontalAlign.Start)

      Column(){
        Text("内容对齐")
          .text4slider()
        Row({space:5}){
          Text("左")
            .text4slider()
          Checkbox()
            .select(this.node.param.align == HorizontalAlign.Start)
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                this.node.param.align = HorizontalAlign.Start
              }
            })

          Text("中")
            .text4slider()
          Checkbox()
            .select(this.node.param.align == HorizontalAlign.Center)
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                this.node.param.align = HorizontalAlign.Center
              }
            })

          Text("右")
            .text4slider()
          Checkbox()
            .select(this.node.param.align == HorizontalAlign.End)
            .selectedColor('#59000000')
            .unselectedColor(Color.Transparent)
            .onChange((s)=>{
              if (s) {
                this.node.param.align = HorizontalAlign.End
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
    this.node.param.effect = {radius:this._radius,saturation:this._saturation,brightness:this._brightness,color:this._color}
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