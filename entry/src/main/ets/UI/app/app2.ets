import { AppWindow } from "./app1"

@Entry
@ComponentV2
export struct App1 {
  build() {
    Column(){
      AppWindow({
        path:"UI/app/app2",
        icon:$r("app.media.startIcon"),
        title:'app1',
        content:()=>{this.content()}
      })
    }.size({ width: "100%", height: "100%" })
  }

  @Builder
  content(){
    Text("test app2 ")
      .fontSize(35)
  }

}