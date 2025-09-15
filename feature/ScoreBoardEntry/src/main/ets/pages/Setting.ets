import {
  ComposeListItem,
  IconType,
  ItemRestriction,
  SegmentButton,
  SegmentButtonItemTuple,
  SegmentButtonOptions,
  SegmentButtonTextItem,
  window
} from '@kit.ArkUI'
import {
  settingOptionModel,
  settOptionModelGroup,
  ruleSettingOption,
  generalSettingOption,
  onlyInMiscDeviceOptions
} from '../models/SettingOption'
import { common } from '@kit.AbilityKit'
import { setDarkColorMode, setLightColorMode, setAutoColorMode } from '../base/CommonCentext'
import { changeLanguage } from '../base/XLanguage'
import { BusinessError } from '@kit.BasicServicesKit'
import { __Ability__, __Setting__ } from '../models/__Global__'
import XPreferencesUtil, { deviceType } from '../base/XPreferencesUtil'
import { XContext } from '../base/XContext'
import { DividerTmp } from '../components/base/DividerTmp'
import { XAnimation } from '../base/XAnimation'
import { indexData, mineSubPage } from '../models/MineSubPage'
import { XCompose, XComposeType } from '../components/base/XCompose'
import { __ScoreData__ } from '../models/ScoreData'

@Builder
export function SettingBuilder(name: string, param: Object) {
  Setting()
}

@Builder
export function SettingSheet() {
  Setting({ nav: false })
}

@Component
struct Setting {
  @State name: ResourceStr = 'unknown'
  @State options: settOptionModelGroup[] = []
  @State egDivider: DividerTmp = new DividerTmp(0.5, 50, 10, '#ffd6d4d4')
  @StorageProp('enableDarkMode') enableDarkMode: boolean = false
  @StorageProp('isFollowSystemSetting') isFollowSystemSetting: boolean = true
  @StorageProp('currentColorMode') currentColorMode: number = 0
  scroller: Scroller = new Scroller()
  @State index: number = 0
  pathStack: NavPathStack = new NavPathStack()
  @State tabOptions: SegmentButtonOptions = SegmentButtonOptions.tab({
    buttons: [{ text: $r('app.string.rule_setting') },
      { text: $r('app.string.general_setting') }] as ItemRestriction<SegmentButtonTextItem>,
    backgroundBlurStyle: BlurStyle.NONE,
    selectedBackgroundColor: $r('app.color.home_background')
  })
  @State @Watch('tabIndexUpdate') tabSelectedIndexes: number[] = [0]
  @State darkModeOptions: SegmentButtonOptions = SegmentButtonOptions.capsule({
    buttons: [{ text: $r('app.string.follow_system') }, { text: $r('app.string.on') },
      { text: $r('app.string.off') }] as SegmentButtonItemTuple,
    multiply: false,
    backgroundBlurStyle: BlurStyle.NONE,
    selectedBackgroundColor: $r('app.color.light')
  })
  @State @Watch('darkModeUpdate') darkModeIndexes: number[] = [0]
  @State @Watch('langUpdate') langIndex: number = 0
  @State showLangDetail: boolean = false
  // @State animDirOptions: SegmentButtonOptions = SegmentButtonOptions.capsule({
  //   buttons: [
  //     {
  //       icon: $r('app.media.auto'),
  //       selectedIcon: $r('app.media.auto'),
  //       accessibilityLevel: 'yes',
  //       accessibilityDescription: $r('app.string.auto')
  //     },
  //     {
  //       icon: $r('app.media.ic_desktop_squeeze_up'),
  //       selectedIcon: $r('app.media.ic_desktop_squeeze_up'),
  //       accessibilityLevel: 'yes',
  //       accessibilityDescription: $r('app.string.up')
  //     },
  //     {
  //       icon: $r('app.media.ic_desktop_squeeze_down'),
  //       selectedIcon: $r('app.media.ic_desktop_squeeze_down'),
  //       accessibilityLevel: 'yes',
  //       accessibilityDescription: $r('app.string.down')
  //     },
  //     {
  //       icon: $r('app.media.ic_desktop_squeeze_right'),
  //       selectedIcon: $r('app.media.ic_desktop_squeeze_right'),
  //       accessibilityLevel: 'yes',
  //       accessibilityDescription: $r('app.string.right')
  //     },
  //     {
  //       icon: $r('app.media.ic_desktop_squeeze_left'),
  //       selectedIcon: $r('app.media.ic_desktop_squeeze_left'),
  //       accessibilityLevel: 'yes',
  //       accessibilityDescription: $r('app.string.left')
  //     }
  //   ] as SegmentButtonItemTuple,
  //   multiply: false,
  //   backgroundBlurStyle: BlurStyle.NONE
  // })
  @State @Watch('animDirUpdate') animDirIndexes: number[] = [0]
  @StorageLink('flowLight') flowLight: boolean = true
  @State canFading: boolean = true
  @State showColorPickerRankDetail: boolean = false
  @Prop nav: boolean = true

