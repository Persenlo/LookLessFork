import { XBreakPoint } from "../base/XBreakPoint"
import { XRelativeAlignRules } from "../base/XRelativeAlignRules"
import { XVibration } from "../base/XVibration";
import { ScoreGroupData, __ScoreData__ } from "../models/ScoreData"
import { ScoreSandbox } from "../models/ScoreSandbox"
import { promptAction, SymbolGlyphModifier } from "@kit.ArkUI";
import { XContext } from "../base/XContext";
import { __Ability__ } from "../models/__Global__";
import { fileIo as fs, WriteOptions } from '@kit.CoreFileKit';
import { SettingSheet } from "./Setting";
import XPreferencesUtil, { deviceType } from "../base/XPreferencesUtil";
import { AbilityConstant } from "@kit.AbilityKit";
import { XCrash } from "../base/XCrash";
import { XCrashPanelBuilder } from "../components/base/XCrashPanel";
import { GetFile } from "../base/GetFile";

@ComponentV2
export struct Scoreboards {
  @Local titleWidth: number = 400
  @Local showSettingSheet: boolean = false
  @Local minGroupWidthPercent: number = 0.5
  @Local minGroupHeightPercent: number = 0.5

  aboutToAppear(): void {
    if (__Ability__.continueScoreData !== '') {
      // __ScoreData__.data.title = JSON.stringify(this.d_object['json'])
      // promptAction.showToast({ message: JSON.stringify(this.d_object['json']) })
      __ScoreData__.reset(JSON.parse(__Ability__.continueScoreData));
    } else if (fs.accessSync(this.getUIContext().getHostContext()?.filesDir + '/Scores')) {
      let scoreSandbox = ScoreSandbox.readSandbox();
      if (scoreSandbox.length > 0) {
        __ScoreData__.reset(scoreSandbox[0]);
      }
    }
    XContext.getAbilityContext().setMissionContinueState(AbilityConstant.ContinueState.ACTIVE, (result) => {
      console.info(`setMissionContinueState: ${JSON.stringify(result)}`);
    });
    if (fs.accessSync(this.getUIContext().getHostContext()?.filesDir + '/NamedForm/')) {
      const fileList =
        fs.listFileSync(XContext.getFilesDir() + '/NamedForm', { recursion: true, filter: { suffix: ['.csv'] } });
      fileList.sort((a: string, b: string) => {
        return fs.statSync(XContext.getFilesDir() + '/NamedForm' + b).mtime -
        fs.statSync(XContext.getFilesDir() + '/NamedForm' + a).mtime;
      })
      // __NamedForm__.title = GetFile.getFileName(fileList[0]);
      // NamedFormCsvIO.readCsvFirstColumn(this.getUIContext().getHostContext()?.filesDir + '/NamedForm', fileList[0]);
      // //XContext.toast(__NamedForm__.persons.length.toString())
      // __Ability__.lazyForEachNamedData.setData(__NamedForm__.persons);
    }
  }

  archive() {
    XContext.getPromptAction().showDialog({
      title: $r('app.string.archive'),
      message: $r('app.string.archive_des'),
      buttons: [
        {
          text: $r('app.string.cancel'),
          color: $r('app.color.font_3rd')
        },
        {
          text: $r('app.string.confirm'),
          color: $r('app.color.light')
        }
      ]
    }).then((value) => {
      if (value.index === 1) {
        ScoreSandbox.saveToSandbox(true);
        __ScoreData__.reset();
        XContext.getPromptAction().showToast({ message: $r('app.string.archive_ok') });
      }
    })
  }

