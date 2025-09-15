import { XCrash, XCrashInfo } from "../../base/XCrash"
import { ComposeListItem, IconType } from "@kit.ArkUI"
import { XCodePanel } from "./XCodePanel"
import { XContext } from "../../base/XContext"
import { fileIo as fs, fileUri, WriteOptions } from '@kit.CoreFileKit';
import { unifiedDataChannel } from "@kit.ArkData"
import { XFormat } from "../../base/XFormat"
import { DividerTmp } from "./DividerTmp";
import { XVibration } from "../../base/XVibration";
import { XAbility } from "../../base/XAbility";
import { XAnimation } from "../../base/XAnimation";

@Builder
export function XCrashPanelBuilder() {
  XCrashPanel()
}

@ComponentV2
struct XCrashPanel {
  @Local egDivider: DividerTmp = new DividerTmp(0.5, 10, 10, '#ffd6d4d4')
  @Local crashInfos: XCrashInfo[] = []

  aboutToAppear(): void {
    this.crashInfos = XCrash.getInfos();
  }

  build() {
    Column() {
      Scroll() {
        List() {
          ListItemGroup() {
            ForEach(this.crashInfos, (subItem: XCrashInfo, subIndex: number) => {
              ListItem() {
                Column() {
                  ComposeListItem({
                    contentItem: ({
                      primaryText: subItem.name,
                      secondaryText: subItem.des,
                      icon: subItem.icon,
                      iconStyle: IconType.SYSTEM_ICON
                    }),
                    operateItem: {
                      text: subItem.name === '异常信息' ? '' : subItem.value
                    }
                  }).width('100%')
                  if (subItem.name === '异常信息') {
                    XCodePanel({
                      copyFunc: () => {
                        XAbility.copyStrToPasteBoard(subItem.value);
                      },
                      text: subItem.value,
                      scrollToEnd: false,
                      tip: '>> 长按此处可拖拽导出完整日志\n' +
                        (subItem.value.substring(0, 200).includes('Developer') ? '>> 通过已知崩溃方式触发：手动崩溃' :
                          '')
                    })
                      .padding({ left: 10, right: 10, bottom: 10 })
                      .width('100%')
                      .draggable(true)
                      .onDragStart((event: DragEvent) => {
                        XVibration.defaultVibration()
                        let filePath =
                          XContext.getAbilityContext().cacheDir + '/ScoreBoard ' + this.crashInfos[3].value + ' ' +
                          this.crashInfos[2].value.replaceAll('/', '-') + '.txt';
                        let randomAccessFile =
                          fs.createRandomAccessFileSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
                        let writeOption: WriteOptions = {
                          encoding: 'utf-8'
                        };
                        randomAccessFile.writeSync(XFormat.formatJson(JSON.stringify(this.crashInfos)), writeOption);
                        randomAccessFile.close();
                        let file: unifiedDataChannel.File = new unifiedDataChannel.File();
                        file.uri = fileUri.getUriFromPath(filePath);
                        let data: unifiedDataChannel.UnifiedData = new unifiedDataChannel.UnifiedData(file);
                        (event as DragEvent).setData(data);
                      })
                      .onPreDrag(() => {
                      })
                  }
                }
              }.width('100%')
            })
          }.divider(this.egDivider)
          .shadow({
            radius: 10,
            color: Color.Gray,
            offsetX: 0,
            offsetY: 0
          }).margin(16)
          .borderRadius(20).backgroundColor($r('app.color.card_background'))
        }
        .alignListItem(ListItemAlign.Center)
        .margin({ top: 5, bottom: 5 })
        .scrollBar(BarState.Off)
        .width('100%')
        .padding({ top: 5 })
      }
      .fadingEdge(true)
      .width('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.None)
      .transition(XAnimation.get('bottom'))
    }.width('100%').height('100%')
  }
}