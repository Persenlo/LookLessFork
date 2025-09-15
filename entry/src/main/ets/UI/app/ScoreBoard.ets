import { AppWindow } from "./app1"
import { Home } from 'ScoreBoardEntry/src/main/ets/pages/Home'
import { AppCtrl } from "../../Class/AppCtrl"

@Entry
@ComponentV2
export struct AppScoreBoard {
  aboutToAppear(): void {
    let window=AppCtrl.map.get('UI/app/ScoreBoard');
    if(window){
      window.resize(1800, 1200);
      //window.setWindowBackgroundColor()
    }
  }

  build() {
    Column() {
      AppWindow({
        path: "UI/app/ScoreBoard",
        icon: $r("app.media.startIcon"),
        title: '计分板',
        content: () => {
          this.content()
        }
      })
    }.size({ width: "100%", height: "100%" })
  }

  @Builder
  content() {
    Column() {
      Home()
    }.padding({ top: 30 })
    .borderRadius(20)
    .clip(true)
  }
}