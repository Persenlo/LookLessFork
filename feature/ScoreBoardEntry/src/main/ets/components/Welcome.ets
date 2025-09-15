import { killAllProcesses } from '../base/CommonCentext'
import { LPermissionManger } from '../base/LPermissionManger'
import { XAbility } from '../base/XAbility'
import { XAnimation } from '../base/XAnimation'
import { XContext } from '../base/XContext'
import XPreferencesUtil from '../base/XPreferencesUtil'
import { XRelativeAlignRules } from '../base/XRelativeAlignRules'
import { PolicyInAbout0Builder, PolicyInAbout1Builder } from './Policy'

@Builder
export function WelcomeBuilder() {
  Welcome()
}

@ComponentV2
struct Welcome {
  @Local currentIndex: number = 0
  @Consumer('showFirstBindSheet') showFirstBindSheet: boolean = false
  @Local bigVersionEffect1Offset: number[] = [100, -100]
  @Local bigVersionEffect1Opacity: number = 0.4
  @Local bigVersionEffect1Scale: number = 0.4
  @Local bigVersionEffect2Offset: number[] = [-100, -100]
  @Local bigVersionEffect2Opacity: number = 0.4
  @Local bigVersionEffect2Scale: number = 0.4
  @Local showTitleInPolicy: boolean = true
  @Local policyIndex: number = 0

  onBackPress(): boolean | void {
    return true;
  }

