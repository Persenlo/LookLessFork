import { BuilderNode, NodeController, UIContext } from "@kit.ArkUI";
import { cLog } from "../Util/cLog";
import { CPUUsageBuilder, CPUUsageParam } from '../UI/components/common/performance/cpu'
import { TextTimeParam, TextTimeParamBuilder } from '../UI/components/common/time'
import {  NodeParam, ParamInstance } from "./NodeParam";
import { Live2DBuilder, Live2DParam } from "../UI/components/common/live2d";
import { PowerUsageBuilder, PowerUsageParam } from "../UI/components/common/performance/power";
import { CloseAppUsageBuilder, CloseAppUsageParam } from "../UI/components/common/closeApp";
import { AppBuilder, AppParam } from "../UI/components/common/app";
import { AlbumBuilder, AlbumParam } from "../UI/components/background/album";
import { LiquidFlowBuilder, LiquidFlowParam } from "../UI/components/background/liquidFlow";

const TAG = "NodeCtrl"

export const ComponentBuilders:([string,WrappedBuilder<[NodeParam]>])[] = [
  ["TextTime",wrapBuilder<[NodeParam]>(TextTimeParamBuilder)],
  ["Live2D",wrapBuilder<[NodeParam]>(Live2DBuilder)],

  ["CPUUsage",wrapBuilder<[NodeParam]>(CPUUsageBuilder)],
  ["PowerUsage",wrapBuilder<[NodeParam]>(PowerUsageBuilder)],

  ["CloseAppUsage",wrapBuilder<[NodeParam]>(CloseAppUsageBuilder)],
  ["App",wrapBuilder<[NodeParam]>(AppBuilder)],

  ["Album",wrapBuilder<[NodeParam]>(AlbumBuilder)],
  ["LiquidFlow",wrapBuilder<[NodeParam]>(LiquidFlowBuilder)],
]

export const ParamGenerates:([string,()=>NodeParam])[] = [
  ["ParamInstance",()=>{return new ParamInstance()}],
  ["TextTime",()=>{return new TextTimeParam()}],
  ["Live2D",()=>{return new Live2DParam()}],

  ["CPUUsage",()=>{return new CPUUsageParam()}],
  ["PowerUsage",()=>{return new PowerUsageParam()}],

  ["CloseAppUsage",()=>{return new CloseAppUsageParam()}],
  ["App",()=>{return new AppParam('')}],

  ["Album",()=>{return new AlbumParam()}],
  ["LiquidFlow",()=>{return new LiquidFlowParam()}],
]



export class NodeCtrl extends NodeController {
  public id:string
  public index:number = 0 //
  public type:string = 'NodeCtrl'
  public param:NodeParam = new ParamInstance()
  public node: BuilderNode<[NodeParam]> | null = null;

  public static builderMap:Map<string,WrappedBuilder<[NodeParam]>> = new Map(ComponentBuilders)
  public static paramMap:Map<string,()=>NodeParam> = new Map(ParamGenerates)

  constructor(param:NodeParam) {
    super()
    this.id = param.id
    this.type = param.type
    this.param = param
  }

  makeNode(context: UIContext): FrameNode | null {
    if(this.node !== null){
      return this.node.getFrameNode()
    }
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
    cLog.detail(TAG,`type: ${json["type"]}`)
    const obj = (NodeCtrl.paramMap.get(json["type"])??(()=>{return new ParamInstance()}))() as object
    const keys = NodeCtrl.getKeys(obj)
    keys.forEach((prop)=>{
      obj[prop] = json[prop]
    })
    return new NodeCtrl(obj as NodeParam)
  }

  private static getKeys(obj:object){
    const keys = Object.keys(obj)
    cLog.detail(TAG,`keys: ${JSON.stringify(keys)}`)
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