  @Builder
  CustomTitle() {
    Column() {
      Scroll() {
        Row() {
          // if (this.currentIndex === 0) {
          TextInput({ text: __ScoreData__.data.title })
            .onChange((value) => {
              __ScoreData__.data.title = value;
            })
            .width(200)
            // .height(50)
            .padding({ left: 15 })
            .margin({ left: 15, top: 7 })
            .fontSize(21)
            .fontWeight('bold')
          if (XBreakPoint.biggerThanSm()) {
            Row() {
              Row() {
                Button($r('app.string.archive'))
                  .width('100%')
                  .backgroundColor($r('app.color.light'))
                  .type(ButtonType.Normal)
                  .borderRadius(20)
                  .height('100%')
                  .onClick(() => {
                    this.archive();
                  })
              }.padding({ right: 7.5 }).width(180).height('100%')

              Row() {
                Button($r('app.string.next_turn'))
                  .width('100%')
                  .backgroundColor($r('app.color.start_window_background'))
                  .fontColor($r('app.color.font_3rd'))
                  .type(ButtonType.Normal)
                  .borderRadius(20)
                  .onClick(() => {
                    __ScoreData__.data.nextTurn();
                  })
                  .height('100%')
              }.padding({ left: 7.5 }).width(180)
              .height('100%')
            }.margin({ left: 15, top: 5 })
            .height(42)

            //.geometryTransition('twoButtons')
          }
        }
      }
      .width(this.titleWidth)
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar((BarState.Off))
      .fadingEdge(true)
      .align(Alignment.Start)
    }.width('100%')
    .onSizeChange((oldValue, newValue) => {
      this.titleWidth = newValue.width as number - 150;
    })
    .alignItems(HorizontalAlign.Start)
    .bindSheet(XCrash.haveCrashed(), XCrashPanelBuilder(), XCrash.sheetOptions)
  }

  aboutToDisappear(): void {
    ScoreSandbox.saveToSandbox();
  }

  getGroupWidth(index: number) {
    if (!__ScoreData__.data.groups.data[index]) {
      return `${this.minGroupHeightPercent * 100}%`;
    }
    const currentRoundIndex = __ScoreData__.data.groups.data[0].scores.length - 1;
    const score = __ScoreData__.data.groups.data[index].scores[currentRoundIndex];
    const allScores = __ScoreData__.data.groups.data.map(g => g.scores[currentRoundIndex]);
    const maxScore = Math.max(...allScores); // 获取当前回合最大值
    const sum = allScores.reduce((a, b) => a + b, 0);
    // 处理零分或无数据情况
    if (sum === 0 || score === 0) {
      return `${this.minGroupWidthPercent * 100}%`;
    }
    // 最大组占满宽度，其他组按相对于最大值的比例分配
    if (score === maxScore) {
      return '100%';
    } else {
      const remainingWidth = 1 - this.minGroupWidthPercent;
      // 使用最大值而非总和作为比例基准
      const ratio = (score / maxScore) * remainingWidth;
      const widthPercent = this.minGroupWidthPercent + ratio;
      return `${Math.min(widthPercent * 100, 100)}%`;
    }
  }

  getGroupHeight(index: number) {
    if (!__ScoreData__.data.groups.data[index]) {
      return `${this.minGroupHeightPercent * 100}%`;
    }
    const currentRoundIndex = __ScoreData__.data.groups.data[0].scores.length - 1;
    const score = __ScoreData__.data.groups.data[index].scores[currentRoundIndex];
    const allScores = __ScoreData__.data.groups.data.map(g => g.scores[currentRoundIndex]);
    const maxScore = Math.max(...allScores); // 获取当前回合最大值
    const sum = allScores.reduce((a, b) => a + b, 0);
    // 处理零分或无数据情况
    if (sum === 0 || score === 0) {
      return `${this.minGroupHeightPercent * 100}%`;
    }
    // 最大组占满宽度，其他组按相对于最大值的比例分配
    if (score === maxScore) {
      return '100%';
    } else {
      const remainingWidth = 1 - this.minGroupHeightPercent;
      // 使用最大值而非总和作为比例基准
      const ratio = (score / maxScore) * remainingWidth;
      const widthPercent = this.minGroupHeightPercent + ratio;
      return `${Math.min(widthPercent * 100, 100)}%`;
    }
  }

