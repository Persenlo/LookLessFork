import { display, font, window } from '@kit.ArkUI'
import { common, ConfigurationConstant, Context } from '@kit.AbilityKit'
import { BusinessError, deviceInfo, settings } from '@kit.BasicServicesKit'
import Global from '../Data/Global'
import { pointer } from '@kit.InputKit'
import Show from '../Data/Show'
import { cLog } from './cLog'
import backgroundBlurModifier from '../UI/effects/backGroundEffect'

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
  @Trace public rotation:"horizon"|"vertical" = "vertical"

  @Trace public layoutMode:'Phone'|'PC' = 'Phone'
  @Trace public windowState:window.WindowStatusType = window.WindowStatusType.UNDEFINED
  @Trace public freeWindow:boolean = false
  @Trace public isDark:boolean = false

  public async init(context: common.UIAbilityContext) {
    this.mainW = await context.windowStage.getMainWindow()


    this.DisplayWidthPx = display.getDisplayByIdSync(this.mainW.getWindowProperties().displayId).width
    this.DisplayHeightPx = display.getDisplayByIdSync(this.mainW.getWindowProperties().displayId).height

    Global.UIcontext = this.mainW.getUIContext()
    Global.UIcontext.getCursorController().setCursor(pointer.PointerStyle.CURSOR_CIRCLE)

    this.windowState = this.mainW.getWindowStatus()
    this.mainW.getPreferredOrientation()
    this.set(this.mainW)

    if(deviceInfo.deviceType !== "phone"){
      this.pcMode(context)
    }
    this.updateScreenSize({
      width:this.mainW.getWindowProperties().windowRect.width,
      height:this.mainW.getWindowProperties().windowRect.height
    })
    font.registerFont({
      familyName: 'HarmonyOS_Sans_SC',  // 字体族名
      familySrc: '/system/fonts/HarmonyOS_Sans_SC.ttf'  // 字体文件路径
    });
    this.BottomAvoidHeight = Global.UIcontext.px2vp(this.mainW.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR).bottomRect.height)

    this.mainW.on('windowSizeChange', (size) => {
      //WindowUtil.maximize()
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
        WindowUtil.maximize()
    }

    if (deviceInfo.deviceType == 'PC' || deviceInfo.deviceType == '2IN1') {
      this.layoutMode = "PC"
      this.freeWindow = true
      update()
    } else {
      this.freeWindow = wetherPCmode()
      update()
      settings.registerKeyObserver(context, 'window_pcmode_switch_status', settings.domainName.USER_PROPERTY, () => {
        this.freeWindow = wetherPCmode()
        update()
      });
    }
  }


  private set(main:window.Window){
    main.setTitleAndDockHoverShown(true,true)
    let Limits = main.getWindowLimits()
    main.setWindowLimits(Limits)

    main.setWindowBackgroundColor("#ff000000")
    main.setWindowLayoutFullScreen(true)
    main.setImmersiveModeEnabledState(false)

    main.setWindowSystemBarEnable([])

    try{
      main.setWindowDecorVisible(false)
      main.setWindowTitleButtonVisible(false, false, false)
    }catch {}
  }

  private updateAvoidArea(data:window.AvoidAreaOptions) {
    if (data.type == window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
      WindowUtil.BottomAvoidHeight = Global.UIcontext!.px2vp(data.area.bottomRect.height)
    }
  }

  private updateScreenSize(Size:window.Size) {
    cLog.detail(TAG,`updateWindowSize: ${JSON.stringify(Size)}`)
    WindowUtil.Width = (Global.UIcontext as UIContext).px2vp(Size.width)
    WindowUtil.Height = (Global.UIcontext as UIContext).px2vp(Size.height)
    this.DisplayWidthPx = display.getDisplayByIdSync(this.mainW?.getWindowProperties().displayId).width
    this.DisplayHeightPx = display.getDisplayByIdSync(this.mainW?.getWindowProperties().displayId).height
    if (this.Width > this.Height) {
      this.rotation = "horizon"
    }else {
      this.rotation = "vertical"
    }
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
      WindowUtil.mainW?.maximize()
      Show.isWindowMaximize = true
  }

  public minimize(){
    WindowUtil.mainW?.minimize()
  }


  @Monitor("isDark")
  onColorModeChange(){
    if (this.isDark == false) {
      backgroundBlurModifier.isDark = false
    }else {
      backgroundBlurModifier.isDark = true
    }
  }

}

const WindowUtil = new _WindowUtil()

export default WindowUtil