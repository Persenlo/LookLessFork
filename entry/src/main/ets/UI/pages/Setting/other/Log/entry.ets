import PathSack from "../../../../../Data/PathSatck";
import { cLog } from "../../../../../Util/cLog";
import { NavDes } from "../../../../components/base/NavAnimateBaseV2";

@Builder
export function Setting_LogBuilder(){
  Setting_Log()
}

@ComponentV2
struct Setting_Log {
  build() {
    NavDes({
      content:()=>{this.Content()},
      title:'运行日志',
      menu:[{
        icon:$r("sys.symbol.folder"),
        onClick:()=>{
          PathSack.Main.pushPathByName("Setting_LogList","")
        }
      }]
    })
  }

  @Builder
  Content(){
    List({ space: 5 }){
      ForEach(cLog.record, (param:[string,string],num1:number )=>{
        ListItem(){
          if(param[0] == 'i'){
            Text(param[1])
              .fontSize(14)
              .textOverflow({ overflow:TextOverflow.Ellipsis })
          }else  if(param[0] == 'd'){
            Text(param[1])
              .fontSize(14)
              .fontColor("#ffc17703")
              .textOverflow({ overflow:TextOverflow.Ellipsis })
          }else  if(param[0] == 'e'){
            Text(param[1])
              .fontSize(14)
              .fontColor("#b5ff0000")
              .textOverflow({ overflow:TextOverflow.Ellipsis })
          }else  if(param[0] == 'f'){
            Text(param[1])
              .fontSize(14)
              .fontColor("#ffff0000")
              .textOverflow({ overflow:TextOverflow.Ellipsis })
          }
        }
      })
      ListItem(){
        Text(`错误数：${cLog.theErrs}`)
          .fontSize(14)
          .fontColor("#ffff0000")
          .margin({ bottom: 30 })
      }
    }
    .layoutWeight(1)
    .alignListItem(ListItemAlign.Start)
    .edgeEffect(EdgeEffect.Spring)
    .chainAnimation(true)
    .borderRadius(15)
    .backgroundColor($r("app.color.Adaptive_BackgroundTransparent"))
    .margin({top:8})
    .padding({left:16,right:16})
  }
}
