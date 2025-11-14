import { Personal } from "../../../../Data/Personal"
import { versionList, VersionType } from "../../../../Data/Versions"
import { NavDes } from "../../../components/base/NavAnimateBaseV2"
import backgroundBlurModifier from "../../../effects/backGroundEffect"


@Builder
export function Setting_VersionsBuilder(){
  Setting_Versions()
}

@ComponentV2
struct Setting_Versions {
  build() {
    NavDes({
      content:()=>{this.Content()},
      title:'历史版本',
    })
  }
  @Builder
  Content(){
    History_Versions()
  }

}

@ComponentV2
export struct History_Versions {
  @Param sheet:boolean = false

  build() {
    Scroll() {
      Column({space:10}) {
        // 使用 ForEach 动态生成版本列表
        ForEach(versionList, (item:VersionType,index:number) => {
          Column({space:5}) {
            // 可点击的头部区域
            Column() {
              Row() {
                Row({space:10}) {
                  //Text('版本').fontWeight(FontWeight.Medium).fontSize(16)
                  Text(item.version).fontWeight(FontWeight.Medium).fontSize(16)
                  Text(item.date).fontWeight(FontWeight.Medium).fontSize(14).fontColor($r('app.color.AdaptiveGray'))
                }
                .layoutWeight(1)

                // 根据展开状态显示不同箭头
                SymbolGlyph(item.isExpanded ? $r('sys.symbol.chevron_up') : $r('sys.symbol.chevron_down'))
                  // Image(item.isExpanded ? $r('sys.symbol.chevron_up') : $r('sys.symbol.chevron_down'))
                  .width(24)
              }
              // 内容区域
              Row() {
                Text(item.content)
                  .fontSize(14)
                  .fontColor(Color.Gray)
                  .fontWeight(FontWeight.Regular)
                  .wordBreak(WordBreak.NORMAL)
                    // 动态控制行数
                  .maxLines(item.isExpanded ? undefined : 1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
            }
            .alignItems(HorizontalAlign.Start)
            .onClick(() => {
              // 切换当前项的展开状态
              this.getUIContext().animateTo({curve:Personal.springCurve},()=>{
                item.isExpanded = !item.isExpanded
              })
            })

          }

          this.X_Divider()
        })
      }
      .backgroundColor($r('app.color.AdaptiveWB_Color'))
      .padding(12)
      .margin({bottom:30})
      .borderRadius(24)
    }
    .padding({left:16,right:16,top:8})
    .size({width:'100%',height:'100%'})
    .backgroundColor(Color.Transparent)
    .align(Alignment.Top)
    .expandSafeArea([SafeAreaType.SYSTEM])
    .edgeEffect(EdgeEffect.Spring,{alwaysEnabled:true})
    .scrollBar(BarState.Off)
    .attributeModifier(this.sheet?backgroundBlurModifier:undefined)
  }

  @Builder X_Divider(){
    Divider().vertical(false).width('100%').strokeWidth(0.5).backgroundColor(Color.Transparent)
      .alignSelf(ItemAlign.Center).color($r('sys.color.comp_divider'))
  }
}