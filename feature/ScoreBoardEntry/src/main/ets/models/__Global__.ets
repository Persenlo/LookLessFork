import { SLazyForEachList } from "../base/SLazyForEachUtil"
import { XContext } from "../base/XContext"
import { ScoreData, ScoreGroupData, ScoreInitData } from "./ScoreData"
import { ScoreSandbox } from "./ScoreSandbox"
import { AbilityConstant } from "@kit.AbilityKit"

@ObservedV2
class AbilityModel {
  @Trace inFreeWindow: boolean = false
  @Trace topRectHeight: number = 0
  @Trace bottomRectHeight: number = 0
  @Trace lazyForEachScoreData: SLazyForEachList<ScoreData> = new SLazyForEachList([])
  @Trace lazyGroupData: SLazyForEachList<ScoreGroupData> = new SLazyForEachList([])
  //@Trace lazyForEachNamedData: SLazyForEachList<NamedPerson> = new SLazyForEachList([])
  @Trace currentHomeIndex: number = 0
  @Trace needUpdateHistory: boolean = true
  @Trace showTabBarInSm: boolean = true
  continueScoreData: string = ''
  @Trace isResetting: boolean = false

  @Monitor('currentHomeIndex')
  onCurrentHomeIndexUpdate() {
    try {
      if (this.currentHomeIndex === 1 && this.needUpdateHistory) {
        ScoreSandbox.saveToSandbox();
        const initHistory = ScoreSandbox.readSandbox();
        let history: ScoreData[] = [];
        initHistory.forEach((item: ScoreInitData) => {
          history.push(new ScoreData(item));
        });
        __Ability__.lazyForEachScoreData.setData(history);
        this.needUpdateHistory = false;
      }
    } catch (e) {
    }
    XContext.getAbilityContext()
      .setMissionContinueState(this.currentHomeIndex === 0 ? AbilityConstant.ContinueState.ACTIVE :
      AbilityConstant.ContinueState.INACTIVE, (result) => {
        console.info(`setMissionContinueState: ${JSON.stringify(result)}`);
      });
  }
}

export let __Ability__ = new AbilityModel()

@ObservedV2
class SettingModel {
  @Trace developerOptions: boolean = false
  @Trace darkModeForCanvas: boolean = true
  // screenLight: boolean = false
  // screenLightMonitorFunc: (on: boolean) => void = (on: boolean) => {
  // }

  // @Monitor('screenLight')
  // screenLightMonitor() {
  //   if (__Canvas__.inPixelCanvas) {
  //     this.screenLightMonitorFunc(this.screenLight);
  //   }
  // }
}

export let __Setting__ = new SettingModel()