import PathSack from "../../Data/PathSatck";
import { NavBase } from "../component/base/NavAnimateBaseV2";
import { AddDesk_Entry } from "./addDesk/entry";
import { Background_Entry } from "./background/entry";
import { Component_Entry } from "./component/entry";
import { More_Entry } from "./More/entry";
import { OOBE_Entry } from "./OOBE/entry";
import { History_Versions } from "./Setting/about/versions";
import { Setting_Entry } from "./Setting/entry";

@ObservedV2
export class HalfSheetCtrl{
  @Trace public static title:string = ''
  @Trace public static pageStack:NavPathStack = PathSack.Main
}

@ComponentV2
export struct HalfSheet{

  aboutToDisappear(): void {
    HalfSheetCtrl.pageStack.clear()
  }

  build() {
    this.content()
  }

  @Builder
  content(){
    if (HalfSheetCtrl.title == "壁纸"){
      Background_Entry()
    }
    if (HalfSheetCtrl.title == "组件"){
      Component_Entry()
    }
    if (HalfSheetCtrl.title == "新建桌面"){
      AddDesk_Entry
      ()
    }
    if (HalfSheetCtrl.title == "更多"){
      More_Entry()
    }
    if (HalfSheetCtrl.title == "设置"){
      Setting_Entry()
    }
    if (HalfSheetCtrl.title == "OOBE"){
      OOBE_Entry()
    }
    if (HalfSheetCtrl.title == "Version"){
      History_Versions({sheet:true})
    }
  }
}