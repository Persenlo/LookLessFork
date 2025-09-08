import WindowUtil from "../../Util/WindowUtil";
import { SymStd } from "./base/SymStd";


@ComponentV2
export struct TopBar{
  @Local isMainTestShow: boolean = false;

  build() {
    Row({space:10}){

      Row({space:5}){

        if (WindowUtil.freeWindow){

          SymStd({
            symbol:$r('sys.symbol.minus'),
            fontColor:["#b2ffffff"],
            backColor:Color.Transparent,
            OnClick:async ()=>{
              WindowUtil.minimize()
            }
          })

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
    }
    .padding({right:7})
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.End)
    .size({width:'100%',height:50})
    .expandSafeArea([SafeAreaType.SYSTEM])
    .backgroundColor(Color.Transparent)
    .hitTestBehavior(HitTestMode.Transparent)

  }

  @Builder
  MainTestPage(){
    //MainTset()
  }


}
