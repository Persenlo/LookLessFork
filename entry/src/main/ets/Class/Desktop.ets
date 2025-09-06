import { Live2DNodeCtrl, Live2DParam } from "../UI/component/common/live2d"
import { TextTimeNodeCtrl, TextTimeParam } from "../UI/component/common/time"
import { NodeCtrl } from "./NodeCtrl"
import { cLog } from "../Util/cLog"
import { componentUtils } from "@kit.ArkUI"
import { Dot } from "../Definition/base/Point"
import { DragMenus_NodeCtrl, MenusParam } from "../UI/component/Menus"

const TAG = "Desktop"
@ObservedV2
export class Desktop{
  id:string = `desk${Date.now()}${Math.floor(Math.random()*1000)}`
  public rectangle:componentUtils.ComponentInfo|undefined
  public size:Size = { width: 1, height: 1 }

  @Trace sizeMap:Map<number,Size> = new Map()
  @Trace positionMap:Map<number,Dot.Point> = new Map()
  @Trace nodes: Array<NodeCtrl |undefined> = [
    new TextTimeNodeCtrl(new TextTimeParam()),
    //new DragMenus_NodeCtrl(new MenusParam()),
    //new Live2DNodeCtrl(new Live2DParam()),
   // new TextTimeNodeCtrl(new TextTimeParam()),
    //new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),
    // new TextTimeNodeCtrl(new TextTimeParam()),

  ]

  constructor() {
    this.updateNodeInfo()
  }

  public updateNodeInfo(){
    this.sizeMap.clear()
    this.positionMap
    this.nodes.forEach((node,index)=>{
      this.sizeMap.set(index,node?.param.size??{width:0,height:0})
      this.positionMap.set(index,node?.param.position??{x:0,y:0})
      // cLog.error(TAG,`position: ${JSON.stringify(this.positionMap.get(index))}`)
      // cLog.error(TAG,`size: ${JSON.stringify(this.sizeMap.get(index))}`)
    })
  }

  alignNodes(){

    this.nodes.forEach((node)=>{

    })
  }
}