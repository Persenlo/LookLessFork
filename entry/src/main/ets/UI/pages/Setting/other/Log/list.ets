import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { unifiedDataChannel } from "@kit.ArkData";
import { NavDes } from "../../../../components/base/NavAnimateBaseV2";

@Builder
export function Setting_LogListBuilder(){
  Setting_LogList()
}

@ComponentV2
struct Setting_LogList {
  list:string[] = []
  aboutToAppear(): void {
    this.list = fs.listFileSync(`/data/storage/el2/base/files/Log`)
  }

  build() {
    NavDes({
      content:()=>{this.Content()},
      title:'日志列表',
    })
  }

  @Builder
  Content(){
    Text("长按拖拽至文件中转站")
      .fontSize(16)
      .fontWeight(FontWeight.Medium)
      .padding({left:32,right:32, top:10, bottom:10})
    List({space:10}){
      ForEach(this.list,(file:string)=>{
        this.Box_nor(file)
      })
    }
    .margin({top:8})
    .padding({left:16,right:16})
  }

  @Builder
  Box_nor(name:string){
    Row(){
      SymbolGlyph($r("sys.symbol.doc_text"))
        .fontSize(24)
        .fontColor(['#ff0a58f1'])
        .margin({right:8})
        .renderingStrategy(SymbolRenderingStrategy.MULTIPLE_OPACITY)
      Column(){
        Text(name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .size({width:'100%',height:56})
    .backgroundColor($r('app.color.AdaptiveWB_Color'))
    .padding({left:16,right:16, top:10, bottom:10})
    .borderRadius(24)
    .onDragStart((event,param)=>{
      let data = new unifiedDataChannel.File()
      data.uri = fileUri.getUriFromPath(`/data/storage/el2/base/files/Log/`+name)
      data.details = {"name":name+".txt"}
      let dragData: unifiedDataChannel.UnifiedData = new unifiedDataChannel.UnifiedData(data);
      event.setData(dragData);
    })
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


