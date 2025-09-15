import { fileIo as fs, fileUri, picker, WriteOptions } from '@kit.CoreFileKit';
import { SLazyForEachList } from '../base/SLazyForEachUtil';
import { XBreakPoint } from '../base/XBreakPoint';
import { XContext } from "../base/XContext";
import { XVibration } from '../base/XVibration';
import { ScoreData, ScoreGroupData, ScoreInitData, __ScoreData__ } from "../models/ScoreData";
import { ScoreSandbox } from "../models/ScoreSandbox";
import { __Ability__ } from "../models/__Global__";
import { LengthMetrics, LengthUnit, SymbolGlyphModifier } from '@kit.ArkUI';
import { XAnimation } from '../base/XAnimation';
import { XRandom } from '../base/XRandom';
import { SbpIO } from '../base/SbpIO';
import { BusinessError } from '@kit.BasicServicesKit';

@ComponentV2
export struct ScoreHistory {
  @Local titleWidth: number = 400
  @Local minGroupHeightPercent: number = 0.5
  private DocumentSelectOptions = new picker.DocumentSelectOptions()
  private documentPicker = new picker.DocumentViewPicker()

  getGroupHeight(index: number, item: ScoreData) {
    // 获取当前组的获胜回合数
    const trophyCount = item.historyStarTrophyCount(index);
    // 获取所有组的获胜回合数数组
    const allTrophies = item.groups.data.map((_, i): number => item.historyStarTrophyCount(i));
    const maxTrophy = Math.max(...allTrophies); // 所有组中的最大获胜次数
    // 处理无获胜记录的情况
    if (maxTrophy === 0 || trophyCount === 0) {
      return `${this.minGroupHeightPercent * 100}%`;
    }
    // 获胜回合数最多的组占满高度
    if (trophyCount === maxTrophy) {
      return '100%';
    } else {
      const remainingHeight = 1 - this.minGroupHeightPercent;
      // 按获胜次数比例分配剩余高度
      const ratio = (trophyCount / maxTrophy) * remainingHeight;
      const heightPercent = this.minGroupHeightPercent + ratio;
      return `${Math.min(heightPercent * 100, 100)}%`;
    }
  }

