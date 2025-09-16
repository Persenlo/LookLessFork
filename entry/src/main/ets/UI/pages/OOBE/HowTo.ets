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
        PathSack.OOBE.pushPathByName("OOBE_HowTo","")
      }
    })
  }

  @Builder
  Content(){
    Column()
      .layoutWeight(1)
  }
}
