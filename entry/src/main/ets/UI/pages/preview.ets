import { Desktop } from "../../Class/Desktop"
import Global from "../../Data/Global"
import Show from "../../Data/Show"
import { cLog } from "../../Util/cLog"
import { SymStd } from "../components/base/SymStd"
import { HalfSheet, HalfSheetCtrl } from "./sheet"
import { fileIo as fs ,fileUri} from '@kit.CoreFileKit'
import { promptAction } from "@kit.ArkUI"
import { ConfirmDialog_Builder } from "../components/base/theDiaLogs"
import { DeskCtrl } from "../../Class/DeskCtrl"
import { shareDesk } from "../../Util/Share"
import { common } from "@kit.AbilityKit"

const TAG = "Preview"

@ComponentV2
export struct Preview{
  theDialogID:number = 0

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
    Row({space:15}){
      SymStd({
        symbol:$r("sys.symbol.gearshape"),
        backColor: "#32ffffff",
        fontColor:[Color.White],
        OnClick:()=>{
          HalfSheetCtrl.title = "设置"
          Show.Sheet = !Show.Sheet
        }
      })

      SymStd({
        symbol:$r("sys.symbol.share"),
        backColor: "#32ffffff",
        fontColor:[Color.White],
        OnClick:()=>{
          HalfSheetCtrl.title = "导出"
          shareDesk(this.getUIContext().getHostContext() as common.UIAbilityContext)
        }
      })

      SymStd({
        symbol:$r("sys.symbol.cube_and_arrow_down"),
        backColor: "#32ffffff",
        fontColor:[Color.White],
        OnClick:()=>{
          HalfSheetCtrl.title = "导入"
          //Show.Sheet = !Show.Sheet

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
        Show.Sheet = !Show.Sheet
      }
    )
    this.that(
      $r("sys.symbol.rectangle_4_group_fill"),
      '组件',
      ()=>{
        HalfSheetCtrl.title = "组件"
        Show.Sheet = !Show.Sheet
      }
    )
    this.that(
      $r("sys.symbol.silent_writing_practice"),
      '更多',
      ()=>{
        HalfSheetCtrl.title = "更多"
        Show.Sheet = !Show.Sheet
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
        Show.Sheet = !Show.Sheet
      }
    )

    this.that(
      $r("sys.symbol.xmark"),
      '删除该桌面',
      ()=>{
        let index = -1
        Global.deskTops.forEach((d,i)=>{
          if (d.id == DeskCtrl.deskCurrant.id) {
            index = i
          }
        })
        if (index !== -1) {
          promptAction.openCustomDialog({builder:()=>{this.theDeleteDialog(DeskCtrl.deskCurrant,index)}})
            .then((id)=>{
              this.theDialogID = id
            })
          cLog.detail(TAG,'delete')
        }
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

  @Builder
  theDeleteDialog(desk:Desktop,index:number){
    ConfirmDialog_Builder({
      operation:'删除',
      yesFunc:()=>{
        animateToImmediately({duration:200},()=>{
          Global.deskTops.splice(index,1)
        })
        fs.rmdir(`${Global.FilesURI}/Desk/${desk.id}`).then(()=>{
          promptAction.closeCustomDialog(this.theDialogID)
          promptAction.showToast({message:'删除成功！'})
        }).catch((err:Error)=>{
          promptAction.closeCustomDialog(this.theDialogID)
          promptAction.showToast({message:`删除失败！err：${JSON.stringify(err)}`})
        })
      },
      notFunc:()=>{
        promptAction.closeCustomDialog(this.theDialogID)
      },
      Symbol:$r('sys.symbol.rectangle_3_group'),
      item:desk.name
    })
  }
}