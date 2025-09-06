import { componentUtils } from '@kit.ArkUI'
import { Dot } from '../Definition/base/Point'

@ObservedV2
export class NodeParam{
  public id:string = Date.now().toString()+String(Math.random())
  public readonly type:string = "NodeParam"
  @Trace public size:Size = {width:0,height:0}
  @Trace public position:Dot.Point = {x:0,y:0}
  @Trace public isDrag:boolean = false
  @Trace public rectangle:componentUtils.ComponentInfo|undefined = undefined
}
