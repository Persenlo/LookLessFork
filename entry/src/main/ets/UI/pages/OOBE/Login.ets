import { OOBEBase, OOBEDesBase } from "./Base";

@Builder
export function OOBE_LoginBuilder(){
  OOBE_Login()
}

@ComponentV2
export struct OOBE_Login{
  build() {
    OOBEDesBase({
      content:this.Content
    })
  }

  @Builder
  Content(){
    Column()
      .layoutWeight(1)
  }
}
