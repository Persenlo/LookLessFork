@Entry
@ComponentV2
export struct App1 {
  build() {
    Column() {
      Text("testApp")
        .fontSize(29)
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .size({ width: '100%', height: '100%' })
    //.layoutWeight(1)
    .backgroundColor(Color.White)
  }
}