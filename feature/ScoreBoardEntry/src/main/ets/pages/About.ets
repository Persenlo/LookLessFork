import { XAbility } from "../base/XAbility"
import { XAnimation } from "../base/XAnimation"
import { XContext } from "../base/XContext"
import { deviceType } from "../base/XPreferencesUtil"
import { DividerTmp } from "../components/base/DividerTmp"
import { XCompose, XComposeType } from "../components/base/XCompose"
import { PolicyInAbout0Builder, PolicyInAbout1Builder } from "../components/Policy"
import { SupportDeveloper } from "../components/SupportDeveloper"
import { aboutSubPage, indexData, subPage, totalPage } from "../models/MineSubPage"
import { versions_v2 } from "../models/VersionInfo"
import { __Ability__ } from "../models/__Global__"


@Builder
export function AboutBuilder(name: string, param: Object) {
  About()
}

@Entry
@ComponentV2
struct About {
  @Local egDivider: DividerTmp = new DividerTmp(0.5, 10, 10, '#ffd6d4d4')
  pathStack: NavPathStack = new NavPathStack()
  @Local showPolicy0: boolean = false
  @Local showPolicy1: boolean = false
  @Local iconClickCount: number = 0
  private lastClickTime: number = 0
  @Local handlePopup: boolean = false
  @Local showSupport: boolean = false

  //@Local viewSandbox: boolean = false
  //@Provider('fileDirs') fileDirs: FileDirs | null = null;

  aboutToAppear(): void {
    __Ability__.showTabBarInSm = false;
  }

  @Builder
  CustomTitle() {
    Row() {
      Text($r('app.string.about'))
        .fontSize(24)
        .alignSelf(ItemAlign.Start)
        .margin({
          top: 15,
          left: 20
        })
        .fontWeight('bold')
    }.width('100%')
  }

