import { Live2D } from 'live2d'
import { LengthMetrics, LengthMetricsUnit, LengthUnit, PathShape, window } from '@kit.ArkUI'
import Show from '../../Data/Show'
import { Desk } from './Desk'
import { TopBar } from '../components/TopBar'
import { Personal } from '../../Data/Personal'
import { resourceManager } from '@kit.LocalizationKit'
import { Blurs, BlurText } from 'blurs'
import { command, get, SweetMusicClint, SweetMusicSever } from '../../Util/SweetMusicController'
import { cLog } from '../../Util/cLog'
import { drawing } from '@kit.ArkGraphics2D'
import { fileIo as fs, fileUri } from "@kit.CoreFileKit"
import { DragCtrl, DragLayer } from './DragLayer'
import { Dot } from '../../Definition/base/Point'
import { View } from './View'
import { Preview } from './preview'
import { ParamInstance } from '../../Class/NodeParam'
import { AppInit } from '../../entryability/AppInit'
import Global from '../../Data/Global'
import { DeskCtrl } from '../../Class/DeskCtrl'
import { ImageUtil } from '../../Util/imageUtil'
import { Desktop } from '../../Class/Desktop'
import { Mutiple } from './mutiple'
import { LiquidLogo } from 'blurs/src/main/ets/Component/LiquidLogo'
import { NodeCtrl } from '../../Class/NodeCtrl'
import { HalfSheet, HalfSheetCtrl } from './sheet'
import { deviceInfo } from '@kit.BasicServicesKit'
import { XContext } from '../../Util/XContext'
import WindowUtil from '../../Util/WindowUtil'
import image from '@ohos.multimedia.image'
import { toVibration } from '../../Util/Vibration'
import { common } from '@kit.AbilityKit'
import neoPreferencesUtil from '../../Util/PreferanceUtil'

const TAG = "entry"

@Entry
@ComponentV2
struct entry {
  isHover: boolean = false
  isTouch: boolean = false
  pinch: number = 0
  times: number = 0
  @Local borderCo: boolean = true
  @Local Mutiple: boolean = false
  @Local View: boolean = true
  @Local AppInitDone: boolean = false
  @Local BlurInitDone: boolean = false
  @Local fontSize: number = 25
  //@Local backUpdate:number = 0

  clint: SweetMusicClint | undefined

  aboutToAppear() {
    cLog.info(TAG, `file path: ${Global.FilesURI}`)
    resourceManager.getSystemResourceManager().getSymbol($r("sys.symbol.plus"))
    XContext.init(this.getUIContext());
    Blurs.init(this.getUIContext()).then(() => {
      this.BlurInitDone = true
      cLog.info(TAG, "blurs init done")
    });
    AppInit(this.getUIContext())
      .then(async () => {
        animateToImmediately({ duration: 200 }, () => {
          this.AppInitDone = true
        })

        if (await neoPreferencesUtil.getPreferencesValue("LookLess","Version",false) as string != this.getUIContext().getHostContext()!.resourceManager.getStringSync($r('app.string.app_version')) ) {
          setTimeout(()=>{
            HalfSheetCtrl.title = "Version"
            Show.Sheet = true
          },50)
          neoPreferencesUtil.putPreferencesValue('LookLess','Version',this.getUIContext().getHostContext()!.resourceManager.getStringSync($r('app.string.app_version')) )
        }

        if (!Global.isOOBE) {
          setTimeout(()=>{
            HalfSheetCtrl.title = "OOBE"
            Show.Sheet = true
          },50)
        }
      })
      .catch((err:Error)=>{

      })
  }

  build() {
    if (this.AppInitDone) {
      this.main()
    } else {
      this.await()
    }
  }

