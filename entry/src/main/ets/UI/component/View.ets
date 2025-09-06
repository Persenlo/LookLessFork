import { ViewCtrl } from "../../Data/ViewCtrl"
import { Desk } from "./Desk"

const TAG = "View"

@ComponentV2
export struct View{

  build() {
    Row(){
      Desk({desk:ViewCtrl.deskCurrant})
    }
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .size({width:"100%",height:"100%"})
  }
}