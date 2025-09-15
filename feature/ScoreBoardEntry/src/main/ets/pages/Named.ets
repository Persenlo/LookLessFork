// import { __ScoreData__ } from "../models/ScoreData"
// import { XContext } from "../base/XContext";
// import { __Ability__, __Setting__ } from "../models/__Global__";
// import { XBreakPoint } from "../base/XBreakPoint";
// import { LengthMetrics, LengthUnit, SymbolGlyphModifier } from "@kit.ArkUI";
// import { NamedPerson, __NamedForm__ } from "../models/NamedForm";
// import { XVibration } from "../base/XVibration";
// import { fileUri, picker } from "@kit.CoreFileKit";
// import { BusinessError } from "@kit.BasicServicesKit";
// import { NamedFormCsvIO } from "../models/NamedFormCsvIO";
// import { GetFile } from "../base/GetFile";
// import { fileIo as fs, WriteOptions } from '@kit.CoreFileKit';
// import { XRandom } from "../base/XRandom";
// import { XAnimation } from "../base/XAnimation";
// import { EmptyBuilder } from "../components/base/XEmptyComponent";
//
// @Builder
// export function NamedBuilder() {
//   Named()
// }
//
// @ComponentV2
// export struct Named {
//   @Local titleWidth: number = 400
//   pathStack: NavPathStack = new NavPathStack()
//   openNewNamedTableSheet: boolean = false
//   @Local multipleChoiceIndexes: number[] = []
//   @Local inMultipleChoiceMode: boolean = false
//   scroller: Scroller = new Scroller()
//
//   @Builder
//   CustomTitle() {
//     Column() {
//       Scroll() {
//         Row() {
//           // if (this.currentIndex === 0) {
//           TextInput({ text: __NamedForm__.title })
//             .onChange((value) => {
//               __NamedForm__.title = value;
//             })
//             .width(200)
//             // .height(50)
//             .padding({ left: 15 })
//             .margin({ left: 15, top: 7 })
//             .fontSize(21)
//             .fontWeight('bold')
//         }
//       }
//       .width(this.titleWidth)
//       .scrollable(ScrollDirection.Horizontal)
//       .scrollBar((BarState.Off))
//       .fadingEdge(true)
//       .align(Alignment.Start)
//     }.width('100%')
//     .onSizeChange((oldValue, newValue) => {
//       this.titleWidth = newValue.width as number - 150;
//     })
//     .alignItems(HorizontalAlign.Start)
//   }
//
//   build() {
//     Navigation(this.pathStack) {
//       Scroll(this.scroller) {
//         if (__NamedForm__.personCount === 0) {
//           Column() {
//             EmptyBuilder()
//           }
//           .transition(XAnimation.get('bottom'))
//           .height('100%')
//           .padding({ bottom: 100 })
//           .justifyContent(FlexAlign.Center)
//         } else {
//           Grid() {
//             LazyForEach(__Ability__.lazyForEachNamedData, (item: NamedPerson, index) => {
//               GridItem() {
//                 Stack({ alignContent: Alignment.BottomEnd }) {
//                   Row() {
//                     Row() {
//                       Text((index + 1).toString()).fontWeight('bold').fontSize(18).margin({ right: 10 })
//                       TextInput({ text: item.name })
//                         .onChange((value) => {
//                           __NamedForm__.persons[index].name = value;
//                         })
//                         .width(200)
//                         .borderRadius(12.5)
//                     }
//
//                     Button({ type: ButtonType.Normal }) {
//                       Text() {
//                         if (__NamedForm__.persons[index].arrive) {
//                           SymbolSpan($r('sys.symbol.checkmark'))
//                             .fontColor([$r('app.color.start_window_background')])
//                         } else {
//                           Span('到')
//                             .fontColor($r('app.color.start_window_background'))
//                         }
//                       }.fontSize(18).fontWeight('bold')
//                     }
//                     .width(40)
//                     .height(40)
//                     .borderRadius(12.5)
//                     .backgroundColor(__NamedForm__.persons[index].arrive ? '#ff1bca46' : $r('app.color.light'))
//                     .onClick(() => {
//                       __NamedForm__.persons[index].setArrive();
//                       XVibration.defaultVibration();
//                     })
//                   }
//                   .backgroundColor($r('app.color.card_background'))
//                   .borderRadius(20)
//                   .padding(15)
//                   .width('100%')
//                   .justifyContent(FlexAlign.SpaceBetween)
//                   .bindContextMenu(this.NamedPersonMenu(item, index), ResponseType.LongPress,
//                     {
//                       preview: MenuPreviewMode.IMAGE,
//                       previewAnimationOptions: {
//                         hoverScale: [1.0, 0.95]
//                       },
//                       borderRadius: 20,
//                       aboutToAppear: () => {
//                         XVibration.defaultVibration();
//                       }
//                     })
//                   .bindContextMenu(this.NamedPersonMenu(item, index), ResponseType.RightClick)
//                   .clickEffect({ scale: 0.9, level: ClickEffectLevel.LIGHT })
//
//                   if (this.inMultipleChoiceMode) {
//                     Column() {
//
//                     }
//                     .width('100%')
//                     .height(LayoutPolicy.matchParent)
//                     .backgroundColor($r('app.color.blur'))
//                     .borderRadius(20)
//                     .borderColor(Color.Gray)
//                     .borderWidth(1)
//
//                     // .onTouch((event) => {
//                     //   if (event.type === TouchType.Up) {
//                     //     if (this.multipleChoiceIndexes.includes(index)) {
//                     //       this.multipleChoiceIndexes.splice(this.multipleChoiceIndexes.indexOf(index), 1);
//                     //     } else {
//                     //       this.multipleChoiceIndexes.push(index);
//                     //     }
//                     //   }
//                     // })
//
//                     Checkbox({
//                       name: 'namedPersonCheckbox' + index, group: 'namedPersonCheckboxGroup'
//                     })
//                       .shape(CheckBoxShape.CIRCLE)
//                       .selectedColor($r('app.color.light'))
//                       .select(this.multipleChoiceIndexes.includes(index))
//                       .onChange((value: boolean) => {
//                         if (this.multipleChoiceIndexes.includes(index)) {
//                           this.multipleChoiceIndexes.splice(this.multipleChoiceIndexes.indexOf(index), 1);
//                         } else {
//                           this.multipleChoiceIndexes.push(index);
//                         }
//                       })
//                       .width(20)
//                       .height(20)
//                       .margin(7.5)
//                   }
//                 }
//                 .width('100%')
//                 .geometryTransition('namedPerson' + index)
//                 .offset({ y: item.UIOffset })
//                 .scale({ x: item.UIScale, y: item.UIScale })
//                 .opacity(item.UIOpacity)
//                 .onAppear(() => {
//                   setTimeout(() => {
//                     item.UIScale = 1;
//                     item.UIOffset = 0;
//                     item.UIOpacity = 1;
//                   }, 100);
//                 })
//                 .animation(XAnimation.springMotion)
//               }.height('auto')
//             })
//           }
//           .height('auto')
//           .width('100%')
//           .columnsTemplate('1fr '.repeat(XBreakPoint.value({ sm: 1, md: 2, lg: 4 })))
//           .columnsGap(10)
//           .rowsGap(10)
//           .padding({ left: 15, right: 15 })
//           .margin({ bottom: XBreakPoint.sm() ? 100 : 15 })
//         }
//       }
//     }
//     .height('100%')
//     .width('100%')
//     .padding({ top: XContext.px2vp(__Ability__.topRectHeight) })
//     .hideToolBar(true)
//     .backgroundColor($r('app.color.home_background'))
//     .title(this.CustomTitle())
//     .titleMode(NavigationTitleMode.Mini)
//     .hideBackButton(true)
//     .mode(NavigationMode.Stack)
//     .menus(this.getPageMenu(this.inMultipleChoiceMode))
//   }
//
//   getPageMenu(inMultipleChoiceMode: boolean): NavigationMenuItem[] {
//     if (inMultipleChoiceMode) {
//       return [
//         {
//           symbolIcon: new SymbolGlyphModifier($r('sys.symbol.xmark')), value: $r('app.string.cancel'),
//           action: () => {
//             XAnimation.run(() => {
//               this.inMultipleChoiceMode = false;
//               this.multipleChoiceIndexes = [];
//             });
//           }
//         },
//         {
//           symbolIcon: new SymbolGlyphModifier($r('sys.symbol.trash')), value: $r('app.string.delete'),
//           action: () => {
//             XContext.getPromptAction().showDialog({
//               title: $r('app.string.delete'),
//               message: $r('app.string.delete_selected_person_des'),
//               buttons: [
//                 {
//                   text: $r('app.string.cancel'),
//                   color: $r('app.color.font_3rd')
//                 },
//                 {
//                   text: $r('app.string.confirm'),
//                   color: $r('app.color.light')
//                 }
//               ]
//             })
//               .then((value) => {
//                 if (value.index === 1) {
//                   __NamedForm__.delete(this.multipleChoiceIndexes);
//                   XAnimation.run(() => {
//                     this.inMultipleChoiceMode = false;
//                     this.multipleChoiceIndexes = [];
//                   });
//                 }
//               })
//           }
//         }
//       ]
//     }
//     let normalMenu: NavigationMenuItem[] = [
//       {
//         symbolIcon: new SymbolGlyphModifier($r('sys.symbol.plus')), value: $r('app.string.add_person'),
//         action: () => {
//           __NamedForm__.add();
//           __Ability__.lazyForEachNamedData.setData(__NamedForm__.persons);
//           XAnimation.run(() => {
//             this.scroller.scrollTo({ xOffset: 0, yOffset: Number.MAX_SAFE_INTEGER });
//           });
//         }
//       },
//       {
//         symbolIcon: new SymbolGlyphModifier($r('sys.symbol.form')), value: $r('app.string.import_from_form'),
//         action: async () => {
//           let DocumentSelectOptions = new picker.DocumentSelectOptions();
//           let documentPicker = new picker.DocumentViewPicker();
//           DocumentSelectOptions.fileSuffixFilters = ['.csv'];
//           DocumentSelectOptions.maxSelectNumber = 1;
//           let uri: string = '';
//           try {
//             const uris: string[] = await documentPicker.select(DocumentSelectOptions);
//             if (uris.length === 0) {
//               // 用户没有选择任何文件
//               return;
//             }
//             uri = uris[0];
//             const desName = XRandom.uuid_maker4() + '.csv';
//             let fromFile = fs.openSync(uri, fs.OpenMode.READ_ONLY);
//             let toFile =
//               fs.openSync(XContext.getCacheDir() + '/' + desName, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
//             fs.copyFileSync(fromFile.fd, toFile.fd, 0)
//             // XContext.getPromptAction()
//             //   .showToast({ message: fs.accessSync(uri) + '' + fs.accessSync(XContext.getCacheDir() + '/' + desName) })
//             NamedFormCsvIO.readCsvFirstColumn(XContext.getCacheDir() + '/', desName);
//             __Ability__.lazyForEachNamedData.setData(__NamedForm__.persons);
//             XAnimation.run(() => {
//               this.scroller.scrollTo({ xOffset: 0, yOffset: Number.MAX_SAFE_INTEGER });
//             });
//           } catch (error) {
//             let err: BusinessError = error as BusinessError;
//             console.error(`调用 documentPicker.select 失败，错误代码是 ${err.code}，错误信息是${err.message}`);
//           }
//         }
//       }
//     ];
//     return normalMenu;
//   }
//
//   @Builder
//   NamedPersonMenu(item: NamedPerson, index: number) {
//     Menu() {
//       MenuItem({
//         symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.trash')),
//         content: $r('app.string.delete')
//       })
//         .onClick(() => {
//           XContext.getPromptAction().showDialog({
//             title: $r('app.string.delete'),
//             message: $r('app.string.delete_person_des'),
//             buttons: [
//               {
//                 text: $r('app.string.cancel'),
//                 color: $r('app.color.font_3rd')
//               },
//               {
//                 text: $r('app.string.confirm'),
//                 color: $r('app.color.light')
//               }
//             ]
//           })
//             .then((value) => {
//               if (value.index === 1) {
//                 __NamedForm__.delete([index]);
//               }
//             })
//         })
//       MenuItem({
//         symbolStartIcon: new SymbolGlyphModifier($r('sys.symbol.checkmark_square_on_square')),
//         content: $r('app.string.multiple_choice')
//       }).onClick(() => {
//         XAnimation.run(() => {
//           this.inMultipleChoiceMode = true;
//           this.multipleChoiceIndexes.push(index);
//         });
//       })
//     }
//     .menuItemDivider({
//       strokeWidth: new LengthMetrics(0.5, LengthUnit.VP),
//       color: '#ffd6d4d4',
//       startMargin: new LengthMetrics(40, LengthUnit.VP)
//     })
//     .width(160)
//   }
// }