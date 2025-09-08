    //this.onChange()import { BlurText } from "blurs";
import { BuilderNode, componentUtils, NodeController } from "@kit.ArkUI";
import { ForeDrag } from "../base/ForeDrag";
import { NodeCtrl } from "../../../Class/NodeCtrl";
import { NodeParam } from "../../../Class/NodeParam";
import { cLog } from "../../../Util/cLog";
import { Live2D } from "live2d";

const TAG = "Live2D"

@ObservedV2
export class Live2DParam extends NodeParam{
  override type: string = "Live2D"
  public register = (()=>{
    NodeCtrl.paramMap.set(this.type,()=>{return new Live2DParam()})
    NodeCtrl.builderMap.set(this.type,wrapBuilder<[NodeParam]>(Builder_))
  })()


  @Trace baseDir:string ="/storage/Users/currentUser/Download/ai.Lookless.Liquid/Resources/"
  @Trace model:string ="Hiyori"

  constructor() {
    super()
    this.size.width = 6
    this.size.height = 15
  }
}

@ComponentV2
export struct Live2D_ {
  @Require @Param param:Live2DParam

  build() {
    Live2D({
      baseDir:this.param.baseDir,
      model:this.param.model,
      uiContext:this.getUIContext()
    })
      .id(this.param.id)
      .size({width:this.param.size.width*50,height:this.param.size.height*50})
      .overlay(this.back,{align:Alignment.TopStart})
      .hitTestBehavior(HitTestMode.Transparent)
      .onAppear(()=>{
        this.param.rectangle = this.getUIContext().getComponentUtils().getRectangleById(this.param.id)
      })
  }

  @Builder
  back(){
    ForeDrag({Show:this.param.isDrag})
      .size({width:`calc(${this.param.rectangle?.size.width}px + 20vp)`,height:`calc(${this.param.rectangle?.size.height}px + 20vp)`})
      .offset({bottom:10,right:10})
  }

}

@Builder
function Builder_(param:NodeParam) {
  Live2D_({param:param as Live2DParam})
}