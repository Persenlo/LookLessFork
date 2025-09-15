import { SymbolGlyphModifier } from '@kit.ArkUI'
import { XBreakPoint } from '../base/XBreakPoint';
import { XContext } from '../base/XContext'
import { __ScoreData__ } from '../models/ScoreData';
import { ScoreHistory } from './ScoreHistory';
import { __Ability__ } from '../models/__Global__'
import { Scoreboards } from './Scoreboard';
import { Mine } from './Mine';
import { killAllProcesses } from '../base/CommonCentext';
import XPreferencesUtil, { deviceType } from '../base/XPreferencesUtil';
import { bundleManager, common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { WelcomeBuilder } from '../components/Welcome';
import { NewVersionBuilder } from '../components/NewVersion';
import { LPermissionManger } from '../base/LPermissionManger';
import { HandWritingComponent } from './HandWriting';
import { XLog } from '../base/XLog';
import { XCrash } from '../base/XCrash';

@Entry
@ComponentV2
export struct Home {
  @Provider('showFirstBindSheet') showFirstBindSheet: boolean = false
  @Local openNewVersionBindSheet: boolean = false

  entry() {
    XLog.launchedStartTime = Date.now();
    XPreferencesUtil.localPreferencesSync(this.getUIContext().getHostContext() as common.UIAbilityContext,
      'ScoreBoard');
    XCrash.addWatcher((this.getUIContext().getHostContext() as common.UIAbilityContext).filesDir + '/App');
  }

  aboutToAppear(): void {
    this.entry();
    XContext.init(this.getUIContext());
    // if (XContext.getAbilityContext().abilityInfo.bundleName !== 'com.soulharbor.scoreboard') {
    //   killAllProcesses(XContext.getAbilityContext());
    // }
    // let needShowFirstBindSheet =
    //   !XPreferencesUtil.getPreferencesValueSync('ScoreBoard', 'finishWelcome', false) as boolean;
    // if (needShowFirstBindSheet) {
    //   this.showFirstBindSheet = true
    // }
    // let versionCode: number;
    // bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION).then((bundleInfo) => {
    //   versionCode = bundleInfo.versionCode; //应用版本号
    // }).catch((error: BusinessError) => {
    //   // Log.add("Get bundleInfo failed,error is " + error);
    // })
    //   .finally(async () => {
    //     const lastVersionCode = XPreferencesUtil.getPreferencesValueSync('ScoreBoard', 'versionCode', 0) as number
    //     //Log.add('Last VersionCode: '+lastVersionCode)
    //     if (!needShowFirstBindSheet && (lastVersionCode < versionCode)) {
    //       this.openNewVersionBindSheet = true;
    //     }
    //     XPreferencesUtil.putPreferencesValue('ScoreBoard', 'versionCode', versionCode);
    //     //Log.add('VersionCode: '+versionCode);
    //   })
  }

  build() {
    Tabs({ index: __Ability__.currentHomeIndex }) {
      TabContent() {
        Scoreboards()
      }
      .tabBar(new BottomTabBarStyle({
        normal: new SymbolGlyphModifier($r('sys.symbol.square_grid_2x2_checkmark_topleft_filled')),
        selected: new SymbolGlyphModifier($r('sys.symbol.square_grid_2x2_checkmark_topleft_filled'))
          .fontColor([$r('app.color.light')])
      },
        $r('app.string.EntryAbility_label')).padding({
        bottom: XContext.px2vp(__Ability__.bottomRectHeight) + 5,
        top: 10
      }).labelStyle({ selectedColor: $r('app.color.light') }))
      .bindSheet($$this.openNewVersionBindSheet, NewVersionBuilder(), {
        height: SheetSize.LARGE,
        dragBar: true,
        blurStyle: BlurStyle.Thick,
        showClose: true,
        preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM,
        title: { title: $r('app.string.version_updated'), subtitle: $r('app.string.app_name') },
        enableOutsideInteractive: false
      })

      TabContent() {
        ScoreHistory()
      }
      .tabBar(new BottomTabBarStyle({
        normal: new SymbolGlyphModifier($r('sys.symbol.histogram')),
        selected: new SymbolGlyphModifier($r('sys.symbol.histogram')).fontColor([$r('app.color.light')])
      },
        $r("app.string.history")).padding({ bottom: XContext.px2vp(__Ability__.bottomRectHeight) + 5, top: 10 })
        .labelStyle({ selectedColor: $r('app.color.light') }))

      TabContent() {
        HandWritingComponent()
      }
      .tabBar(new BottomTabBarStyle({
        normal: new SymbolGlyphModifier($r('sys.symbol.doc')),
        selected: new SymbolGlyphModifier($r('sys.symbol.doc')).fontColor([$r('app.color.light')])
      },
        $r("app.string.draft")).padding({ bottom: XContext.px2vp(__Ability__.bottomRectHeight) + 5, top: 10 })
        .labelStyle({ selectedColor: $r('app.color.light') }))

      // TabContent() {
      //   Named()
      // }
      // .tabBar(new BottomTabBarStyle({
      //   normal: new SymbolGlyphModifier($r('sys.symbol.list_checkmask')),
      //   selected: new SymbolGlyphModifier($r('sys.symbol.list_checkmask')).fontColor([$r('app.color.light')])
      // },
      //   $r("app.string.named")).padding({ bottom: XContext.px2vp(__Ability__.bottomRectHeight) + 5, top: 10 })
      //   .labelStyle({ selectedColor: $r('app.color.light') }))

      TabContent() {
        Mine()
      }.tabBar(new BottomTabBarStyle({
        normal: new SymbolGlyphModifier($r('sys.symbol.person_fill')),
        selected: new SymbolGlyphModifier($r('sys.symbol.person_fill')).fontColor([$r('app.color.light')])
      },
        $r("app.string.mine")).padding({ bottom: XContext.px2vp(__Ability__.bottomRectHeight) + 5, top: 10 })
        .labelStyle({ selectedColor: $r('app.color.light') }))
    }
    .animationDuration(200)
    .scrollable(false)
    .barPosition(XBreakPoint.sm() ? BarPosition.End : BarPosition.Start)
    .height('100%')
    .vertical(!XBreakPoint.sm())
    .barMode(BarMode.Fixed)
    .barBackgroundColor(Color.Transparent)
    .barBackgroundBlurStyle(BlurStyle.Regular)
    .barHeight(XBreakPoint.sm() ?
      (__Ability__.showTabBarInSm ? (deviceType === 'phone' ? 53 : 60) + XContext.px2vp(__Ability__.bottomRectHeight) :
        0) :
      'auto')
    .barOverlap(XBreakPoint.sm())
    .onChange((event) => {
      __Ability__.currentHomeIndex = event.valueOf();
    })
    .scrollable(false)
    .bindSheet($$this.showFirstBindSheet, WelcomeBuilder(), {
      detents: [SheetSize.LARGE, SheetSize.MEDIUM],
      dragBar: false,
      showClose: false,
      scrollSizeMode: ScrollSizeMode.CONTINUOUS,
      preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM,
      shouldDismiss: () => {
        return;
      },
      enableOutsideInteractive: false
    })
  }
}