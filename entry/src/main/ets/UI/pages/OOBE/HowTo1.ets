import PathSack from "../../../Data/PathSatck";
import WindowUtil from "../../../Util/WindowUtil";
import { DragCorner } from "../../components/base/DragCorner";
import { OOBEBase, OOBEDesBase } from "./Base";
import { promptAction } from "@kit.ArkUI";

@Builder
export function OOBE_HowToBuilder(){
  OOBE_HowTo()
}

@ComponentV2
export struct OOBE_HowTo{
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
      title:"How To - 在开始之前",
      content:()=>{this.Content()},
      onBack:()=>{
        PathSack.OOBE.pop()
        return true
      },
      onNext:()=>{
        if (!this.end) {
          promptAction.showToast({message:"请将教程悉数观看完全！"})
          return
        }
        if (Date.now() - this.timeOut < 10000) {
          promptAction.showToast({message:"请耐心且仔细观看完教程！"})
          return
        }
        PathSack.OOBE.pushPathByName("OOBE_HowTo2","")
      }
    })
  }

  @Builder
  Content(){
    Scroll(){
      Column({space:25}){
        Text("如何进入桌面设置")
          .tit()

        this.entryDeskSet()

        Text("如何进入多桌面管理")
          .tit()

        this.entryMutiple()

        Text("如何编辑组件")
          .tit()

        this.editCompo()

        Text("如何删除组件")
          .tit()

        this.deleteCompo()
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
    .onScrollEdge(()=>{
      this.end= true
    })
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