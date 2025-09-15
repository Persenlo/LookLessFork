import { __ScoreData__ } from "../models/ScoreData"
import { XContext } from "../base/XContext";
import { __Ability__, __Setting__ } from "../models/__Global__";
import { indexData, mineSubPage, subPage, totalPage } from "../models/MineSubPage";
import { XCompose, XComposeType } from "../components/base/XCompose";
import { DividerTmp } from "../components/base/DividerTmp";
import { XBreakPoint } from "../base/XBreakPoint";

@Builder
export function MineBuilder() {
  Mine()
}

@ComponentV2
export struct Mine {
  @Local titleWidth: number = 400
  pathStack: NavPathStack = new NavPathStack()

  @Builder
  CustomTitle() {
    Column() {
      Text($r('app.string.mine'))
        .fontSize(24)
        .alignSelf(ItemAlign.Start)
        .margin({
          top: 15,
          left: 20
        })
        .fontWeight('bold')
        .textOverflow({ overflow: TextOverflow.MARQUEE })
        .width(this.titleWidth)
        .textAlign(TextAlign.Start)
    }.width('100%')
    .onSizeChange((newValue) => {
      this.titleWidth = newValue.width as number - 70;
    })
  }

  build() {
    Navigation(this.pathStack) {
      Scroll() {
        Column() {
          List({ space: 20, initialIndex: 0 }) {
            ForEach(mineSubPage, (item: totalPage, index: number) => {
              ListItemGroup({ style: ListItemGroupStyle.CARD }) {
                ForEach(item.sub, (subItem: subPage, subIndex: number) => {
                  ListItem() {
                    XCompose({
                      type: XComposeType.Arrow,
                      primaryText: subItem.name,
                      icons: [subItem.icon],
                      action: () => {
                        let nd: indexData = { index: subIndex };
                        if (this.pathStack.size() > 0 && XBreakPoint.biggerThanSm()) {
                          this.pathStack.replacePathByName(subItem.url, nd);
                        } else {
                          this.pathStack.pushPathByName(subItem.url, nd);
                        }
                      }
                    })
                      .width('100%')
                  }.width('100%')
                })
              }
              .width('100%').divider(new DividerTmp(0.5, 50, 10, '#ffd6d4d4'))

              // .transition(XAnimation.getAnimation('bottom'))
            })
          }
        } //.padding({ left: 15, right: 15 })
      }
    }
    .height('100%')
    .width('100%')
    .padding({ top: XContext.px2vp(__Ability__.topRectHeight) })
    .hideToolBar(true)
    .backgroundColor($r('app.color.home_background'))
    .title(this.CustomTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .mode(XBreakPoint.sm() ? NavigationMode.Stack : NavigationMode.Split)
  }
}