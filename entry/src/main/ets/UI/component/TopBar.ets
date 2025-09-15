import Show from "../../Data/Show";
import WindowUtil from "../../Util/WindowUtil";
import { HalfSheetCtrl } from "../pages/sheet";
import { SymStd } from "./base/SymStd";


@ComponentV2
export struct TopBar{
  @Local isMainTestShow: boolean = false;

  build() {
    Row({space:10}){

      Row({space:5}){



        if (WindowUtil.freeWindow){

          SymStd({
            style:"square",
            symbol:$r('sys.symbol.xmark'),
            fontColor:["#b4d03939"],
            backColor:Color.Transparent,
            hoverColor:"#1efa3c28",
            OnClick:async ()=>{
              this.getUIContext().getHostContext()?.getApplicationContext().killAllProcesses()
            }
          })
        }
      }
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .padding({right:7})
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.End)
    .size({width:'100%',height:50})
    .expandSafeArea([SafeAreaType.SYSTEM])
    .backgroundColor(Color.Transparent)
    .hitTestBehavior(HitTestMode.Transparent)

  }



}
