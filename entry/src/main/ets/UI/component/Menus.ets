import { NodeCtrl } from "../../Class/NodeCtrl"
import { cLog } from "../../Util/cLog"
import { TextTimeMenu, TextTimeNodeCtrl } from "./common/time"
import { DragCtrl } from "./DragLayer"
import { BuilderNode, componentUtils } from "@kit.ArkUI"
import WindowUtil from "../../Util/WindowUtil"
import { get } from "../../Util/SweetMusicController"
import { NodeParam } from "../../Class/NodeParam"
import { ForeDrag } from "./base/ForeDrag"
import { Dot } from '../../Definition/base/Point'
import { Zone } from '../../Definition/base/Zone'
import json from "@ohos.util.json"

const TAG = "DragMenus"

export type MenuLayoutMode = "t"|"b"|"l"|"r"

const MenuSize:Map<string,Size> = new Map([
  ["TextTime",{width:8,height:7} as Size]
])

@Entry
@ComponentV2
export struct DragMenus{
  @Local w:number = 0
  @Local h:number = 0

  @Local horizon:HorizontalAlign = HorizontalAlign.Center
  @Local vertical:FlexAlign = FlexAlign.Center

  @Local offsets:Edges = {}
  @Local layoutMode:MenuLayoutMode = "t"

  build() {
    Column(){
      if (this.menuAlignInit(DragCtrl.menuShow)){
        Column(){
          if (DragCtrl.currantNode == undefined){}
          else if (DragCtrl.currantNode.type == "TextTime"){
            TextTimeMenu({node:DragCtrl.currantNode as TextTimeNodeCtrl,layoutMode:this.layoutMode})
          }else if (DragCtrl.currantNode.type == "Live2D"){
            Column()
              .size({width:300,height:300})
              .backgroundColor(Color.Pink)
          }
        }
        .defaultFocus(true)
        .offset(this.offsets)
        .focusable(true)
        .focusOnTouch(true)
        .onBlur(()=>{
          DragCtrl.closeMenu()
        })
      }
    }
    .focusable(true)
    .size({width:`calc(${this.w}px + 20vp)`,height:`calc(${this.h}px + 20vp)`})
    .alignItems(this.horizon)
    .justifyContent(this.vertical)
    .onAreaChange((o,area)=>{
      if (DragCtrl.menu == undefined) { return }
      if (DragCtrl.currantNode == undefined) { return }
      const s = MenuSize.get(DragCtrl.currantNode.type)??{width:0,height:0}
      cLog.detail(TAG,`MenuSize: ${JSON.stringify(s)}`)
      this.w = this.getUIContext().vp2px(s.width*50 + 20)
      this.h = this.getUIContext().vp2px(s.height*50 + 20)
      DragCtrl.menu.resize(this.w,this.h)
    })
  }

