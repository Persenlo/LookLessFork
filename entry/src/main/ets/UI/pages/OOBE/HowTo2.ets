import PathSack from "../../../Data/PathSatck";
import WindowUtil from "../../../Util/WindowUtil";
import { DragCorner } from "../../components/base/DragCorner";
import { OOBEBase, OOBEDesBase } from "./Base";
import { promptAction } from "@kit.ArkUI";
import { MarkdownV2 } from "@lidary/markdown";

@Builder
export function OOBE_HowTo2Builder(){
  OOBE_HowTo2()
}

@ComponentV2
export struct OOBE_HowTo2{
  @Local step:number = 0

  end:boolean = false
  timeOut:number = 0
  timer:number = 0

  aboutToAppear(): void {
    this.timeOut = Date.now()
    this.timer = setInterval(()=>{
      animateToImmediately({duration:300},()=>{
        if (this.step < 4) {
          this.step ++
        }else {
          this.step = 0
        }
      })
    },1000)
  }

  aboutToDisappear(): void {
    clearInterval(this.timer)
  }

  build() {
    OOBEDesBase({
      title:"How To - 更好地使用",
      content:()=>{this.Content()},
      onBack:()=>{
        PathSack.OOBE.pop()
        return true
      },
      onNext:()=>{
        if (Date.now() - this.timeOut < 5000) {
          promptAction.showToast({message:"请耐心且仔细观看一遍！"})
          return
        }
        PathSack.OOBE.pushPathByName("OOBE_Welcome","")
      }
    })
  }

  @Builder
  Content(){
    Scroll(){
      Column({space:25}){
        Text("  LookLess是一个桌面摆台软件，致力于将您的闲置设备变为一个美观的桌面摆件，为了让您拥有更好地体验，推荐您进行以下操作：")
        Text(`  打开智慧生活，切换到“场景”页面，点击右上角加号，命名该场景为“充电打开LookLess”，点击“添加条件”，进入“系统功能”，选择“电池”，选择“开始充电”，点击确定以成功添加条件。
    在条件“电池”一栏点击右侧的两点，点击“附加生效条件”，选择“本机处于某种状态”，下滑找到并点击“本机朝向”，选择正面朝上并确认。
    继续点击两点添加生效条件，“本机处于某种状态” -> “通话” -> “不处于通话状态”，选择并确认。
    继续点击两点添加生效条件，“本机处于某种状态” -> “音频” -> “处于未播放状态”，选择并确认。
    继续点击两点添加生效条件，“应用处于某种状态” -> “应用状态” -> “指定应用不处于前台”，在此选择QQ、微信、各类音视频软件等你不想在充电时被打断操作的软件并确认。
    至此，您只需继续在下面执行一栏中选择添加任务 -> “应用服务” -> “控制应用” -> “打开应用” 搜索LookLess选择并添加。最后点击右上角 √ 号即可。请确保该场景为打开状态以便能正常执行。
    现在，您只需要退出智慧生活app，尝试为您的设备插上电，便会自动打开LookLess，您可找个支架，将设备摆放在桌面的任何地方！
`)
      }
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .layoutWeight(1)
    }
    .edgeEffect(EdgeEffect.Spring)
    .align(Alignment.Start)
    .padding({left:15,right:15})
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  entryDeskSet(){
    Row(){
      Stack(){
        Column(){
          if (this.step > 3){
            Row({space:5}){
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
            }
            .margin({bottom:4})
          }
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.End)
        .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
        .borderRadius(10)
        .size({width:"80%",height:"80%"})

        Column()
          .backgroundColor(this.step > 3?$r("app.color.AdaptiveWB_Color"):$r("app.color.AdaptiveWB_Transparent"))
          .borderRadius(10)
          .size(this.step > 3?{width:"60%",height:"60%"}:{width:"80%",height:"80%"})

        if (this.step > 0){
          SymbolGlyph(this.step > 2?$r("sys.symbol.hand_point_up_tap_fill_1"):$r("sys.symbol.hand_stars"))
            .sym()
            .fontSize(this.step >2?45:35)
            .rotate({angle:-45})
            .offset(
              this.step == 1?
                {x:"50%",y:"50%"}:
                this.step > 3?
                  {x:"30%",y:"30%"}:
                  {x:"40%",y:"40%"}
            )
          SymbolGlyph(this.step > 2?$r("sys.symbol.hand_point_up_tap_fill_1"):$r("sys.symbol.hand_stars"))
            .sym()
            .fontSize(this.step >2?45:35)
            .rotate({angle:135})
            .offset(
              this.step == 1?
                {x:"-50%",y:"-50%"}:
                this.step > 3?
                  {x:"-30%",y:"-30%"}:
                  {x:"-40%",y:"-40%"}

            )
        }
      }
      .alignContent(Alignment.Center)
      .b()
      Text(){
        Span("双指向内缩放，或者")
        Span("长按桌面空白处")
          .fontColor(Color.Red)
      }
      .width("35%")
      .describe()
    }
  }

  @Builder
  entryMutiple(){
    Row(){
      Stack(){
        Column(){
          if (this.step > 3){
            Row({space:5}){
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
            }
            .margin({bottom:4})
          }else {
            Row({space:5}){
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
              Circle()
                .fill(Color.Gray)
                .size({width:12,height:12})
            }
            .margin({bottom:4})
          }
        }
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.End)
        .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
        .borderRadius(10)
        .size({width:"80%",height:"80%"})

        Row({space:15}){
          if (this.step > 3){
            Column()
              .backgroundColor($r("app.color.AdaptiveWB_Color"))
              .borderRadius(10)
              .size({width:"40%",height:"40%"})
          }
          Column()
            .backgroundColor(this.step > 3?$r("app.color.AdaptiveWB_Color"):$r("app.color.AdaptiveWB_Transparent"))
            .borderRadius(10)
            .size(this.step > 3?{width:"40%",height:"40%"}:{width:"60%",height:"60%"})

          if (this.step > 3){
            Column()
              .backgroundColor($r("app.color.AdaptiveWB_Color"))
              .borderRadius(10)
              .size({width:"40%",height:"40%"})
          }
        }
        .justifyContent(FlexAlign.Center)

        if (this.step > 0){
          SymbolGlyph(this.step > 2?$r("sys.symbol.hand_point_up_tap_fill_1"):$r("sys.symbol.hand_stars"))
            .sym()
            .fontSize(this.step >2?45:35)
            .rotate({angle:-45})
            .offset(
              this.step == 1?
                {x:"50%",y:"50%"}:
                this.step > 3?
                  {x:"20%",y:"20%"}:
                  {x:"30%",y:"30%"}
            )
          SymbolGlyph(this.step > 2?$r("sys.symbol.hand_point_up_tap_fill_1"):$r("sys.symbol.hand_stars"))
            .sym()
            .fontSize(this.step >2?45:35)
            .rotate({angle:135})
            .offset(
              this.step == 1?
                {x:"-50%",y:"-50%"}:
                this.step > 3?
                  {x:"-20%",y:"-20%"}:
                  {x:"-30%",y:"-30%"}

            )
        }
      }
      .alignContent(Alignment.Center)
      .b()
      Text(){
        Span("双指继续向内缩放，或者")
        Span("长按桌面空白处")
          .fontColor(Color.Red)
      }
      .width("35%")
      .describe()
    }
  }

