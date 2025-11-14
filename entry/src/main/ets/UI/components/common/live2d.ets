import { NodeCtrl } from "../../../Class/NodeCtrl";
import { NodeParam } from "../../../Class/NodeParam";
import { cLog } from "../../../Util/cLog";
import { Live2D } from "live2d";
import { Personal } from "../../../Data/Personal";
import { MenuLayoutMode } from "../Menus";

const TAG = "Live2D"

@ObservedV2
export class Live2DParam extends NodeParam{
  override type: string = "Live2D"


  @Trace baseDir:string|undefined = undefined//"/storage/Users/currentUser/Download/ai.Lookless.Liquid/Resources/"
  @Trace model:string|undefined = undefined //"Hiyori"

  constructor() {
    super()
    this.size.width = 5
    this.size.height = 8
  }
}

@ComponentV2
export struct Live2D_ {
  @Require @Param param:Live2DParam

  build() {
    RelativeContainer(){
      Live2D({
        baseDir:this.param.baseDir,
        model:this.param.model,
        uiContext:this.getUIContext()
      })
        .id(this.param.id)
        .zIndex(-10)
        .size({width:this.param.size.width*50,height:this.param.size.height*50})
        .hitTestBehavior(HitTestMode.Transparent)
        .onAppear(()=>{
          this.param.updateRectangle(this.getUIContext())
        })
        .alignRules({
          start:{anchor:"__container__",align:HorizontalAlign.Start},
          top:{anchor:"__container__",align:VerticalAlign.Top},
        })

      Row()
        .size({width:"100%",height:"15%"})
        .alignRules({
          start:{anchor:"__container__",align:HorizontalAlign.Start},
          top:{anchor:"__container__",align:VerticalAlign.Top},
        })
      Row()
        .size({width:"100%",height:"15%"})
        .alignRules({
          start:{anchor:"__container__",align:HorizontalAlign.Start},
          top:{anchor:"__container__",align:VerticalAlign.Bottom},
        })
      Row()
        .size({width:"15%",height:"100%"})
        .alignRules({
          start:{anchor:"__container__",align:HorizontalAlign.Start},
          top:{anchor:"__container__",align:VerticalAlign.Top},
        })
      Row()
        .size({width:"15%",height:"100%"})
        .alignRules({
          start:{anchor:"__container__",align:HorizontalAlign.End},
          top:{anchor:"__container__",align:VerticalAlign.Top},
        })
    }
    .size({width:this.param.size.width*50,height:this.param.size.height*50})
  }

}



@Builder
export function Live2DBuilder(param:NodeParam) {
  Live2D_({param:param as Live2DParam})
}

@ComponentV2
export struct Live2DMenu {
  @Require @Param node:NodeCtrl
  @Require @Param layoutMode:MenuLayoutMode

  @Local param:Live2DParam = new Live2DParam()
  @Local mode:"layout"|"font"|"color"|"other" = "layout"

  @Local _radius:number = 0
  @Local _saturation:number = 0
  @Local _brightness:number = 0
  @Local _color:ResourceColor = "#34ffffff"

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  timer:number = 0

  aboutToAppear(): void {
    this.param = this.node.param as Live2DParam
    cLog.detail(TAG,`fonts: ${JSON.stringify(this.fonts)}`)
  }


  build() {
    Column({space:10}){
      if ( this.layoutMode == 'b'){
      }

      Row(){
      }
      .clip(true)
      .borderRadius(15)
      .backgroundEffect(Personal.backEffect)
    }
    .onAreaChange((o,n)=>{
      cLog.detail(TAG,`size: ${JSON.stringify(n)}`)
    })
  }


}