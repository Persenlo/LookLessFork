import { Desktop } from "../../Class/Desktop"
import Global from "../../Data/Global"
import { Personal } from "../../Data/Personal"
import Show from "../../Data/Show"
import { cLog } from "../../Util/cLog"
import WindowUtil from "../../Util/WindowUtil"
import { SymStd } from "../component/base/SymStd"
import { HalfSheet, HalfSheetCtrl } from "./sheet"
import deviceInfo from "@ohos.deviceInfo"
import { NodeCtrl } from "../../Class/NodeCtrl"
import { get } from "../../Util/SweetMusicController"
import { LengthMetrics, LengthMetricsUnit, LengthUnit } from "@ohos.arkui.node"

const TAG = "Preview"

@ComponentV2
export struct Preview{

  build() {
    RelativeContainer(){
      this.top()
      this.bottom()
    }
    .size({width:"100%",height:"100%"})
    .hitTestBehavior(HitTestMode.Transparent)
  }

  @Builder
  top(){
    Row(){
      // SymStd({
      //   symbol:$r("sys.symbol.plus"),
      //   backColor: "#32ffffff",
      //   fontColor:[Color.White],
      //   OnClick:()=>{
      //     animateToImmediately({duration:200},()=>{
      //       cLog.detail(TAG,"add")
      //       Global.deskTops.push(new Desktop())
      //     })
      //   }
      // })
      SymStd({
        symbol:$r("sys.symbol.gearshape"),
        backColor: "#32ffffff",
        fontColor:[Color.White],
        OnClick:()=>{
          HalfSheetCtrl.title = "设置"
          Show.Sheet = true
        }
      })
    }
    .justifyContent(FlexAlign.Start)
    .padding({left:20,right:20,top:20})
    .size({width:"100%"})
    .alignRules({
      top:{anchor:"__container__",align:VerticalAlign.Top},
      middle:{anchor:"__container__",align:HorizontalAlign.Center}
    })
  }

  @Builder
  bottom(){
    Row({space:30}){
      if (!Show.mutiple){
        this.single()
      }else {
        this.mutiple()
      }
    }
    .justifyContent(FlexAlign.Center)
    .alignRules({
      bottom:{anchor:"__container__",align:VerticalAlign.Bottom},
      middle:{anchor:"__container__",align:HorizontalAlign.Center}
    })

  }

  @Builder
  single(){
    this.that(
      $r("sys.symbol.picture_fill"),
      '壁纸',
      ()=>{
        HalfSheetCtrl.title = "壁纸"
        Show.Sheet = true
      }
    )
    this.that(
      $r("sys.symbol.rectangle_4_group_fill"),
      '组件',
      ()=>{
        HalfSheetCtrl.title = "组件"
        Show.Sheet = true
      }
    )
    this.that(
      $r("sys.symbol.silent_writing_practice"),
      '更多',
      ()=>{
        HalfSheetCtrl.title = "更多"
        Show.Sheet = true
      }
    )
  }

  @Builder
  mutiple(){
    this.that(
      $r("sys.symbol.plus"),
      '新建桌面',
      ()=>{
        HalfSheetCtrl.title = "新建桌面"
        Show.Sheet = true
      }
    )
  }

  @Builder
  that(sym:Resource,str:string,onClick:()=>void){
    Column(){
      SymStd({
        symbol:sym,
        type:"large",
        backColor:"#32ffffff",
        fontColor:[Color.White],
        OnClick:onClick
      })
      Text(str)
        .fontColor(Color.White)
        .fontSize(12)
        .margin({top:5})
    }
    .padding({bottom:30})
    .transition(TransitionEffect.opacity(0).combine(
      TransitionEffect.translate({y:Math.random()*100})
    ))
  }

}