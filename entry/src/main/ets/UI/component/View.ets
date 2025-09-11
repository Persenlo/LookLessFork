import { DeskCtrl } from "../../Class/DeskCtrl"
import { Personal } from "../../Data/Personal"
import { get } from "../../Util/SweetMusicController"
import { Desk } from "./Desk"
import { curves } from "@kit.ArkUI"

const TAG = "View"

@ComponentV2
export struct View{

  @Local backgroundPath:string = ''

  aboutToAppear(): void {
  }

  build() {
    Stack(){
      this.back()
      Desk({desk:DeskCtrl.deskCurrant})
    }
    .id("view"+DeskCtrl.deskCurrant.id)
    .alignContent(Alignment.Center)
    .size({width:"100%",height:"100%"})
    .hitTestBehavior( HitTestMode.Transparent)
  }

  @Builder
  back(){
    Swiper(){
      ForEach(DeskCtrl.deskCurrant.background.pictures,(picPath:string)=>{
        Image("file://"+picPath)
        .draggable(false)
        .size({width:"100%",height:"100%"})
      })
    }
    .size({width:"100%",height:"100%"})
    .interval(5000)
    .autoPlay(true)
    .loop(true)
    .duration(400)
    .curve(curves.springMotion(0.560,1.1))
    .indicator(false)
  }
}