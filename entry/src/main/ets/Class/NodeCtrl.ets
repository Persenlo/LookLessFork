import { BuilderNode, NodeController, UIContext } from "@kit.ArkUI";
import { NodeParam } from "./NodeParam";

export class NodeCtrl extends NodeController {
  public id:string
  public index:number = 0
  public type:string = 'NodeCtrl'
  public param:NodeParam = new NodeParam()
  public node: BuilderNode<[NodeParam]> | null = null;



  makeNode(uiContext: UIContext): FrameNode | null {
    throw new Error("Method not implemented.");
  }

  constructor(param:NodeParam) {
    super()
    this.id = param.id
  }

  update(param:NodeParam) {
    this.node?.update(param);
  }
}