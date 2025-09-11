import { componentUtils } from '@kit.ArkUI'
import { Dot } from '../Definition/base/Point'
import { cLog } from '../Util/cLog'
import { NodeCtrl } from './NodeCtrl'

const TAG = "NodeParam"

@ObservedV2
export abstract class NodeParam{
  public abstract readonly type:string
  public abstract readonly register:void // 用于注册反序列化使用的生成函数

  public id:string = Date.now().toString()+String(Math.random())
  @Trace public size:Size = {width:0,height:0}
  @Trace public position:Dot.Point = {x:0,y:0}

  @Trace public isDrag:boolean = false
  @Trace public rectangle:componentUtils.ComponentInfo|undefined = undefined

  updateRectangle(uiContext:UIContext){
    this.rectangle = uiContext.getComponentUtils().getRectangleById(this.id)
    cLog.detail(TAG,`rectangle changed: ${JSON.stringify(this.rectangle)}`)
  }


}


@ObservedV2
export class ParamInstance extends NodeParam {
  public readonly type:string = "ParamInstance"
  public register = (()=>{
    NodeCtrl.paramMap.set(this.type,()=>{return new ParamInstance()})
  })()
}