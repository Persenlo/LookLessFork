import PathSack from "../../../Data/PathSatck";
import { OOBEBase, OOBEDesBase } from "./Base";

@Builder
export function OOBE_HowToBuilder(){
  OOBE_HowTo()
}

@ComponentV2
export struct OOBE_HowTo{
  build() {
    OOBEDesBase({
      content:this.Content,
      onBack:()=>{
        PathSack.OOBE.pop()
        return true
      },
      onNext:()=>{
        PathSack.OOBE.pushPathByName("OOBE_Welcome","")
      }
    })
  }

  @Builder
  Content(){
    Column(){
      Text("Tips：在桌面进行捏合，长按等操作可呼出设置项(～￣▽￣)～")
        .fontSize(26)
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
      .layoutWeight(1)
  }
}
