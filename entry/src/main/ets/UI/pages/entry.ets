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

const TAG = "entry"

@Entry
@ComponentV2
struct entry {
  isHover:boolean = false
  isTouch:boolean = false

  @Local initDone:boolean = false

  @Local fontSize:number = 25

  clint:SweetMusicClint|undefined

  aboutToAppear() {
    resourceManager.getSystemResourceManager().getSymbol($r("sys.symbol.plus"))
    Blurs.init(this.getUIContext()).then(()=>{
      this.initDone = true
      cLog.info(TAG,"blurs init done")
    });
    // const sever = SweetMusicSever.init({
    //   onPlay:(data:string)=>{ return "Success"}
    // })
    //
    // this.clint = SweetMusicClint.init({})
    // this.clint?.operate("get","ee" as command,(data)=>{
    //   console.error(`cover data:${data}`)
    // });
  }


  build() {
    Stack(){
      //TODO 背景组件
      Image($r("app.media.test"))
        .size({width:"105%",height:"105%"})
        .focusable(true)
        .focusOnTouch(true)

      if(this.initDone){
        View()
      }

      DragLayer()

      TopBar()
        .visibility(true?Visibility.Visible:Visibility.Hidden)
    }
    .size({width:"100%",height:"100%"})
    .alignContent(Alignment.TopStart)
  }
}

// Live2D({
//   baseDir:"/storage/Users/currentUser/Download/ai.Lookless.Liquid/Resources/",
//   model:"Hiyori",
//   uiContext:this.getUIContext()
// })
