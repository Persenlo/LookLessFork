import { Desktop } from "../../Class/Desktop"
import { common2D, drawing } from "@kit.ArkGraphics2D"
import WindowUtil from "../../Util/WindowUtil"
import { DragCtrl } from "./DragLayer"
import { NodeCtrl } from "../../Class/NodeCtrl"
import { cLog } from "../../Util/cLog"
import { Dot } from "../../Definition/base/Point"
import { vibrator } from "@kit.SensorServiceKit"
import { BusinessError } from "@kit.BasicServicesKit"


const TAG = "Desk"

@ComponentV2
export struct Desk{
  @Require @Param desk:Desktop
  draw:undefined|DotsDraw
  isDrag:boolean = false
  scroller:Scroller = new Scroller()

  aboutToAppear(): void {
    this.desk.size.width = Math.floor(this.getUIContext().px2vp(WindowUtil.DisplayWidthPx)/50)-1
    this.desk.size.height = Math.floor(this.getUIContext().px2vp(WindowUtil.DisplayHeightPx)/50)-1
    cLog.detail(TAG,`deskSize: ${JSON.stringify(this.desk.size)}`)
    this.draw = new DotsDraw(this.desk.size,this.getUIContext())
  }

  build() {
    RelativeContainer(){
        ForEach(this.desk.nodes,(node:NodeCtrl|undefined,index:number)=>{
          Row() {
            this.node(node)
          }
          .size(this.sizeOption(node))
          .alignRules(this.rule(node))

        },(node:NodeCtrl|undefined,index:number)=>{
          if (node) { node.index = index }
          return `${index}${node?.type}${node?.id}`
        })
    }
    .id(this.desk.id)
    .size({width:this.desk.size.width*50,height:this.desk.size.height*50})
    .drawModifier(this.draw)
    .hitTestBehavior(HitTestMode.Transparent)
    .guideLine(this.guideLineS(this.desk.size))
    .onAppear(()=>{
      this.desk.rectangle = this.getUIContext().getComponentUtils().getRectangleById(this.desk.id)
    })
    .onAreaChange(()=>{
      this.desk.rectangle = this.getUIContext().getComponentUtils().getRectangleById(this.desk.id)
    })
  }

  @Builder
  node(node:NodeCtrl|undefined){
    if (node !== undefined) {
      NodeContainer(node)
        .size({width:node.param.size.width*50,height:node.param.size.height*50})
        .gesture(
          LongPressGesture({ repeat: false })
            .onAction((event: GestureEvent) => {
              cLog.detail(TAG,'press')
              if (event && node) {
                node.param.updateRectangle(this.getUIContext())
                DragCtrl.moveTo(this.getUIContext(),node)
                vibrator.startVibration({type:"preset",effectId:'h'},{usage:'notification'},(e:BusinessError)=>{
                })
              }
            })
        )
    }else {
      Row()
        .size({width:"100%",height:"100%"})
        .borderRadius(25)
        .borderWidth(3)
        .borderColor("#4dffffff")
    }
  }

  rule(node:NodeCtrl|undefined):AlignRuleOption{
    if (node == undefined) {
      return {
        left: { anchor: `guidelineX${DragCtrl.currantNode?.param.position.x??0}`, align: HorizontalAlign.Start },
        top: { anchor: `guidelineY${DragCtrl.currantNode?.param.position.y??0}`, align: VerticalAlign.Top }
      }
    }
    return {
      left: { anchor: `guidelineX${node.param.position?.x??0}`, align: HorizontalAlign.Start },
      top: { anchor: `guidelineY${node.param.position?.y??0}`, align: VerticalAlign.Top }
    }
  }

  sizeOption(node:NodeCtrl|undefined):SizeOptions{
    if (node == undefined) {
      return {
        width:(DragCtrl.currantNode?.param?.size.width??0)*50,
        height:(DragCtrl.currantNode?.param?.size.height??0)*50
      }
    }
    return {
      width:(node?.param?.size.width??0)*50,
      height:(node?.param?.size.height??0)*50
    }
  }

  guideLineS(size:Size):GuideLineStyle[]{
    let a:GuideLineStyle[] = []
    let offset = 0
    for (let index = 0; index < size.width; index++) {
      a.push({ id: `guidelineX${index}`, direction: Axis.Vertical, position: { start: offset } })
      offset += 50
    }
    offset = 0
    for (let index = 0; index < size.height; index++) {
      a.push({ id: `guidelineY${index}`, direction: Axis.Horizontal, position: { start: offset } })
      offset += 50
    }
    //cLog.error(TAG,JSON.stringify(a))
    return a
  }


}


@ObservedV2
class DotsDraw extends DrawModifier  {
  @Trace isShow:boolean = false
  uiC:UIContext
  readonly size:Size
  constructor(size:Size,UIContext:UIContext) {
    super()
    this.uiC = UIContext
    this.size = size
  }
  drawBehind(context: DrawContext): void {
    if (!this.isShow) { return }
    const canvas = context.canvas
    const v = 255
    const brush = new drawing.Brush()
    brush.setColor({alpha:122,red:v,green:v,blue:v})
    canvas.attachBrush(brush)
    const path = new drawing.Path()

   try{
     for (let horiz = 0; horiz <= this.size.width; horiz++) {
       for (let vertical = 0; vertical <= this.size.height; vertical++) {
         path.addCircle(
           this.uiC.vp2px(horiz*50+25),
           this.uiC.vp2px(vertical*50+25),
           15,
           drawing.PathDirection.CLOCKWISE
         )
       }
     }
     let point1 : common2D.Point3d = {x: this.uiC.vp2px(this.size.width*50/2) , y: this.uiC.vp2px(this.size.height*50/2) , z:20};
     let point2 : common2D.Point3d = {x: this.uiC.vp2px(this.size.width*50/2) , y: this.uiC.vp2px(this.size.height*50/2) , z:70};
     let color1 : common2D.Color = {alpha:155,red:0,green:0,blue:0}
     let color2 : common2D.Color = {alpha:0,red:194,green:194,blue:194}
     let shadowFlag : drawing.ShadowFlag = drawing.ShadowFlag.ALL;
     canvas.drawShadow(path, point1, point2, 30, color1, color2, shadowFlag);
     canvas.drawPath(path)
   }catch (err) {
      console.error(`drawBehind: size:${JSON.stringify(this)}`)
   }
  }
}

// Live2D({
//   baseDir:"/storage/Users/currentUser/Download/ai.Lookless.Liquid/Resources/",
//   model:"Hiyori",
//   uiContext:this.getUIContext()
// })
//   .width("40%")