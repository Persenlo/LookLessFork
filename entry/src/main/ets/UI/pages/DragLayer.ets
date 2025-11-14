import { NodeCtrl } from "../../Class/NodeCtrl"
import { cLog } from "../../Util/cLog"
import { DeskCtrl } from "../../Class/DeskCtrl"
import { Zone } from "../../Definition/base/Zone"
import { Dot } from "../../Definition/base/Point"
import WindowUtil from "../../Util/WindowUtil"
import { componentUtils, promptAction, window } from "@kit.ArkUI"
import { BusinessError } from "@kit.BasicServicesKit"
import { ForeDrag } from "../components/base/ForeDrag"

const TAG = "DragLayer"

@ObservedV2
export class DragCtrl{
  @Trace static currantNode:NodeCtrl|undefined = undefined

  @Trace static menuShow:boolean = false
  @Trace static menuOffset:Edges = {}
  @Trace static menuAlign:AlignRuleOption = {}
  static menuDirection:"t"|"b"|"l"|"r" = "t"
  static menu:window.Window|undefined

  static dragInitDone:boolean = false

  // common

  static moveTo(uiContext:UIContext,node:NodeCtrl){
    if(node){
      node.param.updateRectangle(uiContext)
    }
    const nodes = DeskCtrl.deskCurrant.nodes
    const index = node.index
    if(DragCtrl.currantNode){
      nodes[index] = DragCtrl.currantNode
      DragCtrl.currantNode = undefined
      cLog.info(TAG,`node:${nodes[index]?.param.type}${nodes[index]?.param.id} 下树`)

      DeskCtrl.deskCurrant.save()

      setTimeout(()=>{
        uiContext.animateTo({duration:200},()=>{
          if (nodes[index] !== undefined) {
            (nodes[index] as NodeCtrl).param.isDrag = false
            cLog.error(TAG,"drag:"+String((nodes[index] as NodeCtrl).param.isDrag))
          }
        })
      },200)
    }else {
      DragCtrl.currantNode = nodes[index]
      nodes[index] = undefined
      cLog.info(TAG,`node:${node?.param.type}${node?.param.id} 上树`)
      setTimeout(()=>{
        uiContext.animateTo({duration:200},()=>{
         try {
           if (DragCtrl.currantNode) {
             DragCtrl.currantNode.param.isDrag = true
             cLog.detail(TAG,"drag:"+String(DragCtrl.currantNode.param.isDrag))
           }
         }catch (err) {
           cLog.error(TAG,`drag failed: ${JSON.stringify(err)}`)
         }
        })
      },200)
    }
  }

  // menus

  static async initMenu(){
    WindowUtil.Stage?.createSubWindow("Menu", (err: BusinessError, data) => {
      if (err.code) {
        cLog.fatal(TAG,`组件菜单窗口创建失败：${JSON.stringify(err)}`)
        return
      }
      DragCtrl.menu = data;
      data.moveWindowTo(300,300);
      data.resize(1, 1);
      data.setUIContent("UI/component/Menus", (err: BusinessError) => {
        if (err.code) {
          cLog.error(TAG,`组件菜单窗口加载页面失败：${JSON.stringify(err)}`)
          return
        }
        if (DragCtrl.menu == undefined){
          cLog.fatal(TAG,`组件菜单窗口不存在！？：${JSON.stringify(err)}`)
          return
        }
        DragCtrl.menu.setWindowBackgroundColor("#00000000")
        try {
          const shadow = 0.0
          cLog.detail(TAG,`shadow: ${shadow}`)
          DragCtrl.menu.setWindowShadowRadius(shadow)
        }catch (err) {
          cLog.error(TAG,`设置阴影失败：${JSON.stringify(err)}`)
        }
        cLog.info(TAG,`Menu初始化完成`)
      });

    })
  }

  static openMenu(){
    if (DragCtrl.menu == undefined) { return }
    DragCtrl.menuShow = true
    DragCtrl.menu.showWindow((err)=>{
      if (err.code !== 0) {
        cLog.error(TAG,`Menu窗口显示失败：${JSON.stringify(err)}`)
        return
      }
      try {
        DragCtrl.menu?.setWindowShadowRadius(0.0)
      }catch (e) {
      }
      cLog.detail(TAG,'openMenu')
    })
  }