  aboutToAppear() {
    AppStorage.setOrCreate('enableDarkMode', this.enableDarkMode)
    AppStorage.setOrCreate('isFollowSystemSetting', this.isFollowSystemSetting)
    if (this.nav) {
      __Ability__.showTabBarInSm = false;
    }
  }

  @Builder
  CustomTitle() {
    if (this.nav) {
      Row() {
        Text($r('app.string.setting'))
          .fontSize(24)
          .alignSelf(ItemAlign.Start)
          .margin({
            top: 15,
            left: 20
          })
          .fontWeight('bold')
      }.width('100%')
    }
  }

  build() {
    NavDestination() {
      SegmentButton({
        options: this.tabOptions,
        selectedIndexes: $tabSelectedIndexes
      }).width('60%').margin({ bottom: 10 })

      if (this.tabSelectedIndexes[0] === 0) {
        Column() {
          Text($r('app.string.rule_setting_des'))
        }.margin({ left: 15, right: 15, bottom: 15 })
      }

      Scroll(this.scroller) {
        Column() {
          Column() {
            List({ space: 20, initialIndex: 0 }) {
              ForEach(this.options, (item: settOptionModelGroup, index: number) => {
                ListItem() {
                  Text(item.name)
                    .fontSize(18).width('100%')
                    .alignSelf(ItemAlign.Start)
                    .margin({
                      left: 20, bottom: -10
                    })
                  //.fontWeight('bold')
                }.width('100%').padding({ left: 15, right: 15 })

                ListItemGroup() {
                  ForEach(item.sub, (subItem: settingOptionModel, subIndex: number) => {
                    ListItem() {
                      Column() {
                        Row() {
                          XCompose({
                            type: subItem.type,
                            icons: subItem.icon,
                            primaryText: subItem.name,
                            secondaryText: subItem.text,
                            endText: subItem.selectOptions,
                            defaultValue: XPreferencesUtil.getPreferencesValueSync('ScoreBoard', subItem.prefKey,
                              subItem.defaultValue) as number | boolean,
                            onSwitchChange: (isOn) => {
                              this.toggleUpdate(subItem.prefKey, isOn);
                            },
                            counterMinValue: 2,
                            counterMaxValue: 64,
                            onInc: () => {
                              if (subItem.prefKey === 'teamCount') {
                                XPreferencesUtil.putPreferencesValue('ScoreBoard', 'teamCount',
                                  XPreferencesUtil.getPreferencesValueSync('ScoreBoard', 'teamCount', 2) as number + 1);
                              }
                            },
                            onDec: () => {
                              if (subItem.prefKey === 'teamCount') {
                                XPreferencesUtil.putPreferencesValue('ScoreBoard', 'teamCount',
                                  XPreferencesUtil.getPreferencesValueSync('ScoreBoard', 'teamCount', 2) as number - 1);
                              }
                            }
                          })
                            .onClick(() => {
                              this.onOptionsClicked(subItem);
                            })
                        }.width('100%')
                        .padding({ top: 5, bottom: 5 })

                        if (subItem.prefKey === 'darkMode') {
                          SegmentButton({
                            options: this.darkModeOptions,
                            selectedIndexes: $darkModeIndexes
                          }).width('90%').margin({ bottom: 15 })
                        }
                        if (subItem.prefKey === 'lang' && this.showLangDetail) {
                          this.LangSetting(subItem)
                        }
                        // if (subItem.prefKey === 'animDir') {
                        //   SegmentButton({
                        //     options: this.animDirOptions,
                        //     selectedIndexes: $animDirIndexes
                        //   }).width('90%').margin({ bottom: 5 })
                        // }
                      }.width('100%')
                    }.width('100%')
                  })
                }
                .divider(this.egDivider)
                .clickEffect({ scale: 0.9, level: ClickEffectLevel.LIGHT })
                .shadow({
                  radius: this.nav ? 0 : 10,
                  color: Color.Gray,
                  offsetX: 0,
                  offsetY: 0
                })
                // .borderWidth(this.nav ? 0 : 1)
                // .borderColor(Color.Gray)
                .borderRadius(20)
                .backgroundColor($r('app.color.card_background'))
                .margin({ left: 15, right: 15 })

                if (index === this.options.length - 1) {
                  ListItem() {
                    Column() {
                      Blank('8')
                    }
                  }
                }
                //.margin({ bottom: !this.nav && index === this.options.length - 1 ? 16 : 0 })
              }
              )
            }.width('100%').transition(XAnimation.get('bottom'))

            //.alignListItem(ListItemAlign.Center)
          }.width('100%')

          Blank('50')
        }
        .width('100%')
        .constraintSize({ maxWidth: 600 })
      }
      .width('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.None)
      .borderRadius(20)
      .clip(true)
      .fadingEdge(this.canFading)
    }
    // .padding({
    //   top: this.nav ? __Ability__.getTopRectHeightInSidePage() : 0
    // })
    .margin({ top: this.nav ? 0 : -48 })
    .title(this.CustomTitle())
    .height('100%')
    .width('100%')
    .backgroundColor(this.nav ? $r('app.color.home_background') : Color.Transparent)
    .onBackPressed(() => {
      this.pathStack.pop()
      return true
    })
    .onWillDisappear(() => {
      if (this.index === 1) {
        XAnimation.run(() => {
          this.index = this.tabSelectedIndexes[0] = 0;
        });
      }
    })
    .onReady((context: NavDestinationContext) => {
      if (this.nav) {
        this.pathStack = context.pathStack;
        this.index = this.tabSelectedIndexes[0] = (context?.pathInfo?.param as indexData)?.index;
        this.name = mineSubPage[0].sub[this.index].name;
      }
      switch (this.index) {
        case 0:
          this.options = ruleSettingOption;
          break;
        case 1:
          this.options =
            deviceType === 'phone' || deviceType === 'foldable' ? generalSettingOption.concat(onlyInMiscDeviceOptions) :
              generalSettingOption;
          break;
      }
      this.loadPreferences();
    })
    .onBackPressed(()=>{
      __Ability__.showTabBarInSm = true;
      return false;
    })
  }

  @Builder
  LangSetting(subItem: settingOptionModel) {
    List() {
      ForEach(subItem.selectOptions, (item: ResourceStr, index: number) => {
        ComposeListItem({
          contentItem: ({
            iconStyle: IconType.NORMAL_ICON,
            icon: '',
            //primaryText: '双行列表',
            secondaryText: item
          }),
          operateItem: ({
            radio: {
              isCheck: this.langIndex === index,
              onChange: (value) => {
                this.langIndex = index;
              }
            }
          })
        }).height(45)
      })
    }
  }

  langUpdate() {
    this.specialOptions('lang', this.langIndex)
    XPreferencesUtil.putPreferencesValue('ScoreBoard', 'lang', this.langIndex)
  }

  toggleUpdate(prefKey: string, value: boolean) {
    switch (prefKey) {
      case 'rotateLock': {
        let context = getContext(this) as common.UIAbilityContext;
        let windowStage = context.windowStage;
        let windowClass: window.Window | undefined = undefined;
        windowStage.getMainWindow().then((data) => {
          windowClass = data;
          windowClass.setPreferredOrientation(value && canIUse('SystemCapability.Window.SessionManager') ?
          window.Orientation.AUTO_ROTATION_RESTRICTED : window.Orientation.AUTO_ROTATION);
          console.info('Succeeded in set Preferred Orientation');
        }).catch((err: BusinessError) => {
          console.error(`Failed to obtain the main window. Cause code: ${err.code}, message: ${err.message}`);
        })
        break;
      }
    }
  }

  onOptionsClicked(subItem: settingOptionModel) {
    if (subItem.prefKey === 'lang') {
      this.canFading = false;
      XAnimation.run(() => {
        this.showLangDetail = !this.showLangDetail;
      })
      this.canFading = true;
    } else if (subItem.prefKey === 'colorPickerRank') {
      this.canFading = false;
      XAnimation.run(() => {
        this.showColorPickerRankDetail = !this.showColorPickerRankDetail;
        this.scroller.scrollTo({ xOffset: 0, yOffset: this.scroller.currentOffset().yOffset + 270 });
      })
      this.canFading = true;
    } else if (subItem.prefKey === 'quickKeys') {
      this.pathStack.pushPath({ name: 'KeyCodes' });
    }
  }

  tabIndexUpdate() {
    this.canFading = false;
    XAnimation.run(() => {
      this.index = this.tabSelectedIndexes[0];
      switch (this.index) {
        case 0:
          this.options = ruleSettingOption
          break
        case 1:
          this.options =
            deviceType === 'phone' || deviceType === 'foldable' ? generalSettingOption.concat(onlyInMiscDeviceOptions) :
              generalSettingOption;
          break
      }
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0 });
    })
    this.loadPreferences()
    this.canFading = true;
  }

  darkModeUpdate() {
    this.specialOptions('darkMode', this.darkModeIndexes[0])
    XPreferencesUtil.putPreferencesValue('ScoreBoard', 'darkMode', this.darkModeIndexes[0])
  }

  animDirUpdate() {
    XAnimation.run(() => {
      this.options[1].sub[0].defaultValue = this.animDirIndexes[0];
    });
    let animDir = 'auto';
    switch (this.animDirIndexes[0]) {
      case 1:
        animDir = 'up';
        break;
      case 2:
        animDir = 'bottom';
        break;
      case 3:
        animDir = 'right';
        break;
      case 4:
        animDir = 'left';
        break;
    }
    XAnimation.set(animDir);
    XPreferencesUtil.putPreferencesValue('ScoreBoard', 'animDir', this.animDirIndexes[0]);
  }

  loadPreferences() {
    for (let i = 0; i < this.options.length; i++) {
      for (let j = 0; j < this.options[i].sub.length; j++) {
        let value = XPreferencesUtil.getPreferencesValueSync('ScoreBoard', this.options[i].sub[j].prefKey,
          this.options[i].sub[j].defaultValue)
        if (this.options[i].sub[j].type == XComposeType.Switch) {
          this.options[i].sub[j].defaultValue = value as boolean
        } else {
          this.options[i].sub[j].defaultValue = value as number
        }
        if (this.options[i].sub[j].prefKey === 'darkMode') {
          this.darkModeIndexes[0] = value as number;
        } else if (this.options[i].sub[j].prefKey === 'lang') {
          this.langIndex = value as number;
        } else if (this.options[i].sub[j].prefKey === 'animDir') {
          this.animDirIndexes[0] = value as number;
        }
      }
    }
  }

  specialOptions(prefKey: string, index: number) {
    if (prefKey == 'darkMode') {
      switch (index) {
        case 0:
          this.isFollowSystemSetting = true;
          this.enableDarkMode = false;
          setAutoColorMode(XContext.getAbilityContext());
          break;
        case 1:
          this.isFollowSystemSetting = false;
          setDarkColorMode(XContext.getAbilityContext());
          break;
        case 2:
          this.isFollowSystemSetting = false;
          setLightColorMode(XContext.getAbilityContext());
          break;
      }
      return true
    } else if (prefKey == 'lang') {
      changeLanguage(index)
      return true
    }
    return false
  }
}