import { CustomContentDialog, promptAction } from '@kit.ArkUI'
import { LiqD } from 'blurs/src/main/ets/Component/LiqD';
import PathSack from '../../../../Data/PathSatck';
import { CopyToPasteboard } from '../../../../Util/CopyToPastboard';
import { ActionBox } from '../../../component/base/ActionBox';
import { NavDes } from "../../../component/base/NavAnimateBaseV2";

@Builder
export function Setting_AboutBuilder(){
  Setting_About()
}

@ComponentV2
struct Setting_About {
  clickTimes:number = 9;
  DebugCode:string = ''

  InputDialogCTLR: CustomDialogController = new CustomDialogController({
    builder: CustomContentDialog({
      primaryTitle: '进入开发调试模式',
      contentBuilder: () => {
        this.DebugCodeInputDialog();
      },
      buttons: [
        {
          value: '确定',
          buttonStyle: ButtonStyleMode.TEXTUAL,
          action: () => {
            if (this.DebugCode == '25322') {
              this.getUIContext().animateTo({duration:200},()=>{
                // Global.Debug = true
                // neoPreferencesUtil.putPreferencesValue('Personal','Debug',true)
                 promptAction.showToast({message:'已处于开发调试模式！'})
              })
            }
          }
        },
        {
          value: '取消',
          buttonStyle: ButtonStyleMode.TEXTUAL,
          role: ButtonRole.ERROR
        }
      ],
    }),
  });

  build() {
    NavDes({
      title:'关于',
      content:()=>{this.Content()},
    })
  }

  @Builder
  Content(){
    Scroll(){
      Column({space:8}){
        // logo区
        Column(){
          Image($r('app.media.startIcon'))
            .width(150)
            .margin({bottom:8})
            .borderRadius(20)
            .clickEffect({level:ClickEffectLevel.LIGHT,scale:0.9})
            .onClick(()=>{
              if (AppStorage.get('Debugging')){
                promptAction.showToast({message:'已进入开发调试模式！！！'})
                return
              }

              this.clickTimes--
              if (this.clickTimes < 5) {
                if (this.clickTimes > 0){
                  promptAction.showToast({message:'再点击'+String(this.clickTimes)+'次进入开发调试模式'})
                }
                if (this.clickTimes < 1) {
                  this.InputDialogCTLR.open()
                }
              }
            })

          Text('LookLess')
            .fontSize(35)
            .fontWeight(FontWeight.Bolder)
            .margin({bottom:4})
          Text(){
            Span('版本：')
            Span($r('app.string.app_version'))
          }
          .fontSize(18)
          .fontColor('#606162')
          .fontWeight(FontWeight.Regular)
        }
        .padding({top:16,bottom:16})

        ActionBox({
          icon:$r("sys.symbol.flower"),
          title:"特别鸣谢",
          action:()=>{PathSack.Main.pushPathByName('Setting_Ours','')}
        })
        ActionBox({
          icon:$r("sys.symbol.globe_badge_heart"),
          title:"开源项目引用",
          action:()=>{PathSack.Main.pushPathByName('Setting_Open','')}
        })
        ActionBox({
          icon:$r("sys.symbol.book_1"),
          title:"历史版本",
          action:()=>{PathSack.Main.pushPathByName('Setting_Versions','')}
        })
        ActionBox({
          icon:$r("sys.symbol.envelope_on_envelope_badge_arrow_left"),
          title:"电子邮件",
          action:()=>{CopyToPasteboard('liquidstudio@163.com')}
        })
        ActionBox({
          icon:$r("sys.symbol.portrait_3_fill"),
          title:"交流反馈群",
          action:()=>{CopyToPasteboard('982227756')}
        })

        LiqD()
          .margin({left:15,right:15})

        // 底部
        Column({space:8}){
          Row({space:6}){
            //this.Box_bottom('用户协议','#0A59F7',()=>{})
            Hyperlink('https://docs.qq.com/doc/DTWtjdXFaRm16ZUtr?u=7b1b4c8770774b1280d3be9a1b417248&no_promotion=1','隐私政策')
            // this.theDividerTwo()
            // this.Box_bottom('隐私政策','#0A59F7',()=>{})
            // this.theDividerTwo()
            // this.Box_bottom('会员服务条款','#0A59F7',()=>{})
          }

        //  this.Box_bottom('湘ICP备2025109705号-1A','#0A59F7',()=>{})

          this.Box_bottom('郴州液态科技有限公司 版权所有 © 2025','#919293',()=>{})
        }
      }
    }
    .scroll_S()
    .padding({top:20,bottom:20})

  }

  @Builder
  Box_About(text:string,CallBack?:()=>void) {
    Row(){
      Text(text)
        .fontSize(16)
        .fontColor($r('app.color.AdaptiveTextColor'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(24)
        .fontColor([$r('app.color.AdaptiveTextColor')])
    }
    .size({width:'100%',height:50})

    .onClick(()=>{
      if (CallBack !== undefined) {
        CallBack()
      }
    })
  }

  @Builder
  Box_bottom(text:string,textColor:string,CallBack:Function){
    Row(){
      Text(text)
        .fontSize(14)
        .fontColor(textColor)
        .fontWeight(FontWeight.Regular)
    }
    .onClick(()=>{
      CallBack()
    })
  }

  @Builder X_Divider(){
    Divider()
      .width('100%')
      .strokeWidth(0.5)
      .color($r('sys.color.comp_divider'))
      .backgroundColor(Color.Transparent)
      .vertical(false)
      .alignSelf(ItemAlign.Center)
  }

  @Builder X_DividerTwo(){
    Divider().vertical(true).height(16).strokeWidth(1).backgroundColor(Color.Transparent)
      .color('#f3f3f3')
  }


  @Builder
  DebugCodeInputDialog(): void {
    Column() {
      TextInput({text:this.DebugCode,placeholder:'输入调试码'})
        .type(InputType.Number)
        .onChange((str)=>{
          this.DebugCode = str
        })
    }
    .width('100%')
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