  static closeMenu(){
    if (DragCtrl.menu == undefined) { return }
    DragCtrl.menuShow = false
    DragCtrl.menu.minimize((err)=>{
      if (err.code !== 0) {
        cLog.error(TAG,`Menu窗口关闭失败：${JSON.stringify(err)}`)
        return
      }
      cLog.detail(TAG,'closeMenu')
    })
  }
}

@ComponentV2
export struct DragLayer{
  @Local oX:number = 0
  @Local oY:number = 0

  @Local touch:boolean = false

  sX:number = 0 // 初始点击坐标
  sY:number = 0

  @Local cX:number = 0 // 移动时手指坐标
  @Local cY:number = 0 //用于缓存上一次手指信息

  Timer:number = 0
  taskCount:number = 0
  timeStart:number = 0

  aboutToAppear(): void {
    DragCtrl.initMenu()
  }

  build() {
    RelativeContainer(){
      RelativeContainer(){
        NodeContainer(DragCtrl.currantNode)
          .id("DragNode")
          .hitTestBehavior(HitTestMode.Default)
          .clickEffect({level:ClickEffectLevel.LIGHT})
          .overlay(this.back(),{align:Alignment.TopStart})
      }
      .clip(false)
      .hitTestBehavior(HitTestMode.Default)
      .size(this.toSize(DragCtrl.currantNode))
      .offset({
        x: this.toOffset(this.oX,DragCtrl.currantNode,this.touch).x ,//+ 32,
        y: this.toOffset(this.oY,DragCtrl.currantNode,this.touch).y //+ 31
      })
      .onTouch((event)=>{
        switch (event.type){
          case TouchType.Down :
            this.down(event)
            break
          case TouchType.Move :
            this.move(event)
            break
          case TouchType.Up :
            this.upOrCancel(event)
            break
          case TouchType.Cancel :
            this.upOrCancel(event)
            break
        }
      })

    }
    .size({width:"100%",height:"100%"})
    .hitTestBehavior(DragCtrl.currantNode?.param.isDrag??false?HitTestMode.Default : HitTestMode.Transparent)
    .onTouch((event)=>{
        if (event.type == TouchType.Down) {
          if(DragCtrl.currantNode != undefined && !this.judgeFocus(event) ){
            DragCtrl.moveTo(this.getUIContext(),DragCtrl.currantNode)
          }
        }
    })
  }

  @Builder
  back(){
    ForeDrag({Show:DragCtrl.currantNode?.param.isDrag??false,node:DragCtrl.currantNode})
      .size({width:`calc(${DragCtrl.currantNode?.param.rectangle?.size.width}px + 20vp)`,height:`calc(${DragCtrl.currantNode?.param.rectangle?.size.height}px + 20vp)`})
      .offset({bottom:10,right:10})
  }

  toSize(node:NodeCtrl|undefined):SizeOptions{
    if (node !== undefined) {
      return {width:node.param.size.width*50,height:node.param.size.height*50}
    }else {
      return {width:0,height:0}
    }
  }

  down(event: globalThis.TouchEvent) {
    this.timeStart = Date.now()
    if (DragCtrl.currantNode != undefined) {
      DragCtrl.currantNode.param.updateRectangle(this.getUIContext())
    }
    this.sX = event.touches[0].x
    this.sY = event.touches[0].y
    this.touch = true
  }

  move(event: globalThis.TouchEvent) {
    this.oX = event.touches[0].x - this.sX
    this.oY = event.touches[0].y - this.sY

    const dX = Math.abs(event.touches[0].x - this.cX)
    const dY = Math.abs(event.touches[0].y - this.cY)

    this.cX = event.touches[0].x
    this.cY = event.touches[0].y

    if(dX > 0.5 || dY > 0.5){
      this.taskCount ++
      this.changePosition(this.taskCount)
    }
  }

  upOrCancel(event: globalThis.TouchEvent) {
    const delta = Date.now() - this.timeStart
    if (delta < 500 && this.oX < 30 && this.oY < 30){
      if (DragCtrl.menuShow) {
        DragCtrl.closeMenu()
      }else {
        DragCtrl.openMenu()
      }
    }
    this.getUIContext().animateTo({duration:200},()=>{
      this.touch = false
      this.oX = 0
      this.oY = 0
    })
    if (DragCtrl.currantNode != undefined) {
      DragCtrl.currantNode.param.updateRectangle(this.getUIContext())
    }
  }