  @Builder
  editCompo(){
    Row(){
      Stack(){

        Column(){
          if (this.step > 3){
            DragCorner()
              .offset({top:"5%",left:"5%"})
          }
        }
        .alignItems(HorizontalAlign.End)
        .justifyContent(FlexAlign.End)
        .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
        .borderRadius(10)
        .size(this.step > 3?{width:"80%",height:"80%"}:{width:"60%",height:"60%"})

        if (this.step > 0){
          SymbolGlyph(this.step > 2?$r("sys.symbol.hand_point_up_tap_fill_1"):$r("sys.symbol.hand_stars"))
            .sym()
            .fontSize(this.step >2?45:35)
            .rotate({angle:-45})
            .offset(
              this.step == 1?
                {x:"50%",y:"50%"}:
                {x:"30%",y:"30%"}
            )
        }
      }
      .alignContent(Alignment.Center)
      .a()
      Text(){
        Span("长按")
          .fontColor(Color.Red)
        Span("组件内容")
      }
      .width("35%")
      .describe()
    }
  }


  @Builder
  deleteCompo(){
    Row(){
      Stack(){

        Column(){
          DragCorner()
            .offset({top:"5%",left:"5%"})
            .scale(this.step >2?{x:1.3,y:1.3}:undefined)
        }
        .alignItems(HorizontalAlign.End)
        .justifyContent(FlexAlign.End)
        .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
        .borderRadius(10)
        .size({width:"60%",height:"60%"})

        if (this.step > 0){
          SymbolGlyph(this.step > 2?$r("sys.symbol.hand_point_up_tap_fill_1"):$r("sys.symbol.hand_stars"))
            .sym()
            .fontSize(this.step >2?45:35)
            .rotate({angle:-45})
            .offset(
              this.step == 1?
                {x:"50%",y:"50%"}:
                {x:"30%",y:"30%"}
            )
        }

        if (this.step > 3){
          Text("是否删除该组件？")
            .fontSize(20)
            .fontColor(Color.White)
            .backgroundColor(Color.Red)
            .padding(4)
            .borderRadius(10)
        }
      }
      .alignContent(Alignment.Center)
      .a()
      Text(){
        Span("长按组件小白条")
          .fontColor(Color.Red)
      }
      .width("35%")
      .describe()
    }
  }



  @Styles
  a(){
    .clip(true)
    .borderRadius(15)
    .borderWidth(3)
    .borderColor($r("app.color.AdaptiveWB_Transparent"))

    .aspectRatio(1)
    .layoutWeight(1)
    .constraintSize(WindowUtil.rotation=="horizon"?{maxWidth:200}:{maxWidth:"65%"})
  }

  @Styles
  b(){
    .clip(true)
    .borderRadius(15)
    .borderWidth(3)
    .borderColor($r("app.color.AdaptiveWB_Transparent"))

    .aspectRatio(WindowUtil.DisplayWidthPx/WindowUtil.DisplayHeightPx)
    .layoutWeight(1)
    .constraintSize({maxWidth:"65%"})
  }
}


@Extend(Text)
function tit(){
  .fontSize(24)
  .fontWeight(600)
}

@Extend(Text)
function describe(){
  .fontSize(16)
  .padding(10)
  .fontColor($r("app.color.AdaptiveGray"))
  .fontWeight(500)
}

@Extend(SymbolGlyph)
function sym(){
  .fontColor([$r("app.color.AdaptiveTextColor")])
  .fontWeight(500)
}

const Describe = ""