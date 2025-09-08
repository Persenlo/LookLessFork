import { TextTimeParam } from "../UI/component/common/time"
import { NodeCtrl } from "./NodeCtrl"
import { cLog } from "../Util/cLog"
import { componentUtils } from "@kit.ArkUI"
import { Dot } from "../Definition/base/Point"
import { DragMenus_NodeCtrl, MenusParam } from "../UI/component/Menus"
import { BackGround } from "./BackGround"
import Global from "../Data/Global"
import { fileIo as fs } from '@kit.CoreFileKit'
import { NodeParam, ParamInstance } from "./NodeParam"
import { DragCtrl } from "../UI/component/DragLayer"
import { JSON } from "@kit.ArkTS"

const TAG = "Desktop"
@ObservedV2
export class Desktop{
  id:string = `desk${Date.now()}}`
  public rectangle:componentUtils.ComponentInfo|undefined
  @Trace public size:Size = { width: 1, height: 1 }
  @Trace public background:BackGround|undefined


  @Trace nodes: Array<NodeCtrl |undefined> = [
    new NodeCtrl(new TextTimeParam()),
    //new DragMenus_NodeCtrl(new MenusParam()),
    //new Live2DNodeCtrl(new Live2DParam()),
  ]

  constructor(ID?:string) {
    if (ID != undefined) { this.id = ID }
    return
    const path = `${Global.FilesURI}Desk/${this.id}/`
    this.background = new BackGround(path)
    if ( ! fs.accessSync(path+'desk')) {
      this.save()
    }
    const json = JSON.parse(fs.readTextSync(path+'desk')) as object
  }

  public save(){
    const path = `${Global.FilesURI}Desk/${this.id}/`
    const file = fs.openSync(path+'desk',fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE|fs.OpenMode.TRUNC)
    const json = JSON.parse("{}") as object
    json["id"] = this.id
    json["size"] = this.size
    json["node"] = this.nodeToJson()
    json["background"] = this.background?.toJson()
    fs.writeSync(file.fd,JSON.stringify(json))
    fs.close(file)
  }

  nodeToJson(){
    let json:object[] = []
    this.nodes.forEach((node)=>{
      json.push(node?.toJson()??(DragCtrl.currantNode?.toJson()??JSON.parse(`{"type":"ParamInstance","size":{"width":0,"height":0},"position":{"x":0,"y":0}}`)as object))
    })
    return json
  }

  static jsonToNode(objs:object[]):Array<NodeCtrl>{
    const nodes:Array<NodeCtrl> = []
    objs.forEach((obj)=>{
      nodes.push(NodeCtrl.fromJson(obj))
    })
    return nodes
  }
}