import { AbilityConstant, Configuration,  ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hiAppEvent, hilog } from '@kit.PerformanceAnalysisKit';
import { window,KeyboardAvoidMode } from '@kit.ArkUI';
import WindowUtil from '../Util/WindowUtil';
import { cLog } from '../Util/cLog';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    hiAppEvent.addWatcher({
      name: 'CloudCrash',
      appEventFilters: [{
        domain: hiAppEvent.domain.OS,
        names: [hiAppEvent.event.APP_CRASH]
      }],
      onReceive: (domain: string, appEventGroups: Array<hiAppEvent.AppEventGroup>) => {
        if (appEventGroups.length < 1) { return };
        cLog.fatal("CRASH",JSON.stringify(appEventGroups))
      },
    })

    this.onConfigurationUpdate(this.context.config)
    WindowUtil.Stage = windowStage
    windowStage.loadContent('UI/pages/entry', (err) => {
      WindowUtil.init(this.context)
      windowStage.getMainWindowSync().getUIContext().setKeyboardAvoidMode(KeyboardAvoidMode.RESIZE_WITH_CARET);
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }

  onConfigurationUpdate(newConfig: Configuration): void {
    if (newConfig.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT) {
      WindowUtil.isDark = false
      //backgroundBlurModifier.isDark = false
    }else  if (newConfig.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK) {
      WindowUtil.isDark = true
      //backgroundBlurModifier.isDark = true
    }
  }

}