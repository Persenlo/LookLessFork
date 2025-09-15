import { SLazyForEachList } from '../base/SLazyForEachUtil'
import { common } from '@kit.AbilityKit'
import { DividerTmp } from '../components/base/DividerTmp'
import { BigVersion } from '../components/BigVersion'
import { bigVersion, versionInfo, versions_v2 } from '../models/VersionInfo'
import { XCompose, XComposeArrowDirection, XComposeType } from '../components/base/XCompose'
import { __Ability__ } from '../models/__Global__'
import { componentUtils } from '@kit.ArkUI'
import { XAnimation } from '../base/XAnimation'

@Builder
export function VersionBuilder() {
  Version()
}

@Builder
export function VersionSheet() {
  Version({ inSheet: true })
}

@Entry
@ComponentV2
struct Version {
  scroller: Scroller = new Scroller()
  @Local egDivider: DividerTmp = new DividerTmp(0.5, 50, 10, '#ffd6d4d4')
  //pageInfos: NavPathStack = new NavPathStack()
  pathStack: NavPathStack = new NavPathStack()
  @Local currentBigVersionIndex: number = -1
  @Local currentVersionIndex: number = -1
  @Local showMoreVersion: boolean = true
  @Local titleWidth: number = 400
  @Param @Once inSheet: boolean = false
  @Local showVersionDetailText: boolean = false

  @Builder
  CustomTitle() {
    Column() {
      Row() {
        Text($r('app.string.version_info'))
          .fontSize(this.inSheet ? 20 : 24)
          .alignSelf(ItemAlign.Start)
          .textOverflow({ overflow: TextOverflow.MARQUEE })
          .width(this.titleWidth)
          .margin({
            top: this.inSheet ? 30 : 15,
            left: 20
          })
          .fontWeight('bold')
      }.width('100%')
      .id('versionTitle')
    }
  }

