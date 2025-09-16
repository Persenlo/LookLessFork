import { BlurText } from "blurs"
import { AppCtrl } from "../../../Class/AppCtrl"
import { NodeCtrl } from "../../../Class/NodeCtrl"
import { NodeParam } from "../../../Class/NodeParam"
import { MenuLayoutMode } from "../Menus"

const TAG = "App"


@ObservedV2
export class AppParam extends NodeParam {
  override readonly type: string = "App"
  @Trace image:Resource  = $r("app.media.startIcon")
  path:string

  constructor(path:string,image?:Resource) {
    super()
    this.path = path
    this.image = image??$r("app.media.startIcon")
    this.size = {width:2,height:2}
  }
}

@Builder
export function AppBuilder(param:NodeParam) {
  App({param:param as AppParam})
    .hitTestBehavior(HitTestMode.Transparent)
}

@ComponentV2
export struct App{
  @Require @Param param:AppParam

  build() {
    Image(this.param.image)
    .id(this.param.id)
    .draggable(false)
    .padding(7)
    .size({width:this.param.size.width*50,height:this.param.size.height*50})
    .onClick(()=>{
      AppCtrl.entry(this.param.path)
    })
  }
}

@ComponentV2
export struct AppMenu {
  @Require @Param node:NodeCtrl
  @Require @Param layoutMode:MenuLayoutMode

  @Local param:AppParam = this.node.param as AppParam
  @Local mode:"layout"|"font"|"color"|"other" = "layout"

  @Local _size:number = 0
  @Local _color:ResourceColor = "#34ffffff"

  ctrl:SwiperController = new SwiperController()
  fonts:string[] = []

  timer:number = 0

  aboutToAppear(): void {
    this.param = this.node.param as AppParam
   // this.param.color??"#34ffffff"
    this._size = this.param.size.width
  }

  toHorizon(mode:MenuLayoutMode):HorizontalAlign{
    switch (mode){
      case "t" : return HorizontalAlign.Center
      case "b" : return HorizontalAlign.Center
      case "l" : return HorizontalAlign.End
      case "r" : return HorizontalAlign.Start
      default :return HorizontalAlign.Center
    }
  }


  build() {
  }

}

@Extend(Text)
function text4slider(){
  .fontSize(14)
  .fontColor(Color.White)
  .fontWeight(500)
  .margin({left:10})
}

@Extend(Slider)
function theSlider(){
  .width(140)
  .blockColor('#ffffffff')
  .trackColor('#27000000')
  .selectedColor('#59000000')
}