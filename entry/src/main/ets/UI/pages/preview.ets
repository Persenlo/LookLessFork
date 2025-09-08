import WindowUtil from "../../Util/WindowUtil"
import { SymStd } from "../component/base/SymStd"

@ComponentV2
export struct Preview{

  build() {
    RelativeContainer(){
      this.top()
      this.bottom()
    }
    .size({width:"100%",height:"100%"})
    .hitTestBehavior(HitTestMode.Transparent)
  }

  @Builder
  top(){
    Row(){
      SymStd({
        symbol:$r("sys.symbol.gearshape"),
        backColor: "#32ffffff",
        fontColor:[Color.White]
      })
    }
    .justifyContent(WindowUtil.freeWindow? FlexAlign.Start : FlexAlign.End)
    .padding({left:20,right:20,top:20})
    .size({width:"100%"})
    //.backgroundColor(Color.Blue)
    .alignRules({
      top:{anchor:"__container__",align:VerticalAlign.Top},
      middle:{anchor:"__container__",align:HorizontalAlign.Center}
    })
  }

  @Builder
  bottom(){
    Row({space:30}){
      this.that(
        $r("sys.symbol.picture_fill"),
        '背景',
        ()=>{}
      )
      this.that(
        $r("sys.symbol.rectangle_4_group_fill"),
        '组件',
        ()=>{}
      )
      this.that(
        $r("sys.symbol.silent_writing_practice"),
        '更多',
        ()=>{}
      )
    }
    .justifyContent(FlexAlign.Center)
    .alignRules({
      bottom:{anchor:"__container__",align:VerticalAlign.Bottom},
      middle:{anchor:"__container__",align:HorizontalAlign.Center}
    })
  }


  @Builder
  that(sym:Resource,str:string,onClick:()=>void){
    Column(){
      SymStd({
        symbol:sym,
        type:"large",
        backColor:"#32ffffff",
        fontColor:[Color.White]
      })
      Text(str)
        .fontColor(Color.White)
        .fontSize(12)
        .margin({top:5})
    }
    .padding({bottom:30})
    .onClick(onClick)
  }

}