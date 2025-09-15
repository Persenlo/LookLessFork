import { XAnimation } from "../base/XAnimation"
import { BigVersion } from "./BigVersion"

@Builder
export function NewVersionBuilder() {
  NewVersion()
}

@ComponentV2
struct NewVersion {
  build() {
    Column() {
      Scroll() {
        BigVersion({ inBindSheet: true })
      }
      .width('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)
      .transition(XAnimation.get('bottom'))
      .fadingEdge(true)
      .padding({ left: 15, right: 15 })
    }
    .width('100%')
    .height('100%')
    .borderRadius(20)
    .clip(true)
  }
}