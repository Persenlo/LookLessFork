import { NavDes } from "../../../components/base/NavAnimateBaseV2";

@Builder
export function Setting_OursBuilder(){
  Setting_Ours()
}

@ComponentV2
struct Setting_Ours {
  build() {
    NavDes({
      content:()=>{this.Content()},
      title:'特别鸣谢',
    })
  }

  @Builder
  Content(){
    Scroll(){
      Column(){
        this.Box_Ours('https://file.atomgit.com/uploads/user/1757928817583_2759.jpeg','逝水秋生白','开发')
        this.X_Divider()
        this.Box_Ours('https://file.atomgit.com/uploads/user/1755279040850_9559.png','㣻','开发')
        this.X_Divider()
        this.Box_Ours('https://file.atomgit.com/uploads/user/1753793061913_4336.jpeg','琉离铟落linder','技术支持')
        this.X_Divider()
        this.Box_Ours('https://file.atomgit.com/uploads/user/1744210680007_2116.png','鱼🐟','技术支持')
      }
      .backgroundColor($r('app.color.AdaptiveWB_Color'))
      .padding({left:12,right:12})
      .borderRadius(24)
    }
    .scroll_S()
    .margin({top:8})
    .padding({left:16,right:16})
  }

  @Builder
  Box_Ours(head:string,name:string,things:string) {
    Row(){
      Image(head)
        .size({width:40,height:40})
        .borderRadius(40)

      Column(){
        Text(name)
          .fontSize(18)
          .fontWeight(500)
        Text(things)
          .fontSize(14)
          .fontWeight(400)
      }
      .margin({left:10})
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Center)

    }
    .size({width:'100%',height:56})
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


