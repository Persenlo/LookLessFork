import { MarkdownV2 } from "@lidary/markdown";
import { OOBEBase, OOBEDesBase } from "./Base";
import { promptAction } from "@kit.ArkUI";
import { ConfigurationConstant } from "@kit.AbilityKit";
import { Personal } from "../../../Data/Personal";
import { cLog } from "../../../Util/cLog";
import WindowUtil from "../../../Util/WindowUtil";
import PathSack from "../../../Data/PathSatck";
import { PrivacyPolicy } from "../../../Data/PrivacyPolicy";
import { UserPolicy } from "../../../Data/UserPolicy";


@Builder
export function OOBE_AgreementBuilder(){
  OOBE_Agreement()
}

@ComponentV2
export struct OOBE_Agreement{
  @Provider("isCheck") isCheck:boolean = false

  build() {
    OOBEDesBase({
      title:"隐私政策与用户协议",
      content:this.Content,
      onBack:()=>{
        PathSack.OOBE.pop()
        return true
      },
      onNext:()=>{
        if (this.isCheck) {
          PathSack.OOBE.pushPathByName("OOBE_HowTo","")
        }else {
          promptAction.showToast({message:"请阅读并同意相关协议政策"})
        }
      }
    })
  }

  @Builder
  Content(){
    all()
  }

}



@ComponentV2
struct all{
  @Consumer("isCheck") isCheck:boolean = false
  @Local currant:"user"|"private" = "private"
  @Local check1:boolean = false
  @Local check2:boolean = false

  build() {
    Column({space:10}){
      Column({space:10}){
        seg({
          left:()=>{
            this.currant = "private"
          },
          right:()=>{
            this.currant = "user"
          }
        })
        Scroll(){
         if (this.currant == "private"){
           MarkdownV2({
             content:PrivacyPolicy,
             lineSpace: 6,
             theme: {
               themeColor: Color.Orange,
               link: {
                 fontColor: Color.Orange
               }
             },
             fontStyle: {
               fontColor:  WindowUtil.isDark ? Color.White :Color.Black
             }
           })
             .transition(TransitionEffect.SLIDE)
         }else {
           MarkdownV2({
             content:UserPolicy,
             lineSpace: 6,
             theme: {
               themeColor: Color.Orange,
               link: {
                 fontColor: Color.Orange
               }
             },
             fontStyle: {
               fontColor: WindowUtil.isDark ? Color.White :Color.Black
             }
           })
             .transition(TransitionEffect.SLIDE)
         }
        }.layoutWeight(1)
      }
      .padding(10)
      .borderRadius(24)
      .layoutWeight(1)
      .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
      Column({space:15}){
        Row(){
          Text("我已阅读并同意隐私政策")
            .fontSize(19)
          Checkbox()
            .select(this.check1)
            .selectedColor(0x39a2db)
            .unselectedColor($r("app.color.AdaptiveBW_Transparent"))
            .shape(CheckBoxShape.CIRCLE)
            .onChange((cg)=>{
              this.check1 = cg
              if (this.check1 && this.check2) {
                this.isCheck = true
              }else {
                this.isCheck = false
              }
            })
        }
        .width("100%")
        .justifyContent(FlexAlign.SpaceBetween)
        Row(){
          Text("我已阅读并同意用户协议")
            .fontSize(19)
          Checkbox({name:"我已阅读并同意用户协议"})
            .select(this.check2)
            .selectedColor(0x39a2db)
            .unselectedColor($r("app.color.AdaptiveBW_Transparent"))
            .shape(CheckBoxShape.CIRCLE)
            .onChange((cg)=>{
              this.check2 = cg
              if (this.check2 && this.check1) {
                this.isCheck = true
              }else {
                this.isCheck = false
              }
            })
        }
        .width("100%")
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .padding(15)
      .borderRadius(24)
      .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
    }
    .padding({left:16,right:16})
    .layoutWeight(1)
    }
}

@ComponentV2
struct seg{
  @Event left:()=>void = ()=>{}
  @Event right:()=>void = ()=>{}

  @Local cu:string = "-50%"

  build() {
    Stack(){
      Row()
        .backgroundColor($r("app.color.AdaptiveWB_Color"))
        .height(36)
        .borderRadius(18)
        .width("50%")
        .translate({x:this.cu})

      Row(){
        Text('隐私政策')
          .textAlign(TextAlign.Center)
          .fontSize(18)
          .width("50%")
          .height(40)
          .onClick(()=>{
            this.left()
            this.getUIContext().animateTo({duration:200,curve:Personal.springCurve},()=>{
              cLog.info('','隐私政策')
              this.cu = "-50%"
            })
          })
        Text('用户协议')
          .textAlign(TextAlign.Center)
          .fontSize(18)
          .width("50%")
          .height(40)
          .onClick(()=>{
            this.right()
            this.getUIContext().animateTo({duration:200,curve:Personal.springCurve},()=>{
              cLog.info('','用户协议')
              this.cu = "50%"
            })
          })
      }.width("100%")
    }
    .padding(2)
    .alignContent(Alignment.Center)
    .width("100%")
    .height(40)
    .borderRadius(20)
    .backgroundColor($r("app.color.AdaptiveBW_Transparent"))
  }
}