import { display, promptAction, window } from '@kit.ArkUI';
import { hiAppEvent, hilog } from '@kit.PerformanceAnalysisKit';
import {
  AbilityConstant,
  common,
  Configuration,
  ConfigurationConstant,
  UIAbility,
  Want,
  wantConstant
} from '@kit.AbilityKit'
import { BusinessError } from '@kit.BasicServicesKit';
import { __Ability__ } from '../models/__Global__';
import { deviceInfo } from '@kit.BasicServicesKit';
import { fileIo, fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { commonType, distributedDataObject } from '@kit.ArkData';
import XPreferencesUtil, { deviceType } from '../base/XPreferencesUtil';
import { XAnimation } from '../base/XAnimation';
import { XBreakPoint } from '../base/XBreakPoint';
import { XLog } from '../base/XLog';
import { XCrash } from '../base/XCrash';
import { changeLanguage } from '../base/XLanguage';
import { DistributedScoreData, ScoreData, __ScoreData__ } from '../models/ScoreData';
import { LPermissionManger } from '../base/LPermissionManger';
import { XContext } from '../base/XContext';
import GlobalContext from '../models/ContextConfig';

export default class EntryAbility extends UIAbility {
  d_object?: distributedDataObject.DataObject;
  private windowObj?: window.Window
  private curBp: string = ''

  private isInPCMode(windowsClass: window.Window) {
    if (canIUse('SystemCapability.Window.SessionManager')) {
      const stat = windowsClass.getWindowStatus()
      if (stat == window.WindowStatusType.FLOATING || stat == window.WindowStatusType.MAXIMIZE ||
        deviceType == '2in1') {
        __Ability__.inFreeWindow = true
      } else {
        __Ability__.inFreeWindow = false
      }
    }
  }

  // 根据当前窗口尺寸更新断点
  private updateBreakpoint(windowWidth: number, windowHeight: number): void {
    // 拿到当前窗口对象获取当前所在displayId
    let displayId = this.windowObj?.getWindowProperties().displayId;
    try {
      // 将长度的单位由px换算为vp
      let windowWidthVp = windowWidth / display.getDisplayByIdSync(displayId).densityPixels;
      let windowHeightVp = windowHeight / display.getDisplayByIdSync(displayId).densityPixels;
      let newBp: string = '';

      if (windowWidthVp <= 600) {
        newBp = 'sm';
      } else if (windowWidthVp <= 840) {
        newBp = 'md';
      } else {
        newBp = 'lg';
      }
      XAnimation.run(() => {
        XBreakPoint.isXL = windowWidthVp >= 1440;
        XBreakPoint.isXM = windowWidthVp <= 600 && windowHeightVp <= 400;
      });
      if (this.curBp !== newBp) {
        this.curBp = newBp;
        XBreakPoint.currentBreakPoint = this.curBp;
      }
    } catch (err) {
      console.log("getDisplayByIdSync failed err" + err.code);
    }
  }

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
    XLog.launchedStartTime = Date.now();
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
    XPreferencesUtil.localPreferencesSync(this.context, 'ScoreBoard');
    XCrash.addWatcher(this.context.filesDir);
    if (launchParam.launchReason === AbilityConstant.LaunchReason.CONTINUATION) {
      this.handleDistributedData(want);
    }
    // this.context.setMissionContinueState(AbilityConstant.ContinueState.INACTIVE, (result) => {
    //   console.info(`setMissionContinueState: ${JSON.stringify(result)}`);
    // });
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    if (launchParam.launchReason === AbilityConstant.LaunchReason.CONTINUATION) {
      this.handleDistributedData(want);
      // this.context.setMissionContinueState(AbilityConstant.ContinueState.INACTIVE, (result) => {
      //   console.info(`setMissionContinueState: ${JSON.stringify(result)}`);
      // });
    }
  }

  onWindowStageRestore(windowStage: window.WindowStage) {
    this.onWindowStageCreate(windowStage);
    // 若不需要自动迁移页面栈信息，则需要在此处设置应用迁移后进入的页面
    windowStage.loadContent('pages/Home', (err, data) => {
      if (err.code) {
        console.info('Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      console.info('Succeeded in loading the content. Data: %{public}s', JSON.stringify(data) ?? '');
    });
  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  async onWindowStageCreate(windowStage: window.WindowStage) {
    //以下为沉浸式
    let windowClass: window.Window = windowStage.getMainWindowSync(); // 获取应用主窗口
    //XContext.init(windowClass.getUIContext());
    windowClass.setWindowLayoutFullScreen(true).then(() => {
      console.info('Succeeded in setting the window layout to full-screen mode.');
    }).catch((err: BusinessError) => {
      console.error('Failed to set the window layout to full-screen mode. Cause:' + JSON.stringify(err));
    });

    this.isInPCMode(windowClass)

    let type = window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR; // 导航条避让
    let avoidArea = windowClass.getWindowAvoidArea(type);
    let bottomRectHeight = avoidArea.bottomRect.height; // 获取到导航条区域的高度
    __Ability__.bottomRectHeight = bottomRectHeight;

    type = window.AvoidAreaType.TYPE_SYSTEM; // 状态栏避
    avoidArea = windowClass.getWindowAvoidArea(type);
    let topRectHeight = avoidArea.topRect.height; // 获取状态栏区域高度
    __Ability__.topRectHeight = __Ability__.inFreeWindow ? 80 : topRectHeight;

    windowClass.on('avoidAreaChange', (data) => {
      this.isInPCMode(windowClass)
      if (data.type === window.AvoidAreaType.TYPE_SYSTEM) {
        let topRectHeight = data.area.topRect.height;

        __Ability__.topRectHeight = __Ability__.inFreeWindow ? 80 : topRectHeight;
      } else if (data.type == window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
        let bottomRectHeight = data.area.bottomRect.height;
        __Ability__.bottomRectHeight = bottomRectHeight;
      }
    });
    if (canIUse('SystemCapability.Window.SessionManager')) {
      windowClass.on('windowStatusChange', (WindowStatusType) => {
        this.isInPCMode(windowClass)
        __Ability__.topRectHeight = __Ability__.inFreeWindow ? 80 : topRectHeight;
      });
    }
    //以上为沉浸式
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    //记得修改onWindowStageRestore()的 windowStage.loadContent()和这边一直喵(^~^)
    windowStage.loadContent('pages/Home', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
      this.setColorMode();
      if (XPreferencesUtil.getPreferencesValueSync('ScoreBoard', 'lang', 0) === 0) {
        changeLanguage(0);
      }
    });
    GlobalContext.setContext(this.context);
    let context = this.context;
    let pathDir = context.filesDir;
    //let windowClass: window.Window | undefined = undefined;
    windowStage.getMainWindow().then(async (data) => {
      windowClass = data;
      // if (canIUse('SystemCapability.Window.SessionManager')) {
      //   // windowClass.setWindowSystemBarEnable([]);
      //   windowClass.setSpecificSystemBarEnabled('status',false);
      //   windowClass.setSpecificSystemBarEnabled('navigation',false);
      //   // 隐藏全屏三键导航栏
      // }
      windowClass.setPreferredOrientation(await XPreferencesUtil.getPreferencesValue('ScoreBoard', 'rotateLock',
        true) as boolean && canIUse('SystemCapability.Window.SessionManager') ?
      window.Orientation.AUTO_ROTATION_RESTRICTED : window.Orientation.AUTO_ROTATION);
      console.info('Succeeded in set Preferred Orientation');
    }).catch((err: BusinessError) => {
      console.error(`Failed to obtain the main window. Cause code: ${err.code}, message: ${err.message}`);
    })
    if (canIUse('SystemCapability.Window.SessionManager')) {
      let widow0 = await windowStage.getMainWindow()
      // 指定初始窗口大小
      //await widow.resize(1000, 1000)
      // 限制窗口大小上下限
      widow0.setWindowLimits({
        maxWidth: 2000,
        minWidth: 320,
        maxHeight: 2000,
        minHeight: 600
      });
      widow0.resizeAsync(1800, 1200);
    }
    //以下为一多开发检测设备
    windowStage.getMainWindow().then((windowObj) => {
      this.windowObj = windowObj
      // 获取应用启动时的窗口尺寸
      this.updateBreakpoint(windowObj.getWindowProperties().windowRect.width,
        windowObj.getWindowProperties().windowRect.height)
      // 注册回调函数，监听窗口尺寸变化
      windowObj.on('windowSizeChange', (windowSize) => {
        this.updateBreakpoint(windowSize.width, windowSize.height);
      })
    });
    //上为一多开发检测设备
    if (canIUse('SystemCapability.Window.SessionManager')) {
      windowStage.getMainWindow().then((data: window.Window) => {
        let deviceTypeInfo: string = deviceInfo.deviceType;
        // Set the title bar of the 2in1 device to be invisible after the loadContent() call takes effect.
        data.setWindowDecorVisible(false);
        // When the title bar is invisible, set the height of the title bar and control the height of the three buttons (full screen/restore, maximize, and close) in the upper right corner.
        data.setWindowDecorHeight(64);
      })
    }
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
  }

  async setColorMode() {
    const colorMode = await XPreferencesUtil.getPreferencesValue('ScoreBoard', 'darkMode', 0);
    if (colorMode == 1) {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
    } else if (colorMode == 2) {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
    }
  }

  async onContinue(wantParam: Record<string, Object>) {
    let source: DistributedScoreData = new DistributedScoreData(JSON.stringify(__ScoreData__.data.getInitData()));
    // 创建分布式数据对象
    this.d_object = distributedDataObject.create(this.context, source);
    // 生成数据对象组网id，激活分布式数据对象
    let dataSessionId: string = distributedDataObject.genSessionId();
    this.d_object.setSessionId(dataSessionId);
    // 将组网id存在want中传递到对端
    wantParam['dataSessionId'] = dataSessionId;
    // 数据对象持久化，确保迁移后即使应用退出，对端依然能够恢复数据对象
    // 从wantParam.targetDevice中获取到对端设备的networkId作为入参
    await this.d_object.save(wantParam.targetDevice as string).then((result:
      distributedDataObject.SaveSuccessResponse) => {
    }).catch((err: BusinessError) => {
    });
    return AbilityConstant.OnContinueResult.AGREE;
  }

  handleDistributedData(want: Want) {
    // 创建空的分布式数据对象
    let remoteSource: DistributedScoreData = new DistributedScoreData(undefined);
    this.d_object = distributedDataObject.create(this.context, remoteSource);
    // 读取分布式数据对象组网id
    let dataSessionId = '';
    if (want.parameters !== undefined) {
      dataSessionId = want.parameters.dataSessionId as string;
    }
    // 添加数据变更监听
    this.d_object.on("status", (sessionId: string, networkId: string, status: 'online' | 'offline' | 'restored') => {
      if (status === 'restored') {
        if (this.d_object) {
          // 收到迁移恢复的状态时，可以从分布式数据对象中读取数据
          const source: string = this.d_object['json'];
          __Ability__.continueScoreData = source;
          // hilog.info(DOMAIN_NUMBER, TAG, "restored name:" + this.d_object['name']);
          // hilog.info(DOMAIN_NUMBER, TAG, "restored parents:" + JSON.stringify(this.d_object['parent']));
        }
      }
    });
    // 激活分布式数据对象
    this.d_object.setSessionId(dataSessionId);
  }
}
