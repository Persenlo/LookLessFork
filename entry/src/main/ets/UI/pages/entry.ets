import { Live2D } from 'live2d'
import { LengthMetrics, LengthMetricsUnit, LengthUnit, PathShape, window } from '@kit.ArkUI'
import Show from '../../Data/Show'
import { Desk } from '../component/Desk'
import { TopBar } from '../component/TopBar'
import { Personal } from '../../Data/Personal'
import { resourceManager } from '@kit.LocalizationKit'
import { Blurs, BlurText } from 'blurs'
import { ForeDrag } from '../component/base/ForeDrag'
import { DragCorner } from '../component/base/DragCorner'
import { TextTime_ } from '../component/common/time'
import { command, get, SweetMusicClint, SweetMusicSever } from '../../Util/SweetMusicController'
import { cLog } from '../../Util/cLog'
import { drawing } from '@kit.ArkGraphics2D'
import { fileIo as fs } from "@kit.CoreFileKit"
import { DragLayer } from '../component/DragLayer'
import { Dot } from '../../Definition/base/Point'
import { View } from '../component/View'
import { Preview } from './preview'
import { ParamInstance } from '../../Class/NodeParam'

const TAG = "entry"

@Entry
@ComponentV2
struct entry {
  isHover:boolean = false
  isTouch:boolean = false
  pinch:number = 0

  @Local initDone:boolean = false
  @Local fontSize:number = 25


  clint:SweetMusicClint|undefined

  aboutToAppear() {
    resourceManager.getSystemResourceManager().getSymbol($r("sys.symbol.plus"))
    Blurs.init(this.getUIContext()).then(()=>{
      this.initDone = true
      cLog.info(TAG,"blurs init done")
    });

    cLog.error(TAG,`tttt: ${JSON.stringify([ new ParamInstance,new ParamInstance()])}`)

  }



  build() {
    Stack(){
      //TODO 背景组件


      if(this.initDone){
        View()
          .clip(true)
          .offset({bottom:Show.preview ? 25 : 0})
          .scale({x:Show.preview ? 0.75 : 1,y:Show.preview ? 0.75 : 1})
          .borderRadius(Show.preview ? 25 : 0)
          .borderWidth(Show.preview ? 3 : 0)
          .borderColor("#32ffffff")
          .hitTestBehavior(Show.preview ? HitTestMode.Block : HitTestMode.Transparent)
          .onClick(()=>{
            if (Show.preview) {
              animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
                Show.preview = false
              })
            }
          })
      }

      if (Show.preview){
        Preview()
      }


      DragLayer()

      TopBar()
        .visibility(true?Visibility.Visible:Visibility.Hidden)
    }
    .size({width:"100%",height:"100%"})
    .alignContent(Alignment.TopStart)
    .gesture(
      PinchGesture({ fingers: 2 }) // 三指捏合手势，用于缩放操作
        .onActionUpdate((event)=>{
          this.pinch = event.scale
        })
        .onActionEnd((event: GestureEvent) => {
          if (this.pinch < 1) {
            animateToImmediately({duration:200,curve:Personal.springCurve},()=>{
              Show.preview = true
            })
          }
          console.info('Pinch end')
        })
    )
  }
}

// Live2D({
//   baseDir:"/storage/Users/currentUser/Download/ai.Lookless.Liquid/Resources/",
//   model:"Hiyori",
//   uiContext:this.getUIContext()
// })
