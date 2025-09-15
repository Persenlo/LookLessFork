import { ComposeListItem, IconType } from "@kit.ArkUI"
import { XAbility } from "../base/XAbility"
import { XContext } from "../base/XContext"
import { DividerTmp } from "./base/DividerTmp"

@Builder
export function SupportDeveloper() {
  Column() {
    Image($r('app.media.support_developer')).draggable(false).width('100%')
    Column() {
      List({ space: 20, initialIndex: 0 }) {
        ListItemGroup() {
          ListItem() {
            ComposeListItem({
              contentItem: ({
                icon: $r('app.media.aifadian'),
                iconStyle: IconType.SYSTEM_ICON,
                primaryText: $r('app.string.afdian')
              }),
              operateItem: ({
                arrow: {
                  value: $r('app.media.chevron_right'),
                  action: () => {
                    XAbility.startBrowsableAbility(XContext.getAbilityContext(), 'https://afdian.com/a/PixelArtisan');
                  }
                }
              })
            }).onClick(() => {
              XAbility.startBrowsableAbility(XContext.getAbilityContext(), 'https://afdian.com/a/PixelArtisan');
            }).width('100%')
          }.width('100%')
        }
        .divider(new DividerTmp(0.5, 10, 10, '#ffd6d4d4'))
        .shadow({
          radius: 10,
          color: Color.Gray,
          offsetX: 0,
          offsetY: 0
        })
        .borderRadius(20)
        .backgroundColor($r('app.color.card_background'))
        .margin(10)
      }.width('100%').alignListItem(ListItemAlign.Center)
      .height('auto').margin({ bottom: 15 })
    }.justifyContent(FlexAlign.Start).width('100%').margin({ top: 20 })
  }.padding({ left: 50, right: 50 })
}