  build() {
    Navigation() {
      Scroll() {
        if (!__Ability__.isResetting) {
          Column() {
            if (__ScoreData__.data.groups.size <= 3) {
              Column() {
                Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.Start, wrap: FlexWrap.Wrap }) {
                  ForEach(__ScoreData__.data.groups.data, (item: ScoreGroupData, index) => {
                    Column() {
                      RelativeContainer() {
                        Column() {
                          TextInput({ text: __ScoreData__.data.groups.data[index].groupName })
                            .onChange((value) => {
                              __ScoreData__.data.groups.data[index].groupName = value;
                            })
                            .width(200)
                            .height(50)
                            .padding({ left: 15 })
                            .fontColor(Color.White)
                            .margin({ bottom: 15 })
                            .fontSize(21)
                            .fontWeight('bold')
                          Text(__ScoreData__.data.groups.data[index].scores[__ScoreData__.data.groups.data[index].scores.length-
                            1].toString())
                            .fontSize(XBreakPoint.value({ sm: 60, md: 80, lg: 150 }))
                            .fontColor(Color.White)
                            .fontWeight('bold')
                          if (__ScoreData__.data.groups.data[0].scores.length > 1 &&
                            __ScoreData__.data.historyStarTrophyCount(index) !== 0) {
                            Text() {
                              SymbolSpan($r('sys.symbol.star_trophy'))
                                .fontSize(40)
                                .fontColor([Color.White])
                                .fontWeight('bold')
                              Span('×').margin(5)
                              Span(__ScoreData__.data.historyStarTrophyCount(index).toString())
                            }
                            .alignRules(XRelativeAlignRules.topEnd())
                            .margin({ top: 15 })
                            .fontSize(40)
                            .fontColor(Color.White)
                            .fontWeight('bold')
                          }
                        }.alignItems(HorizontalAlign.Start)
                        .alignRules(XRelativeAlignRules.topStart()).margin(15)

                        if (__ScoreData__.data.getMaxScoreGroupIndices().includes(index)) {
                          Text() {
                            SymbolSpan($r('sys.symbol.face_laughing'))
                              .fontSize(40)
                              .fontColor([Color.White])
                              .fontWeight('bold')
                          }.alignRules(XRelativeAlignRules.topEnd()).margin(15)
                        } else if (__ScoreData__.data.getMinScoreGroupIndices().includes(index)) {
                          Text() {
                            SymbolSpan($r('sys.symbol.face_sading'))
                              .fontSize(40)
                              .fontColor([Color.White])
                              .fontWeight('bold')
                          }.alignRules(XRelativeAlignRules.topEnd()).margin(15)
                        }

                        Row() {
                          Button({ type: ButtonType.Circle }) {
                            Text() {
                              SymbolSpan($r('sys.symbol.minus'))
                                .fontSize(30)
                                .fontColor([Color.White])
                                .fontWeight('bold')
                            }
                          }
                          .onClick(() => {
                            __ScoreData__.dec(item, index);
                          })
                          .width(50)
                          .height(50)
                          .backgroundColor(item.fgColor)
                          .margin({ right: 10 })

                          Button({ type: ButtonType.Circle }) {
                            Text() {
                              SymbolSpan($r('sys.symbol.plus')).fontSize(40).fontColor([Color.White]).fontWeight('bold')
                            }
                          }
                          .onClick(() => {
                            __ScoreData__.inc(item, index);
                          })
                          .width(80)
                          .height(80)
                          .backgroundColor(__ScoreData__.data.groups.data[index].fgColor)
                        }
                        .opacity(0.8)
                        .alignRules(XRelativeAlignRules.bottomEnd())
                        .margin(15)
                        .alignItems(VerticalAlign.Bottom)
                      }
                      .backgroundColor(__ScoreData__.data.groups.data[index].bgColor)
                      //.transition(XAnimation.scale)
                      .width('100%')
                      .height('100%')
                      .borderRadius(20)
                    }
                    .clip(true)
                    .width(XBreakPoint.sm() ? '100%' : (__ScoreData__.data.groups.size === 2 ? '50%' : '33.33%'))
                    .height(XBreakPoint.sm() ?
                      (XBreakPoint.isXM ? 250 : (__ScoreData__.data.groups.size === 2 ? '50%' : '33.33%')) : '100%')
                    .padding(XBreakPoint.sm() ? { bottom: 15 } :
                      { right: index === __ScoreData__.data.groups.data.length - 1 ? 0 : 15 })
                  })
                }
              }.height(XBreakPoint.isXM ? 'auto' : '90%')

              if (XBreakPoint.sm()) {
                Row() {
                  Row() {
                    Button($r('app.string.archive'))
                      .width('100%')
                      .backgroundColor($r('app.color.light'))
                      .type(ButtonType.Normal)
                      .borderRadius(20)
                      .onClick(() => {
                        this.archive();
                      })
                  }.padding({ right: 7.5 }).width('50%')

                  Row() {
                    Button($r('app.string.next_turn'))
                      .width('100%')
                      .backgroundColor($r('app.color.start_window_background'))
                      .fontColor($r('app.color.font_3rd'))
                      .type(ButtonType.Normal)
                      .borderRadius(20)
                      .onClick(() => {
                        __ScoreData__.data.nextTurn();
                      })
                  }.padding({ left: 7.5 }).width('50%')
                }
                .margin({ bottom: 15 })
              }
            } else {
              if (XBreakPoint.sm()) {
                Row() {
                  Row() {
                    Button($r('app.string.archive'))
                      .width('100%')
                      .backgroundColor($r('app.color.light'))
                      .type(ButtonType.Normal)
                      .borderRadius(20)
                      .onClick(() => {
                        this.archive();
                      })
                  }.padding({ right: 7.5 }).width('50%')

                  Row() {
                    Button($r('app.string.next_turn'))
                      .width('100%')
                      .backgroundColor($r('app.color.start_window_background'))
                      .fontColor($r('app.color.font_3rd'))
                      .type(ButtonType.Normal)
                      .borderRadius(20)
                      .onClick(() => {
                        __ScoreData__.data.nextTurn();
                      })
                  }.padding({ left: 7.5 }).width('50%')
                }
                .margin({ bottom: 15 })

                List() {
                  LazyForEach(__Ability__.lazyGroupData, (item: ScoreGroupData, index) => {
                    ListItem() {
                      Column() {
                        Row() {
                          Column() {
                            Text(__ScoreData__.data.groups.data[index].scores[__ScoreData__.data.groups.data[index].scores.length-
                              1].toString())
                              .fontSize(50)
                              .fontColor(Color.White)
                              .fontWeight('bold')
                            if (__ScoreData__.data.groups.data[0].scores.length > 1 &&
                              __ScoreData__.data.historyStarTrophyCount(index) !== 0) {
                              Text() {
                                SymbolSpan($r('sys.symbol.star_trophy'))
                                  .fontSize(20)
                                  .fontColor([Color.White])
                                  .fontWeight('bold')
                                Span('×').margin(5)
                                Span(__ScoreData__.data.historyStarTrophyCount(index).toString())
                              }
                              .alignRules(XRelativeAlignRules.topEnd())
                              .margin({ top: 15 })
                              .fontSize(20)
                              .fontColor(Color.White)
                              .fontWeight('bold')
                            }
                          }.alignItems(HorizontalAlign.Start)

                          Column() {
                            TextInput({ text: __ScoreData__.data.groups.data[index].groupName })
                              .onChange((value) => {
                                __ScoreData__.data.groups.data[index].groupName = value;
                              })
                              .width(100)
                              .height(50)
                              .padding({ left: 15 })
                              .fontColor(Color.White)
                              .margin({ bottom: 15 })
                              .fontSize(21)
                              .fontWeight('bold')
                            Row() {
                              Button({ type: ButtonType.Circle }) {
                                Text() {
                                  SymbolSpan($r('sys.symbol.minus'))
                                    .fontSize(20)
                                    .fontColor([Color.White])
                                    .fontWeight('bold')
                                }
                              }
                              .onClick(() => {
                                __ScoreData__.dec(item, index);
                              })
                              .width(40)
                              .height(40)
                              .backgroundColor(item.fgColor)
                              .margin({ right: 10 })

                              Button({ type: ButtonType.Circle }) {
                                Text() {
                                  SymbolSpan($r('sys.symbol.plus'))
                                    .fontSize(30)
                                    .fontColor([Color.White])
                                    .fontWeight('bold')
                                }
                              }
                              .onClick(() => {
                                __ScoreData__.inc(item, index);
                              })
                              .width(50)
                              .height(50)
                              .backgroundColor(__ScoreData__.data.groups.data[index].fgColor)
                            }
                            .opacity(0.8)
                            .alignItems(VerticalAlign.Top)
                          }.alignItems(HorizontalAlign.End)
                        }
                        .backgroundColor(item.bgColor)
                        .borderRadius(20)
                        .padding(15)
                        .justifyContent(FlexAlign.SpaceBetween)
                        .width(this.getGroupWidth(index))
                      }
                      .width('100%')
                      .margin({ bottom: 15 })
                      .alignItems(HorizontalAlign.End)

                      .onSizeChange((oldValue, newValue) => {
                        this.minGroupWidthPercent = 200 / (newValue.width as number);
                      })
                    }
                  })
                }
              } else {
                List() {
                  LazyForEach(__Ability__.lazyGroupData, (item: ScoreGroupData, index) => {
                    ListItem() {
                      Row() {
                        Column() {
                          Column() {
                            Text(__ScoreData__.data.groups.data[index]?.scores[__ScoreData__.data.groups.data[index].scores.length-
                              1].toString())
                              .fontSize(50)
                              .fontColor(Color.White)
                              .fontWeight('bold')
                            if (__ScoreData__.data.groups.data[0].scores.length > 1 &&
                              __ScoreData__.data.historyStarTrophyCount(index) !== 0) {
                              Text() {
                                SymbolSpan($r('sys.symbol.star_trophy'))
                                  .fontSize(20)
                                  .fontColor([Color.White])
                                  .fontWeight('bold')
                                Span('×').margin(5)
                                Span(__ScoreData__.data.historyStarTrophyCount(index).toString())
                              }
                              .alignRules(XRelativeAlignRules.topEnd())
                              .margin({ top: 15 })
                              .fontSize(20)
                              .fontColor(Color.White)
                              .fontWeight('bold')
                            }
                          }.alignItems(HorizontalAlign.Start)

                          Column() {
                            TextInput({ text: __ScoreData__.data.groups.data[index]?.groupName })
                              .onChange((value) => {
                                __ScoreData__.data.groups.data[index].groupName = value;
                              })
                              .width(100)
                              .height(50)
                              .padding({ left: 15 })
                              .fontColor(Color.White)
                              .margin({ bottom: 15 })
                              .fontSize(21)
                              .fontWeight('bold')
                            Row() {
                              Button({ type: ButtonType.Circle }) {
                                Text() {
                                  SymbolSpan($r('sys.symbol.minus'))
                                    .fontSize(20)
                                    .fontColor([Color.White])
                                    .fontWeight('bold')
                                }
                              }
                              .onClick(() => {
                                __ScoreData__.dec(item, index);
                              })
                              .width(40)
                              .height(40)
                              .backgroundColor(item.fgColor)
                              .margin({ right: 10 })

                              Button({ type: ButtonType.Circle }) {
                                Text() {
                                  SymbolSpan($r('sys.symbol.plus'))
                                    .fontSize(30)
                                    .fontColor([Color.White])
                                    .fontWeight('bold')
                                }
                              }
                              .onClick(() => {
                                __ScoreData__.inc(item, index);
                              })
                              .width(50)
                              .height(50)
                              .backgroundColor(__ScoreData__.data.groups.data[index]?.fgColor)
                            }
                            .opacity(0.8)
                            .alignItems(VerticalAlign.Top)
                          }.alignItems(HorizontalAlign.End)
                        }
                        .backgroundColor(item.bgColor)
                        .borderRadius(20)
                        .padding(15)
                        .justifyContent(FlexAlign.SpaceBetween)
                        .height(this.getGroupHeight(index))
                      }
                      .height('100%')
                      .margin({ bottom: 15 })
                      .alignItems(VerticalAlign.Bottom)
                      .onSizeChange((oldValue, newValue) => {
                        this.minGroupHeightPercent = 250 / (newValue.height as number);
                      })
                    }.padding({ left: 7.5, right: 7.5 })
                  })
                }.listDirection(Axis.Horizontal).height('90%') //.padding({ bottom: 20 })
                .scrollBar(BarState.Off)
              }
            }

            Text() {
              Span($r('app.string.currentTurn'))
              Span(__ScoreData__.data.groups.data[0].scores.length.toString())
            }.width('100%').textAlign(XBreakPoint.sm() ? TextAlign.Center : TextAlign.Start)
            .margin({ top: XBreakPoint.sm() ? 0 : 5 })

            Blank(100)
          }
        }
      }.padding({ left: 15, right: 15 })
    }
    .height('100%')
    .width('100%')
    .padding({ top: XContext.px2vp(__Ability__.topRectHeight) })
    .hideToolBar(true)
    .backgroundColor($r('app.color.home_background'))
    .menus([
      {
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.arrow_2_circlepath')), value: $r('app.string.reset'),
        action: () => {
          let hasScoreChange = false;
          for (const group of __ScoreData__.data.groups.data) {
            // 条件1：存在多轮次分数记录
            const hasMultipleRounds = group.scores.length > 1;
            // 条件2：当前分数不等于初始分数
            const currentScore = group.scores[group.scores.length - 1];
            const scoreChanged = currentScore !== __ScoreData__.data.initialScore;
            if (hasMultipleRounds || scoreChanged) {
              hasScoreChange = true;
              break;
            }
          }
          //XContext.getPromptAction().showToast({ message: __ScoreData__.data.groups.data[0].scores[0].toString() })
          if (hasScoreChange) {
            XContext.getPromptAction().showDialog({
              title: $r('app.string.reset'),
              message: $r('app.string.reset_des'),
              buttons: [
                {
                  text: $r('app.string.cancel'),
                  color: $r('app.color.font_3rd')
                },
                {
                  text: $r('app.string.confirm'),
                  color: $r('app.color.font_3rd')
                },
                {
                  text: $r('app.string.confirm_and_save'),
                  color: $r('app.color.light')
                }
              ]
            }).then((value) => {
              if (value.index === 2) {
                ScoreSandbox.saveToSandbox();
                __ScoreData__.reset();
                XContext.getPromptAction().showToast({ message: $r('app.string.reset_ok') });
              }
              if (value.index === 1) {
                ScoreSandbox.saveToSandbox();
                __ScoreData__.clear();
                XContext.getPromptAction().showToast({ message: $r('app.string.reset_ok') });
              }
            })
          } else {
            __ScoreData__.clear();
            XContext.getPromptAction().showToast({ message: $r('app.string.reset_ok') });
          }
        }
      },
      {
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.gearshape')), value: $r('app.string.rule_setting'),
        action: () => {
          this.showSettingSheet = true;
        }
      }
    ])
    .title(this.CustomTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .mode(NavigationMode.Stack)
    .bindSheet($$this.showSettingSheet, SettingSheet(), {
      detents: [SheetSize.LARGE],
      title: { title: $r('app.string.setting') },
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
}