  toOffset(num:number,node:NodeCtrl | undefined,touch:boolean):Dot.Point{
    const result:Dot.Point = {x:0,y:0}
    if (node == undefined){
      return result
    }

    //cLog.detail(TAG,`toOffset rectangle: ${JSON.stringify(DragCtrl.currantNode?.param.rectangle)}`)
    if (this.touch){
      result.x = this.px2Vp(DragCtrl.currantNode?.param.rectangle?.windowOffset.x??0) + this.oX
      result.y = this.px2Vp(DragCtrl.currantNode?.param.rectangle?.windowOffset.y??0)  + this.oY
    }else {
      const re = DeskCtrl.deskCurrant.rectangle
      const position = DragCtrl.currantNode?.param.position??{x:0,y:0}

      result.x = this.px2Vp(re?.windowOffset.x??0) + position.x * 50
      result.y = this.px2Vp(re?.windowOffset.y??0) + position.y * 50
    }

    //cLog.detail(TAG,`toOffset result: ${JSON.stringify(result)}`)
    return result
  }

  async changePosition(taskID:number){
    if (taskID !== this.taskCount) {
      return
    }
    //cLog.error(TAG,`changePosition`)
    const re = DeskCtrl.deskCurrant.rectangle
    //组件在窗口坐标上的顶点
    const wOX = this.px2Vp(re?.windowOffset.x??0)
    const wOY = this.px2Vp(re?.windowOffset.y??0)
    //桌面左上角顶点
    const x = this.px2Vp(DragCtrl.currantNode?.param.rectangle?.windowOffset.x??0) + this.oX
    const y = this.px2Vp(DragCtrl.currantNode?.param.rectangle?.windowOffset.y??0) + this.oY

    const ViewReact:Zone.rectangle = {
      TL:{x:wOX,y:wOY},
      BR:Dot.plus(
        {x:this.px2Vp(re?.size.width??0),y:this.px2Vp(re?.size.height??0)},
        {x:wOX,y:wOY}
      )
    }

    if (Zone.into(ViewReact,{x:x,y:y},{x:true,y:false})) {
      const dx = x - wOX
      const dy = y - wOY

      //cLog.error(TAG,`d:{x:${dx},y:${dy}}`)
      const position:Dot.Point = {
        x:Math.round(dx/50) ,
        y:Math.round(dy/50)
      }
      const index = DeskCtrl.deskCurrant.nodes.indexOf(undefined)
      if (Dot.equal(position,{
        x:DragCtrl.currantNode?.param.position?.x??0,
        y:DragCtrl.currantNode?.param.position?.y??0
      })) { return }

      if (index != -1) {
        this.getUIContext().animateTo({duration:200},()=>{
          if(DragCtrl.currantNode != undefined){
            DragCtrl.currantNode.param.position = position
            // clearTimeout(this.Timer)
            // this.Timer = setTimeout(()=>{
            //   DeskCtrl.deskCurrant.save()
            // },100)
          }
        })
      }else {
        cLog.error(TAG,`node not exist index:${index}`)
      }

    }
  }

  judgeFocus(event:globalThis.TouchEvent){
    const sX = DragCtrl.currantNode?.param.rectangle?.size.width??0
    const sY = DragCtrl.currantNode?.param.rectangle?.size.height??0

    const wX = DragCtrl.currantNode?.param.rectangle?.windowOffset.x??0
    const wY = DragCtrl.currantNode?.param.rectangle?.windowOffset.y??0

    const re:Zone.rectangle = {
      TL:{
        x:this.px2Vp(wX) + this.oX,
        y:this.px2Vp(wY) + this.oY },
      BR:{
        x:this.px2Vp(wX + sX) + this.oX,
        y:this.px2Vp(wY + sY) + this.oY
      }
    };
    const result = Zone.into(re,{x:event.touches[0].windowX,y:event.touches[0].windowY},{x:true,y:false})
    DragCtrl.closeMenu()
    return result
  }

  px2Vp(num:number){
    return this.getUIContext().px2vp(num)
  }

}