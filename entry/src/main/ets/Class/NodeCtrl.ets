import { BuilderNode, NodeController, UIContext } from "@kit.ArkUI";
import { NodeParam, ParamInstance } from "./NodeParam";

export class NodeCtrl extends NodeController {
  public id:string
  public index:number = 0 //
  public type:string = 'NodeCtrl'
  public param:NodeParam = new ParamInstance()
  public node: BuilderNode<[NodeParam]> | null = null;

  public static builderMap:Map<string,WrappedBuilder<[NodeParam]>> = new Map()
  public static paramMap:Map<string,()=>NodeParam> = new Map()

  constructor(param:NodeParam) {
    super()
    this.id = param.id
    this.type = param.type
    this.param = param
  }

  makeNode(context: UIContext): FrameNode | null {
    this.node = new BuilderNode(context);
    this.node.build(NodeCtrl.builderMap.get(this.param.type),this.param)
    return this.node.getFrameNode();
  }

  update(param:NodeParam) {
    this.node?.update(param);
  }


  public toJson():object{
    const keys = NodeCtrl.getKeys(this.param)
    const json:object = JSON.parse("{}")
    const that:object = this.param
    keys.forEach((prop)=>{
      json[prop] = that[prop]
    })
    return json
  }


  public static fromJson(json:object):NodeCtrl{
    const obj = (NodeCtrl.paramMap.get(json["type"])??(()=>{return new ParamInstance()}))() as object
    const keys = NodeCtrl.getKeys(obj)
    keys.forEach((prop)=>{
      obj[prop] = json[prop]
    })
    return new NodeCtrl(obj as NodeParam)
  }

  private static getKeys(obj:object){
    const keys = Object.keys(obj)
    const ignore = ["rectangle","register","id","isDrag"]
    keys.forEach((key,index)=>{
      const prop = key.replace("__ob_","")
      keys[index] = prop
    })
    ignore.forEach((remove)=>{
      const index = keys.indexOf(remove)
      if (index !=  -1) {
        keys.splice(index,1)
      }
    })
    //console.error(`object Keys: ${JSON.stringify(keys)}`)
    return keys
  }
}