import { XAnimation } from "../../base/XAnimation"

@Builder
export function EmptyBuilder() {
  Column() {
    Image($r('app.media.clean'))
      .draggable(false)
      .fillColor(Color.Gray)
      .width(50)
      .margin({ top: 100 })
      .transition(XAnimation.get('bottom'))
    Text($r('app.string.so_empty'))
      .fontSize(26)
      .margin({
        top: 10,
        bottom: 10,
      })
      .fontWeight('bold')
      .fontColor(Color.Gray)
      .transition(XAnimation.get('bottom'))
    Text($r('app.string.so_clean'))
      .fontColor(Color.Gray)
      .transition(XAnimation.get('bottom'))
  }.width('100%')
}