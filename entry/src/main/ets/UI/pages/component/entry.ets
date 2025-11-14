import { ActionBox } from "../../components/base/ActionBox"
import PathSack from "../../../Data/PathSatck"
import { Nav } from "../../components/base/NavAnimateBaseV2"

const TAG = "Component_Entry"

@ComponentV2
export struct Component_Entry{

  build() {
    Nav({
      Title:"组件",
      pageStack:PathSack.Main,
      Content:this.select,
      PlaceHolder:this.currant
    })
  }

  @Builder
  select(){
    Column({space:15}){
      ActionBox({
        icon:$r('sys.symbol.clock'),
        title:"时钟",
        action:()=>{
          PathSack.Main.pop()
          PathSack.Main.pushPathByName("Component_Time",'')
        }
      })
      ActionBox({
        icon:$r('sys.symbol.average_pace'),
        title:"性能仪表盘",
        action:()=>{
          PathSack.Main.pop()
          PathSack.Main.pushPathByName("Component_Performance",'')
        }
      })
      ActionBox({
        icon:$r('sys.symbol.house'),
        title:"一键退出",
        action:()=>{
          PathSack.Main.pop()
          PathSack.Main.pushPathByName("Component_CloseApp",'')
        }
      })
      // ActionBox({
      //   icon:$r('sys.symbol.text_clipboard'),
      //   title:"计分板",
      //   action:()=>{
      //     PathSack.Main.pop()
      //     PathSack.Main.pushPathByName("Component_App",'')
      //   }
      // })
      ActionBox({
        icon:$r('sys.symbol.AI_best_expression'),
        title:"Live2D",
        action:()=>{
          PathSack.Main.pop()
          PathSack.Main.pushPathByName("Component_Live2D",'')
        }
      })
    }
    .size({width:"100%",height:"100%"})
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  currant(){
    Column(){
      Text("选择你想要添加的组件~ヾ(≧▽≦*)o")
        .fontSize(23)
        .fontWeight(500)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }





}