  build() {
    NavDestination() {
      Scroll() {
        Column() {
          this.TopPanel()
          this.MainPanel()
          Blank('50')
        }.bindSheet($$this.showSupport, SupportDeveloper(), {
          detents: [SheetSize.MEDIUM, SheetSize.LARGE],
          title: { title: $r('app.string.support_developer'), subtitle: $r('app.string.support_devoloper_des') },
          dragBar: true,
          blurStyle: BlurStyle.Thick,
          showClose: true,
          // shadow: {
          //   radius: 25,
          //   color: Color.Gray,
          //   offsetX: 0,
          //   offsetY: 0
          // },
          enableOutsideInteractive: false,
          preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM
        }).constraintSize({ maxWidth: 600 })
      }
      .fadingEdge(true)
      .width('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.None)
      .transition(XAnimation.get('bottom'))
      .bindSheet($$this.showPolicy1, PolicyInAbout1Builder(), {
        detents: [SheetSize.LARGE, SheetSize.MEDIUM],
        dragBar: true,
        blurStyle: BlurStyle.Thick,
        showClose: true,
        // shadow: {
        //   radius: 25,
        //   color: Color.Gray,
        //   offsetX: 0,
        //   offsetY: 0
        // },
        enableOutsideInteractive: false,
        preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM
      })
    }
    .title(this.CustomTitle())
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.home_background')) //'#f0f0f0'
    .onBackPressed(() => {
      __Ability__.showTabBarInSm = true;
      return false;
    })
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
    .bindSheet($$this.showPolicy0, PolicyInAbout0Builder(), {
      detents: [SheetSize.LARGE, SheetSize.MEDIUM],
      dragBar: true,
      blurStyle: BlurStyle.Thick,
      showClose: true,
      // shadow: {
      //   radius: 25,
      //   color: Color.Gray,
      //   offsetX: 0,
      //   offsetY: 0
      // },
      enableOutsideInteractive: false,
      preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM
    })
  }

  @Builder
  TopPanel() {
    Column() {
      Image($r('app.media.startIcon'))
        .borderRadius(20)
        .width(80)
        .margin({ bottom: 10 })
        .draggable(false)
        .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
        .shadow({
          radius: 10,
          color: $r('app.color.icon_border'),
          offsetX: 0,
          offsetY: 0
        })
      // .onClick(() => {
      //   if (!__Setting__.developerOptions) {
      //     const currentTime = new Date().getTime();
      //     if (currentTime - this.lastClickTime < 500) {
      //       this.iconClickCount++;
      //     } else {
      //       this.iconClickCount = 0; // 超时重置
      //     }
      //     this.lastClickTime = currentTime;
      //     if (this.iconClickCount >= 5) {
      //       console.log("连续点击5次");
      //       this.iconClickCount = 0; // 触发后重置
      //       if (XContext.getAbilityContext().abilityInfo.bundleName == 'com.soulharbor.pixelartisan.test') {
      //         __Setting__.developerOptions = true;
      //         NeoPreferencesUtil.putPreferencesValue('NeoPaint', 'developerOptions', true);
      //       }
      //       this.handlePopup = true;
      //     }
      //   }
      // })
      Text($r('app.string.app_name')).fontSize(19).fontColor($r('app.color.font_3rd'))
      Row() {
        Text($r('app.string.version')).fontSize(15).fontColor($r('app.color.font_2nd'))
        Text(' ' + versions_v2[0].subVersionInfo[0].version).fontSize(15).fontColor($r('app.color.font_2nd'))
      }

      if (XContext.getAbilityContext().abilityInfo.bundleName == 'com.soulharbor.pixelartisan.test') {
        Text('开发者内部版本').fontSize(12).fontColor($r('app.color.font_2nd'))
      }
    }.margin({ top: 35, bottom: 45 }).transition(XAnimation.get('down'))

    // .bindPopup(this.handlePopup, {
    //   // PopupOptions类型气泡的内容
    //   message: __Setting__.developerOptions ? '已开启像素匠实验性选项' : '(^ ~ ^)',
    //   messageOptions: {
    //     // 气泡的文本样式
    //     textColor: $r('app.color.font_3rd'),
    //     font: {
    //       size: '14vp'
    //     }
    //   },
    //   placement: Placement.Bottom,
    //   enableArrow: false, // 气泡弹出时不显示箭头
    //   targetSpace: '15vp',
    //   onStateChange: (e) => {
    //     let timer = setTimeout(() => {
    //       this.handlePopup = false
    //     }, 2000)
    //     if (!e.isVisible) {
    //       this.handlePopup = false
    //       clearTimeout(timer)
    //     }
    //   },
    //   onWillDismiss: false
    // })
  }

  @Builder
  MainPanel() {
    Column() {
      List({ space: 20, initialIndex: 0 }) {
        ForEach(aboutSubPage, (item: totalPage, index: number) => {
          ListItemGroup({ style: ListItemGroupStyle.CARD }) {
            ForEach(item.sub, (subItem: subPage, subIndex: number) => {
              ListItem() {
                XCompose({
                  type: XComposeType.Arrow,
                  primaryText: subItem.name,
                  icons: [subItem.icon],
                  action: () => {
                    this.onClickEvent(subItem, subIndex);
                  }
                }).width('100%')
              }.width('100%')
            })
          }.width('100%').divider(this.egDivider)
        }
        )
      }.width('100%').alignListItem(ListItemAlign.Center)
    }.justifyContent(FlexAlign.Start).width('100%')

    // .bindSheet($$this.viewSandbox, SandBoxViewerSheet(), {
    //   detents: [SheetSize.MEDIUM, SheetSize.LARGE],
    //   //backgroundColor: Color.Gray,
    //   dragBar: true,
    //   blurStyle: BlurStyle.Thick,
    //   showClose: true,
    //   preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM,
    //   title: { title: $r('app.string.sandbox') },
    //   // shadow: {
    //   //   radius: 25,
    //   //   color: Color.Gray,
    //   //   offsetX: 0,
    //   //   offsetY: 0
    //   // },
    //   enableOutsideInteractive: false
    // })
  }

  onClickEvent(subItem: subPage, subIndex: number) {
    const context = XContext.getAbilityContext();
    switch (subItem.url) {
      case 'Version': {
        let nd: indexData = { index: subIndex };
        this.pathStack.pushPathByName(subItem.url, nd);
        break;
      }
      case 'mailto:isoneheart@petalmail.com?subject=【计分板反馈建议】': {
        XAbility.startEmailAbility(context, subItem.url);
        break;
      }
      case 'com.soulharbor.scoreboard': {
        XAbility.startAppGalleryDetailAbility(context, 'com.soulharbor.scoreboard');
        break;
      }
      case 'user': {
        this.showPolicy0 = true;
        break;
      }
      case 'privacy': {
        this.showPolicy1 = true;
        break;
      }
      case 'TecShare':
      case 'SpecialThank':
      case 'QS': {
        this.pathStack.pushPath({ name: subItem.url });
        break;
      }
      case 'QQ': {
        XAbility.copyStrToPasteBoard('835854492');
        XAbility.startQQGroupAbility(XContext.getAbilityContext(), 835854492);
        //startQQPeopleAbility(this.uiContent,2129065655)
        break;
      }
      case 'Support': {
        this.showSupport = true;
        break;
      }
      // case 'viewSandbox': {
      //   this.fileDirs = new FileDirs(XContext.getFilesDir());
      //   this.viewSandbox = true;
      //   break;
      // }
      default: {
        if (subItem.url !== ' ') {
          XAbility.startBrowsableAbility(context, subItem.url);
        }
      }
    }
  }
}