  @Builder
  main() {
    Stack() {

      Back({ desk: DeskCtrl.deskCurrant })

      RelativeContainer() {
        if (this.BlurInitDone && Global.deskTops.length > 0) {
          if (Show.mutiple) {
            Mutiple({
              onEnter: (desk: Desktop) => {
                DeskCtrl.deskCurrant = desk
                this.showMutiple()
              }
            })
          }

          Text()

          View()
            .clip(true)
            .opacity(this.View ? 1 : 0)
            .offset({ bottom: Show.preview ? 25 : 0 })
            .hitTestBehavior(HitTestMode.Transparent)
            .scale({
              x: Show.preview ? (Show.mutiple ? 0.6 : 0.75) : 1,
              y: Show.preview ? (Show.mutiple ? 0.6 : 0.75) : 1
            })
            .borderRadius(Show.preview ? 25 : 15)
            .borderWidth(Show.preview ? 3 : 0)
            .borderColor("#32ffffff")

        }
      }
      .size({ width: "100%", height: "100%" })
      .hitTestBehavior(HitTestMode.Transparent)
      .onClick(() => {
        if (Show.mutiple) {
          return
        }
        this.showMutiple()
        if (Show.preview) {
          DeskCtrl.updatePreview(this.getUIContext())
          animateToImmediately({ duration: 200, curve: Personal.springCurve }, () => {
            Show.preview = false
          })
        }
      })

      if (Show.preview) {
        Preview()
      }

      DragLayer()

      TopBar()
        .hitTestBehavior(HitTestMode.Transparent)
        .visibility(true ? Visibility.Visible : Visibility.Hidden)
    }
    .size({ width: "100%", height: "100%" })
    .alignContent(Alignment.TopStart)
    .gesture(
     GestureGroup(GestureMode.Parallel,
       PinchGesture({ fingers: 2 })
         .onActionUpdate((event) => {
           this.pinch = event.scale
         })
         .onActionEnd((event: GestureEvent) => {
           if (this.pinch < 1) {
             toVibration()
             if (!Show.preview) {
               DeskCtrl.updatePreview(this.getUIContext())
               animateToImmediately({ duration: 400, curve: Personal.springCurve }, () => {
                 Show.preview = true
               })
               return
             }
             if (!Show.mutiple) {
               this.Mutiple = true
               this.getUIContext().animateTo({
                 duration: 400,
                 onFinish: () => {
                   this.Mutiple = true
                   this.View = false
                 },
               }, () => {
                 DeskCtrl.updatePreview(this.getUIContext())
                 Show.mutiple = true
               })
             }
           }
           console.info('Pinch end')
         }),
       LongPressGesture({ repeat: false })
         .onAction((event: GestureEvent) => {
           cLog.detail(TAG,'press')
           if (DragCtrl.currantNode?.param.isDrag == true){
             return
           }
           if (event) {
             toVibration()
             if (!Show.preview) {
               DeskCtrl.updatePreview(this.getUIContext())
               animateToImmediately({ duration: 400, curve: Personal.springCurve }, () => {
                 Show.preview = true
               })
               return
             }
             if (!Show.mutiple) {
               this.Mutiple = true
               this.getUIContext().animateTo({
                 duration: 400,
                 onFinish: () => {
                   this.Mutiple = true
                   this.View = false
                 },
               }, () => {
                 DeskCtrl.updatePreview(this.getUIContext())
                 Show.mutiple = true
               })
             }
           }
         }))
    )
    .bindSheet(!!Show.Sheet, this.sheet(), {
      height: ( WindowUtil.rotation == "horizon" && deviceInfo.deviceType == "phone"  )? "100%" : "93%",//SheetSize.LARGE, 200,SheetSize.MEDIUM
      width:( WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone"  )? "100%" : "76%",
      backgroundColor: Color.Transparent,
      maskColor: Color.Transparent,
      blurStyle: BlurStyle.NONE,
      uiContext: this.getUIContext(),
      mode: SheetMode.EMBEDDED,
      preferType: SheetType.CENTER,
      shadow: ShadowStyle.OUTER_DEFAULT_LG,
      showClose: false,
      shouldDismiss: () => {
      }, //此处置空为防止关闭后模态页面反弹抽搐
      scrollSizeMode: ScrollSizeMode.CONTINUOUS,
      onWillDismiss: ((DismissSheetAction) => {
        if(!Global.isOOBE){ return }
        DismissSheetAction.dismiss()
        this.getUIContext().animateTo({ curve: Personal.springCurve }, () => {
          Show.closeAll()
        })
      }),
      onDisappear: (() => {
      }), //此处为防止关闭后模态页面反弹抽搐
      onWillSpringBackWhenDismiss: () => {
      }  //此处置空为防止关闭后模态页面反弹抽搐
    })
    .bindContentCover(!!Show.AniOverlay, this.overlayNode, {
      // 模态页面设置为无转场
      transition: TransitionEffect.IDENTITY,
      backgroundColor: Color.Transparent,
      onDisappear: () => {
        Show.AniOverlay = false
      }
    })
  }

  @Builder
  await() {
    Column({ space: 15 }) {
      Image($r("app.media.startIcon"))
        .size({ width: 100, height: 100 })
      Text("Lookless正在加载中，请稍后...")
        .fontSize(25)
        .fontColor(Color.White)
    }
    .justifyContent(FlexAlign.Center)
    .size({ width: "100%", height: "100%" })
  }

  showMutiple() {
    if (Show.mutiple) {
      this.getUIContext().animateTo({
        duration: 5,
        onFinish: () => {
          animateToImmediately({
            duration: 300,
            onFinish: () => {
              this.View = true
              animateToImmediately({ duration: 200 }, () => {
                this.Mutiple = false
              })
            }
          }, () => {
            Show.mutiple = false
          })
        }
      }, () => {
        this.View = true
      })
      return
    }
  }

  @Builder
  sheet() {
    HalfSheet()
  }

  @Builder
  overlayNode() {
    Column() {
      AniOverlay()
    }
  }
}

@ComponentV2
struct Back {
  @Require @Param desk: Desktop
  @Local update: number = 0

  @Monitor("desk")
  oncahnge() {
    this.getUIContext().animateTo({ duration: 500 }, () => {
      this.update++
    })
  }

  build() {
    if (this.update % 2 == 0){
      Image(this.desk.Preview)
        .draggable(false)
        .size({ width: "105%", height: "105%" })
        .foregroundBlurStyle(BlurStyle.Regular, { colorMode: ThemeColorMode.DARK })
    }else {
      Image(this.desk.Preview)
        .draggable(false)
        .size({ width: "105%", height: "105%" })
        .foregroundBlurStyle(BlurStyle.Regular, { colorMode: ThemeColorMode.DARK })
    }
  }
}

@ObservedV2
export class AniOverlayCtrl {
  @Trace static currantNode: NodeCtrl | undefined = undefined
  @Trace static x: number = 0
  @Trace static y: number = 0
}

@ComponentV2
export struct AniOverlay {
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      NodeContainer(AniOverlayCtrl.currantNode)
        .offset({
          x: `${AniOverlayCtrl.x}px`,
          y: `${AniOverlayCtrl.y}px`
        })
    }
    .hitTestBehavior(HitTestMode.Block)
    //.backgroundColor(Color.Blue)
    .size({ width: "100%", height: "100%" })
  }
}

// Live2D({
//   baseDir:"/storage/Users/currentUser/Download/ai.Lookless.Liquid/Resources/",
//   model:"Hiyori",
//   uiContext:this.getUIContext()
// })
