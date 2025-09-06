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
function Builder_(param:Live2DParam) {
  Live2D_({param:param})
}

export class Live2DNodeCtrl extends NodeCtrl {
  public override type: string = "Live2D"
  public override node: BuilderNode<[Live2DParam]> | null = null;
  public override param:Live2DParam


  constructor(param:Live2DParam) {
    super(param);
    this.param = param
    this.param.id = this.id
  }

  makeNode(context: UIContext): FrameNode | null {
    this.node = new BuilderNode(context);
    this.node.build(wrapBuilder<[Live2DParam]>(Builder_),this.param)
    return this.node.getFrameNode();
  }
}