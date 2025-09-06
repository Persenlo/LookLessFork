import Global from "../../Data/Global";
import Show from "../../Data/Show";
import WindowUtil from "../../Util/WindowUtil";
import { SymStd } from "./base/SymStd";


@ComponentV2
export struct TopBar{
  @Local isMainTestShow: boolean = false;

  build() {
    Row({space:10}){

      Row({space:5}){
        if (false){
          SymbolGlyph($r('sys.symbol.worldclock_fill_2'))
            .fontSize(24)
            .fontWeight(500)
            .fontColor([$r('app.color.AdaptiveTextColor')])
            .onClick(()=>{this.isMainTestShow = true})
            .bindSheet(this.isMainTestShow,this.MainTestPage(), {
              detents: [600], //SheetSize.LARGE, 200,SheetSize.MEDIUM
              backgroundColor: Color.Transparent,
              maskColor:Color.Transparent,
              preferType:SheetType.CENTER,
              blurStyle: BlurStyle.COMPONENT_ULTRA_THIN,
              uiContext: this.getUIContext(),
              mode: SheetMode.OVERLAY,
              shadow:ShadowStyle.OUTER_DEFAULT_LG,
              showClose:false,
              shouldDismiss:()=>{},
              onWillDismiss:(DismissSheetAction)=>{
                this.isMainTestShow = false
                DismissSheetAction.dismiss()
              },
              onWillSpringBackWhenDismiss:()=>{}
            })
        }

        if (WindowUtil.freeWindow){
          SymStd({
            symbol:Show.isWindowTopmost? $r('sys.symbol.arrowshape_up_to_line_slash_fill') : $r('sys.symbol.arrowshape_up_to_line'),
            fontColor:[Color.White],
            backColor:Color.Transparent,
            OnClick:async ()=>{
              WindowUtil.topmost()
            }
          })

          SymStd({
            symbol:Show.isWindowMaximize? $r('sys.symbol.arrow_down_right_and_arrow_up_left') : $r('sys.symbol.arrow_up_left_and_arrow_down_right'),
            fontColor:[$r('app.color.AdaptiveTextColor')],
            backColor:Color.Transparent,
            blendModE:BlendMode.COLOR_BURN,
            OnClick:async ()=>{
              WindowUtil.maximize()
            }
          })

          SymStd({
            symbol:$r('sys.symbol.minus'),
            fontColor:[$r('app.color.AdaptiveTextColor')],
            backColor:Color.Transparent,
            OnClick:async ()=>{
              WindowUtil.minimize()
            }
          })

          SymStd({
            style:"square",
            symbol:$r('sys.symbol.xmark'),
            fontColor:["#fffa3c28"],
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

  }

  @Builder
  MainTestPage(){
    //MainTset()
  }


}
