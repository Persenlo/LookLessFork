import { OOBEBase, OOBEDesBase } from "./Base";

@Builder
export function OOBE_StatementBuilder(){
  OOBE_Statement()
}

@ComponentV2
export struct OOBE_Statement{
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