  menuAlignInit(show:boolean):boolean{
    if (DragCtrl.currantNode == undefined ) {
      return false
    }
    if (show == false) {
      return false
    }
    // 此函数内统一使用 px 为单位

    // Menu
    const M = MenuSize.get(DragCtrl.currantNode.type)??{width:0,height:0}
    const Mw = this.getUIContext().vp2px(M.width*50 + 20)
    const Mh = this.getUIContext().vp2px(M.height*50 + 20)
    // 屏幕宽高
    const Dw = WindowUtil.DisplayWidthPx
    const Dh = WindowUtil.DisplayHeightPx
    // 组件宽高位置信息
    const Re = DragCtrl.currantNode.param.rectangle as componentUtils.ComponentInfo
    // 可用区域
    const tR:Zone.rectangle = {
      TL:{
        x:0,
        y:0
      },
      BR:{
        x:Dw,
        y:Re.screenOffset.y
      }
    }
    const bR:Zone.rectangle = {
      TL:{
        x:0,
        y:Re.screenOffset.y + Re.size.height
      },
      BR:{
        x:Dw,
        y:Dh
      }
    }
    const lR:Zone.rectangle = {
      TL:{
        x:0,
        y:0
      },
      BR:{
        x:Re.screenOffset.x,
        y:Dh
      }
    }
    const rR:Zone.rectangle = {
      TL:{
        x:Re.screenOffset.x + Re.size.width,
        y:0
      },
      BR:{
        x:Dw,
        y:Dh
      }
    }
    // 菜单区域
    const sX:number = Math.max(Re.screenOffset.x,0)
    const sY:number = Math.max(Re.screenOffset.y,0)
    const cX:number = (Re.size.width - Mw)/2 + sX
    const cY:number = (Re.size.height - Mh)/2 + sY
    const tMR:Zone.rectangle = {
      TL:{
        x:cX + 1 ,
        y:sY - Mh + 1
      },
      BR:{
        x:cX + Mw - 1,
        y:sY - 1
      }
    }
    const bMR:Zone.rectangle = {
      TL:{
        x:cX + 1,
        y:sY + Re.size.height + 1
      },
      BR:{
        x:cX + Mw - 1,
        y:Dh - 1
      }
    }
    const lMR:Zone.rectangle = {
      TL:{
        x:sX - Mw + 1,
        y:cY + 1
      },
      BR:{
        x:sX - 1 ,
        y:cY + Mh - 1
      }
    }
    const rMR:Zone.rectangle = {
      TL:{
        x:sX + Re.size.width + 1,
        y:cY + 1
      },
      BR:{
        x:sX + Re.size.width + Mw - 1,
        y:cY + Mh - 1
      }
    }


    const toTop = ()=>{
      DragCtrl.menu?.moveWindowTo(tMR.TL.x,tMR.TL.y);
      this.horizon = HorizontalAlign.Center
      this.vertical = FlexAlign.End
      this.offsets = {bottom:30}
      this.layoutMode = "t"
    }
    const toLeft = ()=>{
      DragCtrl.menu?.moveWindowTo(lMR.TL.x,lMR.TL.y);
      DragCtrl.currantNode
      this.horizon = HorizontalAlign.End
      this.vertical = FlexAlign.Center
      this.offsets = {right:30}
      this.layoutMode = "l"
    }
    const toRight = ()=>{
      DragCtrl.menu?.moveWindowTo(rMR.TL.x,rMR.TL.y);
      this.horizon = HorizontalAlign.Start
      this.vertical = FlexAlign.Center
      this.offsets = {left:10}
      this.layoutMode = "r"
    }
    const toBottom = ()=>{
      DragCtrl.menu?.moveWindowTo(bMR.TL.x,bMR.TL.y);
      this.horizon = HorizontalAlign.Center
      this.vertical = FlexAlign.Start
      this.offsets = {top:30}
      this.layoutMode = "b"
    }


    if (Zone.contain(tMR,tR,{x:true,y:false})) {
      cLog.detail(TAG,"in TOP !!!")
      toTop()
    }else if (Zone.contain(rMR,rR,{x:true,y:false}) && Zone.contain(lMR,lR,{x:true,y:false})){
      if (sX > (Dw - sX - Re.size.width)) {
        cLog.detail(TAG,"in Left !!!")
        toLeft()
      }else {
        cLog.detail(TAG,"in Right !!!")
        toRight()
      }
    }else if (Zone.contain(rMR,rR,{x:true,y:false})){
      cLog.detail(TAG,"in Right !!!")
      toRight()
    }else if (Zone.contain(lMR,lR,{x:true,y:false})){
      cLog.detail(TAG,"in Left !!!")
      toLeft()
    }else if (Zone.contain(bMR,bR,{x:true,y:false})){
      cLog.detail(TAG,"in Bottom !!!")
      toBottom()
    }


    return show
  }
}


@ComponentV2
export struct DragMenus_ {
  @Require @Param param:MenusParam

  build() {
    Column(){
      if (this.update(DragCtrl.currantNode)){}
      else if (DragCtrl.currantNode == undefined){}
      else if (DragCtrl.currantNode.type == "TextTime"){
        TextTimeMenu({node:DragCtrl.currantNode as TextTimeNodeCtrl,layoutMode:"t"})
      }
    }
    .borderWidth(3)
    .borderColor("#65000000")
    .borderRadius(25)
    .size({width:this.param.size.width*50,height:this.param.size.height*50})
  }

  @Builder
  back(){
    ForeDrag({Show:this.param.isDrag})
      .size({width:`calc(${this.param.rectangle?.size.width}px + 20vp)`,height:`calc(${this.param.rectangle?.size.height}px + 20vp)`})
      .offset({bottom:10,right:10})
  }

  update(node:NodeCtrl|undefined):boolean{
    this.param.size = MenuSize.get(node?.type??'')??{width:0,height:0}
    return false
  }
}

@Builder
function Builder_(param:MenusParam) {
  DragMenus_({param:param})
}

@ObservedV2
export class MenusParam extends NodeParam{
  override type: string = "DragMenus"

  constructor() {
    super()
  }
}

export class DragMenus_NodeCtrl extends NodeCtrl {
  public override type: string = "DragMenus"
  public override node: BuilderNode<[MenusParam]> | null = null;
  public override param:MenusParam


  constructor(param:MenusParam) {
    super(param);
    this.param = param
    this.param.id = this.id
  }

  makeNode(context: UIContext): FrameNode | null {
    this.node = new BuilderNode(context);
    this.node.build(wrapBuilder<[MenusParam]>(Builder_),this.param)
    return this.node.getFrameNode();
  }
}