import { ViewCtrl } from "../../Data/ViewCtrl"
import { Desk } from "./Desk"

const TAG = "View"

@ComponentV2
export struct View{


  build() {
    Stack(){
      Image($r("app.media.test"))
        .draggable(false)
        .size({width:"105%",height:"105%"})

      Desk({desk:ViewCtrl.deskCurrant})
    }
   .alignContent(Alignment.Center)
    .size({width:"100%",height:"100%"})

  }
}