  build() {
    if (this.currentIndex === 0) {
      RelativeContainer() {
        Row() {
          Divider()
            .strokeWidth(5)
            .color(Color.Gray)
            .borderRadius(20)
            .clip(true)
            .width(100)
        }.height(15)
        .alignRules(XRelativeAlignRules.topCenter()).margin({ top: 5 })

        Image($r('app.media.ScoreBoardTitle')).draggable(false).width('100%').alignRules(XRelativeAlignRules.center())
          .offset({ y: -50, x: 10 })

        Column() {
          Text(XContext.getStringFromResource($r('app.string.welcome')) + ' ' +
          XContext.getStringFromResource($r('app.string.app_saying')))
            .fontSize(15)
            .fontColor(Color.White)
            .fontWeight('bold')
            .margin({ bottom: 10 })
            .textAlign(TextAlign.Center)
        }.alignRules(XRelativeAlignRules.center())
        .offset({ y: 50 })
        // .transition(XAnimation.getAnimation('bottom'))
        .geometryTransition('welcomeCenter')

        Button({ type: ButtonType.Circle }) {

          Text() {
            SymbolSpan($r('sys.symbol.arrow_right')).fontSize(40).fontColor([Color.White]).fontWeight('bold')
          }
        }
        .onClick(() => {
          XAnimation.run(() => {
            this.currentIndex = 1;
          })
        })
        .width(80)
        .height(80)
        .backgroundColor('#ff5e5e')
        .opacity(0.8)
        .alignRules(XRelativeAlignRules.center())
        .offset({ y: 150 })
        .geometryTransition('welcomeButtons')

        // .transition(XAnimation.getAnimation('bottom'))
      }
      .height('100%')
      .width('100%')
      .backgroundColor('#ffffa4a4')
      .geometryTransition('welcomeBlack')
    } else if (this.currentIndex === 1) {
      RelativeContainer() {
        Row() {
          Divider()
            .strokeWidth(5)
            .color(Color.Gray)
            .borderRadius(20)
            .clip(true)
            .width(100)
        }.height(15)
        .alignRules(XRelativeAlignRules.topCenter()).margin({ top: 5 })

        Column() {
          if (this.showTitleInPolicy) {
            RelativeContainer() {

              Column() {
                Text() {
                  SymbolSpan($r('sys.symbol.person_shield_fill')).fontSize(40).fontColor([$r('app.color.button_light')])
                }

                Text($r('app.string.confirm_and_get'))
                  .fontWeight('bold')
                  .margin({ top: 10 })
                  .fontSize(21)
                  .fontColor(Color.White)
                Row() {
                  Text($r('app.string.user_policy'))
                    .fontColor($r('app.color.text_can_click'))
                    .fontWeight('bold')
                    .onClick(() => {
                      XAnimation.run(() => {
                        this.policyIndex = 0;
                      });
                    })
                  Text($r('app.string.and')).fontColor($r('app.color.font_3rd')).margin(5).fontColor(Color.White)
                  Text($r('app.string.privacy_policy'))
                    .fontColor($r('app.color.text_can_click'))
                    .fontWeight('bold')
                    .onClick(() => {
                      XAnimation.run(() => {
                        this.policyIndex = 1;
                      });
                    })
                }.margin({ top: 5 })

                Text('更新日期：2025年8月29日').fontWeight('bold').margin({ top: 5 }).fontColor(Color.Gray)
              }.alignRules(XRelativeAlignRules.center())
            }
            .width('100%')
            .alignRules(XRelativeAlignRules.center())
            .backgroundColor('#ffffa4a4')
            .height(200)
            .borderRadius(20)
            .geometryTransition('welcomeBlack')
            .clip(true)
            .flexShrink(0)
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
          }

          Column() {
            Column() {
              if (this.policyIndex === 0) {
                PolicyInAbout0Builder()
              } else {
                PolicyInAbout1Builder()
              }
            }
            .clip(true)
          }
          .flexShrink(1)
          .shadow({
            radius: 10, color: Color.Gray
          })
          .borderRadius(20)
          .clip(true)
          .margin({ top: 15, bottom: 15 })

          //.constraintSize({ minHeight: 200 })

          Column() {
            Row() {
              Row() {
                Button($r('app.string.refuse_and_back'))
                  .width('100%')
                  .type(ButtonType.Normal)
                  .borderRadius(20)
                  .backgroundColor('#ff793128')
                  .fontColor(Color.White)
                  .onClick(() => {
                    killAllProcesses(XContext.getAbilityContext());
                  })
              }.padding({ right: 7.5 }).width('50%')

              Row() {
                Button($r('app.string.agree_and_next'), { buttonStyle: ButtonStyleMode.NORMAL })
                  .width('100%')
                  .type(ButtonType.Normal)
                  .borderRadius(20)
                  .backgroundColor('#ff28792c')
                  .fontColor(Color.White)
                  .onClick(() => {
                    XAnimation.run(() => {
                      this.currentIndex = 2;
                    });
                  })
              }.padding({ left: 7.5 }).width('50%')
            }.width('100%')
          }.height(90)
          .flexShrink(0)
        }.height('100%').margin({ top: 25, left: 15, right: 15 })

      }.height('100%')
      .width('100%')
      .backgroundColor($r('app.color.card_background'))
      .onSizeChange((newValue) => {
        if (newValue.height as number === 0) {
          return;
        }
        this.showTitleInPolicy = newValue.height as number > 500;
      })
    }
    // else if (this.currentIndex === 2) {
    //   RelativeContainer() {
    //     Row() {
    //       Divider()
    //         .strokeWidth(5)
    //         .color(Color.Gray)
    //         .borderRadius(20)
    //         .clip(true)
    //         .width(100)
    //     }.height(15)
    //     .alignRules(XRelativeAlignRules.topCenter()).margin({ top: 5 })
    //
    //     Column() {
    //       Text('参与用户内测反馈计划？')
    //         .fontSize(24)
    //         .fontColor(Color.White)
    //         .fontWeight('bold')
    //         .width(300)
    //         .textAlign(TextAlign.Start)
    //       Text('加入讨论组，获取最新资讯或参与测试')
    //         .fontSize(15)
    //         .fontColor(Color.Gray)
    //         .textAlign(TextAlign.Start)
    //         .margin({ top: 5 })
    //         .width(300)
    //       Column() {
    //         Row() {
    //           Button($r('app.string.copy_qq_group_number'))
    //             .width('100%')
    //             .type(ButtonType.Normal)
    //             .borderRadius(20)
    //             .backgroundColor(Color.Transparent)
    //             .fontColor(Color.White)
    //             .onClick(() => {
    //               XAbility.copyStrToPasteBoard('835854492');
    //             })
    //             .shadow({ radius: 10, color: Color.Gray })
    //         }.width(300).margin({ top: 15 })
    //
    //         Row() {
    //           Button($r('app.string.goto_qq'))
    //             .width('100%')
    //             .type(ButtonType.Normal)
    //             .borderRadius(20)
    //             .backgroundColor(Color.Transparent)
    //             .fontColor(Color.White)
    //             .onClick(() => {
    //               XAbility.startQQGroupAbility(XContext.getAbilityContext(), 835854492);
    //             })
    //             .shadow({ radius: 10, color: Color.Gray })
    //         }.width(300).margin({ top: 10 })
    //       }.width(300)
    //
    //     }.alignRules(XRelativeAlignRules.center())
    //     // .transition(XAnimation.getAnimation('bottom'))
    //     .geometryTransition('welcomeCenter')
    //     .transition(XAnimation.get('right'))
    //
    //     Button({ type: ButtonType.Circle }) {
    //
    //       Text() {
    //         SymbolSpan($r('sys.symbol.arrow_right')).fontSize(40).fontColor([Color.White]).fontWeight('bold')
    //       }
    //     }
    //     .onClick(() => {
    //       // this.showFirstBindSheet = false;
    //       // XPreferencesUtil.putPreferencesValue('NeoPaint', 'finishWelcome', true);
    //       this.currentIndex = 3;
    //     })
    //     .width(80)
    //     .height(80)
    //     .backgroundColor('#ff5e5e')
    //     .opacity(0.8)
    //     .alignRules(XRelativeAlignRules.center())
    //     .offset({ y: 150 })
    //     .geometryTransition('welcomeButtons')
    //
    //     // .transition(XAnimation.getAnimation('bottom'))
    //   }
    //   .height('100%')
    //   .width('100%')
    //   .backgroundColor('#ffffa4a4')
    //   .geometryTransition('welcomeBlack')
    // }
    else if (this.currentIndex === 2) {
      RelativeContainer() {
        Row() {
          Divider()
            .strokeWidth(5)
            .color(Color.Gray)
            .borderRadius(20)
            .clip(true)
            .width(100)
        }.height(15)
        .alignRules(XRelativeAlignRules.topCenter()).margin({ top: 5 })

        Column() {
          Image($r('app.media.startIcon'))
            .borderRadius(20)
            .width(80)
            .margin({ bottom: 10 })
            .draggable(false)
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.9 })
            .shadow({
              radius: 10,
              color: Color.Gray,
              offsetX: 0,
              offsetY: 0
            })
          Text($r('app.string.app_name'))
            .fontSize(24)
            .fontColor(Color.White)
            .fontWeight('bold')
            .width(300)
            .textAlign(TextAlign.Center)
            .margin({ top: 15 })
          Text($r('app.string.ready'))
            .textAlign(TextAlign.Center)
            .margin({ top: 10 })
            .fontColor(Color.Gray)
        }.alignRules(XRelativeAlignRules.center())
        // .transition(XAnimation.getAnimation('bottom'))
        .geometryTransition('welcomeCenter')
        .transition(XAnimation.get('right'))

        Button({ type: ButtonType.Circle }) {

          Text() {
            SymbolSpan($r('sys.symbol.checkmark')).fontSize(40).fontColor([Color.White]).fontWeight('bold')
          }
        }
        .onClick(() => {
          this.showFirstBindSheet = false;
          XPreferencesUtil.putPreferencesValue('ScoreBoard', 'finishWelcome', true);
          LPermissionManger.reqPermissionsFromUserWithAbility(['ohos.permission.DISTRIBUTED_DATASYNC'], XContext.getAbilityContext());
        })
        .width(80)
        .height(80)
        .backgroundColor('#ff5e5e')
        .opacity(0.8)
        .alignRules(XRelativeAlignRules.center())
        .offset({ y: 150 })
        .geometryTransition('welcomeButtons')

        // .transition(XAnimation.getAnimation('bottom'))
      }
      .height('100%')
      .width('100%')
      .backgroundColor('#ffffa4a4')
      .geometryTransition('welcomeBlack')
    }
  }
}