  build() {
    NavDestination() {
      Column() {
        Scroll(this.scroller) {
          Column() {
            BigVersion({ inBindSheet: this.inSheet }).margin({ top: 10 })
              .padding(this.inSheet ? { left: 15, right: 15 } : 0)
            Text('小版本更新内容')
              .fontSize(18)
              .fontWeight('bold')
              .textAlign(TextAlign.Start)
              .width('100%')
              .margin({ top: this.inSheet ? 0 : 15 })
              .padding(this.inSheet ? { left: 15, right: 15 } : 0)
              .constraintSize({ maxWidth: 600 })
            List() {
              LazyForEach(new SLazyForEachList(versions_v2), (subVersions: bigVersion, bigSubIndex: number) => {
                ListItemGroup() {
                  ForEach(subVersions.subVersionInfo, (subItem: versionInfo, subIndex: number) => {
                    ListItem() {
                      Column() {
                        XCompose({
                          primaryText: 'V' + subItem.version,
                          secondaryText: subItem.relTime,
                          symbols: [subItem.type == 'beta' ? $r('sys.symbol.lock') : $r('sys.symbol.lock_open')],
                          type: XComposeType.Arrow,
                          arrowDirection: () => {
                            return this.currentVersionIndex === subIndex ? XComposeArrowDirection.Top :
                            XComposeArrowDirection.Bottom;
                          },
                          action: () => {
                            this.onClickEvent(bigSubIndex, subIndex);
                          }
                        })
                        // ComposeListItem({
                        //   contentItem: ({
                        //     iconStyle: IconType.SYSTEM_ICON,
                        //     icon: subItem.type == 'beta' ? $r('app.media.lock') : $r('app.media.lock_open'),
                        //     primaryText: 'V' + subItem.version,
                        //     secondaryText: subItem.relTime
                        //   }),
                        //   operateItem: (subItem.text ? {
                        //     text: '󰊖',
                        //     icon: {
                        //       value: this.currentBigVersionIndex === bigSubIndex &&
                        //         this.currentVersionIndex === subIndex ? $r('sys.media.ohos_ic_public_arrow_up') :
                        //       $r('sys.media.ohos_ic_public_arrow_down'),
                        //       action: () => {
                        //         this.onClickEvent(bigSubIndex, subIndex);
                        //       }
                        //     }
                        //   } : {
                        //     icon: {
                        //       value: this.currentBigVersionIndex === bigSubIndex &&
                        //         this.currentVersionIndex === subIndex ? $r('sys.media.ohos_ic_public_arrow_up') :
                        //       $r('sys.media.ohos_ic_public_arrow_down'),
                        //       action: () => {
                        //         this.onClickEvent(bigSubIndex, subIndex);
                        //       }
                        //     }
                        //   })
                        // }).onClick(() => {
                        //   this.onClickEvent(bigSubIndex, subIndex);
                        //}).width('100%')
                        if (this.currentBigVersionIndex === bigSubIndex && this.currentVersionIndex === subIndex) {
                          Column() {
                            Column() {
                              Text(subItem.text).width('90%').fontWeight('bold')
                              Text(subItem.info)
                                .width('90%')
                            }
                            //.height(this.showVersionDetailText ? 'auto' : 0)
                            .opacity(this.showVersionDetailText ? 1 : 0)
                            // .offset({ y: this.showVersionDetailText ? 0 : -100 })
                            .scale(this.showVersionDetailText ? {} : { x: 0.5, y: 0.5 })
                            .onAppear(() => {
                              setTimeout(() => {
                                XAnimation.run(() => {
                                  this.showVersionDetailText = true;
                                });
                              }, 100);
                            })
                            .onDisAppear(() => {
                              this.showVersionDetailText = false;
                            })
                          }.onClick(() => {
                            this.onClickEvent(bigSubIndex, subIndex);
                          }).margin({ bottom: 5 })
                        }
                      }
                    }.width('100%')
                  })
                }
                .divider(this.egDivider)
                .margin({
                  top: this.inSheet ? 10 : 0,
                  //bottom: 15,
                  left: this.inSheet ? 15 : 0,
                  right: this.inSheet ? 15 : 0
                })
                .backgroundColor($r('app.color.card_background'))
                .borderRadius(20)
                .shadow({
                  radius: this.inSheet ? 10 : 0,
                  color: Color.Gray,
                  offsetX: 0,
                  offsetY: 0
                })
              })
              ListItemGroup() {
                ListItem() {
                  // ComposeListItem({
                  //   contentItem: ({
                  //     iconStyle: IconType.SYSTEM_ICON,
                  //     icon: $r('app.media.worldclock_fill_2'),
                  //     primaryText: '更早的版本信息',
                  //     secondaryText: '前往浏览器查看'
                  //   }),
                  //   operateItem: {
                  //     arrow: {
                  //       value: $r('app.media.chevron_right'),
                  //       action: () => {
                  //         startBrowsableAbility(this.getUIContext().getHostContext() as common.UIAbilityContext,
                  //           'https://atomgit.com/xheart1/openPixel/blob/fe47d773f7a1453233a2cdf0c25977d7639141d8/DevelopmentLogs.md');
                  //       }
                  //     }
                  //   }
                  // }).onClick(() => {
                  //   startBrowsableAbility(this.getUIContext().getHostContext() as common.UIAbilityContext,
                  //     'https://atomgit.com/xheart1/openPixel/blob/fe47d773f7a1453233a2cdf0c25977d7639141d8/DevelopmentLogs.md');
                  //}).width('100%')
                }.width('100%')
              }.borderRadius(20).backgroundColor($r('app.color.card_background'))
              .shadow({
                radius: this.inSheet ? 10 : 0,
                color: Color.Gray,
                offsetX: 0,
                offsetY: 0
              })
              .margin(this.inSheet ? {
                left: 15,
                right: 15,
                bottom: 10
              } : 0)
            }
            .chainAnimation(true)
            .alignListItem(ListItemAlign.Center)
            .margin({
              top: 10,
              bottom: 30
            })
            .scrollBar(BarState.Off)
            .width('100%')
            .height('auto')
            .constraintSize({ maxWidth: 600 })
          }.constraintSize({ maxWidth: 600 })
        }
        .padding(this.inSheet ? 0 : { left: 15, right: 15 })
        //.fadingEdge(true)
        .width('100%')
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.None)
        .transition(XAnimation.get('bottom'))

        //.fadingEdge(this.canFading)
      }
      .width('100%')
      .height('100%')
      .borderRadius(20)
      .clip(true)
    }
    .title(this.CustomTitle())
    .onSizeChange(() => {
      this.titleWidth = this.getUIContext().px2vp(componentUtils.getRectangleById('versionTitle').size.width) - 70
    })
    .onBackPressed(() => {
      this.pathStack.pop()
      return true
    })
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
    .backgroundColor(this.inSheet ? Color.Transparent : $r('app.color.home_background'))
  }

  onClickEvent(bigSubIndex: number, subIndex: number) {
    if (this.currentBigVersionIndex === bigSubIndex && this.currentVersionIndex === subIndex) {
      XAnimation.run(() => {
        this.showVersionDetailText = false;
      });
      setTimeout(() => {
        XAnimation.run(() => {
          this.currentBigVersionIndex = this.currentVersionIndex = -1;
        })
      }, 100);
    } else {
      XAnimation.run(() => {
        this.currentBigVersionIndex = bigSubIndex;
        this.currentVersionIndex = subIndex;
      }, 350);
    }
  }
}