  @Builder
  CustomTitle() {
    Column() {
      Text($r('app.string.history'))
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

  @Builder
  HistoryScoreboard(scoreData: ScoreData, index: number) {
    FlowItem() {
      this.ScoreHistoryContext(scoreData, index)
    }.width('100%')
    .bindContextMenu(this.ScoreBindContextMenu(scoreData, index), ResponseType.LongPress,
      {
        preview: MenuPreviewMode.IMAGE,
        previewAnimationOptions: {
          hoverScale: [1.0, 0.95]
        },
        borderRadius: 20,
        aboutToAppear: () => {
          XVibration.defaultVibration();
        }
      })
    .bindContextMenu(this.ScoreBindContextMenu(scoreData, index), ResponseType.RightClick)
    .clickEffect({ scale: 0.9, level: ClickEffectLevel.LIGHT })
  }

  build() {
    Navigation() {
      Row() {
        WaterFlow({ footer: (): void => this.WaterFlowFoot() }) {
          LazyForEach(__Ability__.lazyForEachScoreData, (item: ScoreData, index) => {
            this.HistoryScoreboard(item, index)
          }, (item: Object, index: number) => {
            return index + '__' + JSON.stringify(item)
          })
        }
        .padding({ left: 15, right: 15 })
        .width('100%')
        .rowsGap(10)
        .columnsGap(10)
        .columnsTemplate('1fr '.repeat(XBreakPoint.value({
          sm: 1,
          md: 2,
          lg: 2,
          xl: 3
        })))

        // .contentEndOffset(80)

      }.width('100%').height('100%').alignItems(VerticalAlign.Top)
    }
    .height('100%')
    .width('100%')
    .padding({ top: XContext.px2vp(__Ability__.topRectHeight) })
    .hideToolBar(true)
    .backgroundColor($r('app.color.home_background'))
    .title(this.CustomTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .mode(NavigationMode.Stack)
    .menus([
      {
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.arrowshape_down_to_line_fill')),
        value: $r('app.string.import'),
        action: async () => {
          this.DocumentSelectOptions.fileSuffixFilters = ['.sbp'];
          this.DocumentSelectOptions.maxSelectNumber = 9;
          try {
            XContext.getPromptAction().showToast({ message: $r('app.string.please_import_by_sbp') });
            if (!fs.accessSync(XContext.getFilesDir() + '/Project/')) {
              fs.mkdirSync(XContext.getFilesDir() + '/Project/');
            }
            const uris: string[] = await this.documentPicker.select(this.DocumentSelectOptions);
            if (uris.length === 0) {
              // 用户没有选择任何文件
              return;
            }
            for (const value of uris) {
              const path = fs.openSync(value).path;
              const uuid = XRandom.uuid_maker4();
              if (fs.accessSync(path)) {
                const success: boolean = await SbpIO.importSBP(path, XContext.getFilesDir() + '/Scores/' + uuid)
                if (success) {
                  if (fs.accessSync(XContext.getFilesDir() + '/Scores/' + uuid)) {
                    let historyData: ScoreInitData =
                      JSON.parse(fs.readTextSync(XContext.getFilesDir() + '/Scores/' + uuid + '/scoreInfo.json'));
                    historyData.uuid = uuid;
                    let filePath = XContext.getFilesDir() + '/Scores/' + uuid + '/scoreInfo.json';
                    let randomAccessFile =
                      fs.createRandomAccessFileSync(filePath,
                        fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
                    let writeOption: WriteOptions = {
                      encoding: 'utf-8'
                    };
                    randomAccessFile.writeSync(JSON.stringify(historyData), writeOption);
                    randomAccessFile.close();
                    XContext.getPromptAction().showToast({ message: $r('app.string.import_success') });
                  }
                }
              }
            }
            ScoreSandbox.saveToSandbox(); // 保证当前计分板置顶
            const initHistory = ScoreSandbox.readSandbox();
            let history: ScoreData[] = [];
            initHistory.forEach((item: ScoreInitData) => {
              history.push(new ScoreData(item));
            });
            __Ability__.lazyForEachScoreData.setData(history);
          } catch (error) {
            let err: BusinessError = error as BusinessError;
            //Log.add(`调用 documentPicker.select 失败，错误代码是 ${err.code}，错误信息是${err.message}`);
            XContext.getPromptAction().showToast({ message: $r('app.string.import_fail') });
          }
        }
      }
    ])
  }

  @Builder
  ScoreHistoryContext(scoreData: ScoreData, index: number) {
    Column() {
      Row() {
        Column() {
          Row() {
            Text(scoreData.title)
              .fontWeight('bold')
              .fontSize(21)
              .margin({ bottom: 5 })
              .textAlign(TextAlign.Start)
            if (fs.accessSync(XContext.getFilesDir() + '/Scores/' + scoreData.uuid + '/ARCHIVE')) {
              Column() {
                Text($r('app.string.archived'))
                  .fontColor($r('app.color.light'))
              }
              .borderRadius(12.5)
              .borderWidth(1)
              .borderColor($r('app.color.light'))
              .padding(5)
              .margin({ left: 5, bottom: 5 })
            }
          }
        }.width('50%').alignItems(HorizontalAlign.Start)

        Column() {
          Row() {
            Text(index === 0 ? $r('app.string.current') : ScoreSandbox.getSaveTime(scoreData.uuid))
              .fontSize(16)
              .margin({ bottom: 5 })
              .textAlign(TextAlign.End)
              .flexShrink(0)
            List() {
              ForEach(scoreData.winGroupIndex(), (value: number, index) => {
                ListItem() {
                  Circle({ width: 15, height: 15 })
                    .fill(scoreData.groups.data[value].bgColor)
                    .margin({ left: 5, bottom: 5 })
                }
              })
            }
            .flexShrink(1)
            .listDirection(Axis.Horizontal)
            .scrollBar(BarState.Off)
            .constraintSize({ maxWidth: 100 })
            .fadingEdge(true)
          }
        }.width('50%').alignItems(HorizontalAlign.End)
      }.width('100%')

      if (scoreData.groups.data.length < 4) {
        List() {
          ForEach(scoreData.groups.data, (group: ScoreGroupData, groupIndex) => {
            ListItem() {
              Column() {
                Row() {
                  Text(group.groupName)
                    .fontWeight('bold')
                    .fontSize(18)
                    .fontColor(Color.White)
                    .margin({ bottom: 5 })
                }

                List({ space: 5 }) {
                  ForEach(group.scores, (score: number, round) => {
                    ListItem() {
                      Stack() {
                        Text(score.toString())
                          .fontSize(15)
                          .fontColor(Color.White)
                          .fontWeight(scoreData.getMaxScoreGroupIndices(round).includes(groupIndex) ? 'bold' :
                            'regular')

                        Text() {
                          if (scoreData.getMaxScoreGroupIndices(round).includes(groupIndex)) {
                            SymbolSpan($r('sys.symbol.star_trophy'))
                              .fontColor([Color.White])
                          }
                        }
                        .fontSize(15)
                        .fontColor(Color.White)
                        .fontWeight(scoreData.getMaxScoreGroupIndices(round).includes(groupIndex) ? 'bold' :
                          'regular')
                        .width('100%')
                        .textAlign(TextAlign.Start)
                      }
                    }.width('100%')
                  })
                }.scrollBar(BarState.Off).width('100%')
                .constraintSize({ maxHeight: 100 })
                .fadingEdge(true)
              }.backgroundColor(group.bgColor)
              .borderRadius(12.5).padding(15)
            }
            .width(scoreData.groups.data.length === 2 ? '50%' :
              (scoreData.groups.data.length === 3 ? '33.33%' : '27%'))
            .padding({ right: 5, left: 5 })
          })
        }.listDirection(Axis.Horizontal).width('100%').scrollBar(BarState.Off)
        .fadingEdge(true)
      } else {
        List() {
          LazyForEach(new SLazyForEachList(scoreData.groups.data), (item: ScoreGroupData, groupIndex) => {
            ListItem() {
              Row() {
                Column() {
                  Column() {
                    Text(scoreData.historyStarTrophyCount(groupIndex).toString())
                      .fontSize(30)
                      .fontColor(Color.White)
                      .fontWeight('bold')
                      .width('100%')
                      .textAlign(TextAlign.Center)
                    List({ space: 5 }) {
                      ForEach(item.scores, (score: number, round) => {
                        ListItem() {
                          Stack() {
                            Text(score.toString())
                              .fontSize(15)
                              .fontColor(Color.White)
                              .fontWeight(scoreData.getMaxScoreGroupIndices(round).includes(groupIndex) ? 'bold' :
                                'regular')

                            Text() {
                              if (scoreData.getMaxScoreGroupIndices(round).includes(groupIndex)) {
                                SymbolSpan($r('sys.symbol.star_trophy'))
                                  .fontColor([Color.White])
                              }
                            }
                            .fontSize(15)
                            .fontColor(Color.White)
                            .fontWeight(scoreData.getMaxScoreGroupIndices(round).includes(groupIndex) ? 'bold' :
                              'regular')
                            .width('100%')
                            .textAlign(TextAlign.Start)
                          }
                        }.width('100%')
                      })
                    }.scrollBar(BarState.Off).width('100%')
                    .constraintSize({ maxHeight: 100 })
                    .fadingEdge(true)
                  }.alignItems(HorizontalAlign.Start)

                  Row() {
                    Text(item.groupName)
                      .fontWeight('bold')
                      .fontSize(18)
                      .fontColor(Color.White)
                      .margin({ bottom: 5 })
                  }
                }
                .backgroundColor(item.bgColor)
                .borderRadius(20)
                .padding(15)
                .justifyContent(FlexAlign.SpaceBetween)
                .height(this.getGroupHeight(groupIndex, scoreData))
              }
              .height('100%')
              .margin({ bottom: 15 })
              .alignItems(VerticalAlign.Bottom)
              .onSizeChange((oldValue, newValue) => {
                this.minGroupHeightPercent = 150 / (newValue.height as number);
              })
            }.padding({ left: 7.5, right: 7.5 }).height(300).width('30%')
          })
        }.listDirection(Axis.Horizontal) //.padding({ bottom: 20 })
        .scrollBar(BarState.Off).fadingEdge(true)
      }
    }.backgroundColor($r('app.color.card_background')).width('100%')
    .borderRadius(20).padding(15) //.constraintSize({maxHeight:400})
  }

  @Builder
  ScoreBindContext(scoreData: ScoreData, index: number) {
    Column() {
      this.ScoreHistoryContext(scoreData, index)
    }.height(200).width(400)
  }

  @Builder
  ScoreBindContextMenu(scoreBoard: ScoreData, index: number) {
    Menu() {
      if (index !== 0 && !fs.accessSync(XContext.getFilesDir() + '/Scores/' + scoreBoard.uuid + '/ARCHIVE')) {
        MenuItem({
          symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.plus')),
          content: $r('app.string.continue_scoreboard')
        })
          .onClick(() => {
            ScoreSandbox.saveToSandbox();
            __ScoreData__.data = scoreBoard;
            __Ability__.currentHomeIndex = 0;
          })
        MenuItem({
          symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.plus_square_on_square')),
          content: $r('app.string.copy_scoreboard')
        })
          .onClick(() => {
            scoreBoard.uuid = XRandom.uuid_maker4();
            ScoreSandbox.saveToSandboxByScoreData(scoreBoard);
            ScoreSandbox.saveToSandbox();
            const initHistory = ScoreSandbox.readSandbox();
            let history: ScoreData[] = [];
            initHistory.forEach((item: ScoreInitData) => {
              history.push(new ScoreData(item));
            });
            __Ability__.lazyForEachScoreData.setData(history);
          })
        // MenuItem({
        //   symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.archivebox')),
        //   content: $r('app.string.archive')
        // })
        //   .onClick(() => {
        //     XContext.getPromptAction().showDialog({
        //       title: $r('app.string.archive'),
        //       message: $r('app.string.archive_des'),
        //       buttons: [
        //         {
        //           text: $r('app.string.cancel'),
        //           color: $r('app.color.font_3rd')
        //         },
        //         {
        //           text: $r('app.string.confirm'),
        //           color: $r('app.color.light')
        //         }
        //       ]
        //     }).then((value) => {
        //       if (value.index === 1) {
        //         ScoreSandbox.saveToSandboxByScoreData(scoreBoard, true);
        //         XContext.getPromptAction().showToast({ message: $r('app.string.archive_ok') });
        //         ScoreSandbox.saveToSandbox();
        //         const initHistory = ScoreSandbox.readSandbox();
        //         let history: ScoreData[] = [];
        //         initHistory.forEach((item: ScoreInitData) => {
        //           history.push(new ScoreData(item));
        //         });
        //         __Ability__.lazyForEachData.setData(history);
        //       }
        //     })
        //   })
      }
      if (index !== 0) {
        MenuItem({
          symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.trash')),
          content: $r('app.string.delete')
        })
          .onClick(() => {
            XContext.getPromptAction().showDialog({
              title: $r('app.string.delete'),
              message: $r('app.string.delete_des'),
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
            })
              .then((value) => {
                if (value.index === 1) {
                  fs.rmdirSync(XContext.getFilesDir() + '/Scores/' + scoreBoard.uuid);
                  __Ability__.lazyForEachScoreData.delData1(index);
                  XContext.getPromptAction().showToast({ message: $r('app.string.delete_1_scoreboard') });
                }
              })
          })
      }
      MenuItem({
        symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.doc_text_badge_arrow_right')),
        content: $r('app.string.export')
      })
        .onClick(() => {
          SbpIO.exportSBP(XContext.getFilesDir() + '/Scores/' + scoreBoard.uuid,
            XContext.getCacheDir() + '/' + scoreBoard.title + '.zip');
          setTimeout(() => {
            fs.renameSync(XContext.getCacheDir() + '/' + scoreBoard.title + '.zip',
              XContext.getCacheDir() + '/' + scoreBoard.title + '.sbp')
            SbpIO.shareSBP(XContext.getCacheDir() + '/' + scoreBoard.title + '.sbp');
          }, 50);
        })
    }
    .menuItemDivider({
      strokeWidth: new LengthMetrics(0.5, LengthUnit.VP),
      color: '#ffd6d4d4',
      startMargin: new LengthMetrics(40, LengthUnit.VP)
    })
    .width(160)
  }

  @Builder
  WaterFlowFoot() {
    Column() {
      Text($r('app.string.is_bottom'))
        .fontColor($r('app.color.font_2nd'))
        .fontSize('12vp')
        .height('20vp')
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 10 })
      Blank('150')
    }
  }
}