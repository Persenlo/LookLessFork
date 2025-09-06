import { display, window } from '@kit.ArkUI'
import { common, ConfigurationConstant, Context } from '@kit.AbilityKit'
import { BusinessError, deviceInfo, settings } from '@kit.BasicServicesKit'
import Global from '../Data/Global'
import { pointer } from '@kit.InputKit'
import Show from '../Data/Show'
import { cLog } from './cLog'

const TAG = "WindowUtil"

@ObservedV2
class _WindowUtil {
  public mainW?:window.Window
  public Stage?:window.WindowStage
  @Trace public Width:number = 0
  @Trace public Height:number = 0
  @Trace public DisplayWidthPx:number = 0
  @Trace public DisplayHeightPx:number = 0
  @Trace public ChatPageWidth:number = 0
  @Trace public BottomAvoidHeight:number = 0

  @Trace public layoutMode:'Phone'|'PC' = 'Phone'
  @Trace public windowState:window.WindowStatusType = window.WindowStatusType.UNDEFINED
  @Trace public freeWindow:boolean = false
  @Trace public currantColorMode:ConfigurationConstant.ColorMode = 0

  public async init(context: common.UIAbilityContext) {
    this.mainW = await context.windowStage.getMainWindow()


    this.DisplayWidthPx = display.getDisplayByIdSync(this.mainW.getWindowProperties().displayId).width
    this.DisplayHeightPx = display.getDisplayByIdSync(this.mainW.getWindowProperties().displayId).height

    Global.UIcontext = this.mainW.getUIContext()
    Global.UIcontext.getCursorController().setCursor(pointer.PointerStyle.CURSOR_CIRCLE)

    this.windowState = this.mainW.getWindowStatus()
    this.set(this.mainW)
    if(deviceInfo.deviceType !== "phone"){
      this.pcMode(context)
    }
    this.updateScreenSize({
      width:Global.UIcontext.px2vp(this.mainW.getWindowProperties().windowRect.width),
      height:Global.UIcontext.px2vp(this.mainW.getWindowProperties().windowRect.height)
    })

    this.BottomAvoidHeight = Global.UIcontext.px2vp(this.mainW.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR).bottomRect.height)

    this.mainW.on('windowSizeChange', (size) => {
      this.updateScreenSize(size)
    })
    this.mainW.on('windowStatusChange', (state) => {
      this.windowState = state
    })
    this.mainW.on('avoidAreaChange', (data) => {
      this.updateAvoidArea(data)
    })
    this.mainW.on('displayIdChange',(id)=>{
      if (this.mainW == undefined) { return }
      this.DisplayWidthPx = display.getDisplayByIdSync(id).width
      this.DisplayHeightPx = display.getDisplayByIdSync(id).height
    })

    cLog.info(TAG,`设备类型：${deviceInfo.deviceType}`)
  }

  private pcMode(context: Context) {
    const wetherPCmode = ()=>{return settings.getValueSync(context, 'window_pcmode_switch_status', 'false', settings.domainName.USER_PROPERTY) === 'true'}
    const update = ()=>{
      if(this.freeWindow){
        this.set(this.mainW!)
      }else {
        this.mainW?.setImmersiveModeEnabledState(true)
        this.mainW?.setWindowLayoutFullScreen(true)
        this.mainW?.setWindowSystemBarEnable([])
      }
    }

    if (deviceInfo.deviceType == 'PC' || deviceInfo.deviceType == '2IN1') {
      this.layoutMode = "PC"
      this.freeWindow = true
    } else {
      this.freeWindow = wetherPCmode()
      update()
      settings.registerKeyObserver(context, 'window_pcmode_switch_status', settings.domainName.USER_PROPERTY, () => {
        this.freeWindow = wetherPCmode()
        update()
      });
    }
  }

  private layout(){
    if(deviceInfo.deviceType == "2in1" || deviceInfo.deviceType == "PC"){
      WindowUtil.layoutMode = 'PC'
    }else {
      WindowUtil.layoutMode = (WindowUtil.Width/WindowUtil.Height > 1.15 && (WindowUtil.Width > 600) )? 'PC' : 'Phone'
    }
  }

  private set(main:window.Window){
    main.setTitleAndDockHoverShown(true,true)
    let Limits = main.getWindowLimits()
    if(deviceInfo.deviceType == "2in1" || deviceInfo.deviceType == "PC"){
      Limits.minWidth = 900
      Limits.minHeight = 600
    }else {
      Limits.minWidth = 600
      Limits.minHeight = 900
    }
    main.setWindowLimits(Limits)

    main.setWindowBackgroundColor("#ff000000")
    if(deviceInfo.deviceType !== "phone"){
      main.setWindowLayoutFullScreen(true)
      this.mainW?.setWindowSystemBarEnable(['status', 'navigation'])
    }

    try{
      main.setWindowDecorVisible(false)
      main.setWindowTitleButtonVisible(false, false, false)
     // main.setWindowDecorHeight(68)
    }catch {}
    //main.setWindowCornerRadius(0)
  }

  private updateAvoidArea(data:window.AvoidAreaOptions) {
    if (data.type == window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
      WindowUtil.BottomAvoidHeight = Global.UIcontext!.px2vp(data.area.bottomRect.height)
    }
  }

  private updateScreenSize(Size:window.Size) {
    WindowUtil.Width = (Global.UIcontext as UIContext).px2vp(Size.width)
    WindowUtil.Height = (Global.UIcontext as UIContext).px2vp(Size.height)
    this.layout()
  }


  public setBarState(status: boolean, navigationIndicator: boolean) {
    this.mainW?.setSpecificSystemBarEnabled('status', status)
    this.mainW?.setSpecificSystemBarEnabled('navigationIndicator', navigationIndicator)
  }

  public setKeepScreenOn(isOn: boolean) {
    this.mainW?.setWindowKeepScreenOn(isOn)
  }

  public setWindowTitleButtonVisible(isVisible: boolean) {
    if (!this.mainW) {
      return
    }
    try {
      this.mainW.setWindowTitleButtonVisible(isVisible, isVisible, isVisible)
    } catch {
    }
  }


  public topmost(){
    Show.isWindowTopmost = ! Show.isWindowTopmost
    WindowUtil.mainW?.setWindowTopmost(Show.isWindowTopmost)
  }

  public maximize(){
    if (this.windowState == window.WindowStatusType.MAXIMIZE ||
      this.windowState == window.WindowStatusType.FULL_SCREEN) {
      WindowUtil.mainW?.recover()
      Show.isWindowMaximize = false
    }else {
      WindowUtil.mainW?.maximize()
      Show.isWindowMaximize = true
    }
  }

  public minimize(){
    WindowUtil.mainW?.minimize()
  }


  @Monitor("layoutMode")
  private onLayoutModeChange():void {
    try {
      // if (this.layoutMode == 'PC') {
      //   this.mainW?.setWindowDecorVisible(false)
      //   this.mainW?.setWindowTitleButtonVisible(false,false,false)
      // } else {
      //   this.mainW?.setWindowDecorVisible(true)
      //   this.mainW?.setWindowTitleButtonVisible(true,true,true)
      // }
    } catch (error) {
      console.error(`CloudUI 设备不支持#setWindowDecorVisible 与 #setWindowTitleButtonVisible ${error}`)
    }
  }
}

const WindowUtil = new _WindowUtil()

export default WindowUtil