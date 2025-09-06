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
    this.desk.size.width = Math.floor(WindowUtil.Width/50)-1
    this.desk.size.height = Math.floor(WindowUtil.Height/50)-1
    this.draw = new DotsDraw(this.desk.size,this.getUIContext())
  }

  build() {
    RelativeContainer(){
        ForEach(this.desk.nodes,(node:NodeCtrl|undefined,index:number)=>{
          Row() {
            this.node(node)
          }
          .size({
            width:(this.desk.sizeMap.get(index)?.width??0)*50,
            height:(this.desk.sizeMap.get(index)?.height??0)*50
          })
          .alignRules(this.rule(this.desk.positionMap.get(index)))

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
        .gesture(
          LongPressGesture({ repeat: false })
            .onAction((event: GestureEvent) => {
              if (event && node) {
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
        //.backgroundColor("#27ffffff")
    }
  }

  rule(position:Dot.Point|undefined):AlignRuleOption{
    //cLog.error(TAG,`rule position: ${JSON.stringify(position)}`)
    return {
      left: { anchor: `guidelineX${position?.x??0}`, align: HorizontalAlign.Start },
      top: { anchor: `guidelineY${position?.y??0}`, align: VerticalAlign.Top }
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