import { DeskCtrl } from "../../Class/DeskCtrl"
import { Desktop } from "../../Class/Desktop"
import Global from "../../Data/Global"
import { cLog } from "../../Util/cLog"
import WindowUtil from "../../Util/WindowUtil"
import { JSON } from "@kit.ArkTS"
import { fileIo as fs } from '@kit.CoreFileKit'
import { ConfirmDialog_Builder } from "../component/base/theDiaLogs"
import { promptAction } from "@kit.ArkUI"
import { ImageUtil } from "../../Util/imageUtil"

const TAG = "Mutiple"

@ComponentV2
export struct Mutiple{
  @Param enterIndex:number = 0
  @Event onEnter:(desk:Desktop)=>void = ()=>{}

  @Local nowIndex:number = 0
  @Local offsetS:number = 0

  timer:number = 0
  theDialogID:number = 0
  ctrl:ListScroller = new ListScroller()

  aboutToAppear(): void {
    try {
      Global.deskTops.forEach((desk,index)=>{
        if (desk.id == DeskCtrl.deskCurrant.id) {
          this.nowIndex = index
        }
      })
    }catch (err) {
      cLog.error(TAG,`err: ${JSON.stringify(err)}`)
    }
  }

  build() {
    List({scroller:this.ctrl,initialIndex:this.nowIndex,space:15}){
      ForEach(Global.deskTops,(desk:Desktop,index)=>{
        ListItem(){
          Image(desk.Preview)
            .draggable(false)
            .size({width:"100%",height:"100%"})
            .alt($r('app.media.transparent'))
            .borderRadius(15)
            .borderWidth(2)
            .borderColor("#32ffffff")
       }
        .hitTestBehavior( HitTestMode.Transparent)
        .size({width:WindowUtil.Width*0.6,height:WindowUtil.Height*0.6})
        .translate(this.getTranslate(this.offsetS,index))
        .swipeAction({end:this.delete(desk,index)})
        .transition(TransitionEffect.opacity(0).combine(TransitionEffect.translate({z:150})))
        .onClick(()=>{
          if (this.nowIndex == index) {
            this.ctrl.scrollToIndex(index,true)
            this.onEnter(desk)
          }else {
            const now = Global.deskTops[index]
            DeskCtrl.deskCurrant = now
            this.ctrl.scrollToIndex(index,true)
          }
        })
      },(desk:Desktop,index:number)=>{ return desk.id+index.toString() })
    }
    .clip(true)
    .padding({bottom:50})
    .scrollBar(BarState.Off)
    .friction((500/this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)))
    //.hitTestBehavior( HitTestMode.Default)
    .transition(TransitionEffect.opacity(0))
    .contentStartOffset(WindowUtil.Width*0.2)
    .contentEndOffset(WindowUtil.Width*0.2)
    .listDirection(Axis.Horizontal)
    .alignListItem(ListItemAlign.Center)
    .size({width:"100%",height:"100%"})
    .onTouch(()=>{
      clearTimeout(this.timer)
      this.timer = setTimeout(()=>{
        const sum = this.offsetS + this.getUIContext().px2vp(WindowUtil.DisplayWidthPx*0.2)
        const near = sum/this.getUIContext().px2vp(WindowUtil.DisplayWidthPx*0.6)
        const index = Math.min(Math.max(Math.round(near),0),Global.deskTops.length - 1)
        const now = Global.deskTops[index]
        DeskCtrl.deskCurrant = now
        this.ctrl.scrollToIndex(index,true)
      },1300)
    })
    .onDidScroll((offset,state)=>{
      this.offsetS += offset
    })
    .onScrollIndex((s,e,c)=>{
      this.nowIndex = c
    })
  }

  @Builder
  delete(desk:Desktop,index:number)
  {
    Column(){
      SymbolGlyph($r("sys.symbol.trash_fill"))
        .fontSize(30)
        .fontColor([Color.White])

    }
    .justifyContent(FlexAlign.Center)
    .padding(7)
    .backgroundColor(Color.Red)
    .margin({top:25,bottom:30})
    .borderRadius(30)
      .onClick(()=>{
        promptAction.openCustomDialog({builder:()=>{this.theDeleteDialog(desk,index)}})
          .then((id)=>{
            this.theDialogID = id
          })
        cLog.detail(TAG,'delete')
      })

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


  getTranslate(offset:number,index:number){
    const tr:TranslateOptions =  {}
    const sum = offset + this.getUIContext().px2vp(WindowUtil.DisplayWidthPx*0.2)
    const nowIndex = sum/this.getUIContext().px2vp(WindowUtil.DisplayWidthPx*0.6)
    const scale = index-nowIndex
    tr.z = Math.abs(scale)*this.getUIContext().px2vp(WindowUtil.DisplayWidthPx/5)
    tr.x = -scale* this.getUIContext().px2vp(WindowUtil.DisplayWidthPx*0.2) /5

    return tr
  }
}