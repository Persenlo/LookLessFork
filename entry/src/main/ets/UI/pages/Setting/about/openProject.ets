import { NavDes } from "../../../components/base/NavAnimateBaseV2"

@Builder
export function Setting_OpenBuilder(){
  Setting_Open()
}

@ComponentV2
struct Setting_Open {

  build() {
    NavDes({
      content:()=>{this.Content()},
      title:'开源项目引用',
    })
  }

  @Builder
  Content(){
    Scroll(){
      Column(){
        this.Box('https://6tail.cn/tyme.html','tyme')
        // this.X_Divider()
        // this.Box('https://ohpm.openharmony.cn/#/cn/detail/@ohos%2Fmsgpack','@ohos/msgpack')
      }
      .backgroundColor($r('app.color.AdaptiveWB_Color'))
      .padding({left:12,right:12})
      .borderRadius(24)
    }
    .scroll_S()
    .padding({left:16,right:16})
    .margin({top:8})
  }

  @Builder
  Box(Link:string,name:string) {
    Row(){
      Hyperlink(Link,name)
    }
    .size({width:'100%',height:50})
    .alignItems(VerticalAlign.Center)
    .justifyContent(FlexAlign.Start)
  }


  @Builder X_Divider(){
    Divider().vertical(false).width('100%').strokeWidth(0.5).backgroundColor(Color.Transparent)
      .alignSelf(ItemAlign.Center).color($r('sys.color.comp_divider'))
  }

}

@Extend(Scroll) function scroll_S(){
  .size({width:'100%',height:'100%'})
  .backgroundColor(Color.Transparent)
  .align(Alignment.Top)
  .expandSafeArea([SafeAreaType.SYSTEM])
  .edgeEffect(EdgeEffect.Spring,{alwaysEnabled:true})
  .scrollBar(BarState.Off)
}
