import { Personal } from "../../../Data/Personal"
import WindowUtil from "../../../Util/WindowUtil"
import backgroundBlurModifier from "../../effects/backGroundEffect"

/**
 * 此类用于传递页面栈操作（PUSH，POP，REPLACE等）
 */
@ObservedV2
class _NavOper{
  @Trace value:number = 0
}

export let NavOper = new _NavOper()


@ComponentV2
export struct OOBEBase{
  @Param pageStack: NavPathStack = new NavPathStack()
  @Param title:string = ''
  @Local positionX:number = 0
  @Local BarOffset:number = 0

  @Event onNext:()=>void = ()=>{}

  @BuilderParam content?:()=>void



  aboutToAppear(): void {
    this.pageStack.setInterception({
      willShow:(from,to,operation)=>{
        NavOper.value = operation
        //promptAction.showToast({message:JSON.stringify(from)})
        if (from == 'navBar') {
          this.getUIContext().animateTo({}, ()=>{this.positionX = -100})
          setTimeout(()=>{
            this.getUIContext().animateTo({}, ()=>{this.BarOffset = -50})
          },25)

        }
        else if (this.pageStack.size() == 0) {
          this.getUIContext().animateTo({}, ()=>{this.positionX = 0})
          setTimeout(()=>{
            this.getUIContext().animateTo({}, ()=>{this.BarOffset = 0})
          },25)
        }

      }
    })
  }

  build() {
    Navigation(this.pageStack){
      Scroll(){
        Column(){
          Row(){
            Text(this.title)
              .titleStyle()
          }
          .padding({left:25,right:20,top:8} )
          .size({width:'100%',height: 60 })
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.SpaceBetween)
          .offset({left:`${this.BarOffset}%`})
          .animation({curve:Personal.springCurve})

          if (this.content !== undefined){
            this.content()
          }
          Row(){
            Button(){
              SymbolGlyph($r("sys.symbol.location_up_fill"))
                .iconStyle()
                .rotate({angle:90})
            }
            .size({width:50,height:50})
            .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
            .transition(
              TransitionEffect.scale({x:0.0,y:0.0})
                .combine(TransitionEffect.opacity(0))
                .combine(TransitionEffect.translate({y:-50}))
                .animation({delay:300,duration:400,curve:Personal.springCurve})
            )
            .onClick(()=>{
              this.onNext()
            })
          }
          .width("100%")
          .padding({bottom:100})
          .justifyContent(FlexAlign.Center)
        }.size({width:'100%',height:'100%'})
      }
      .edgeEffect(EdgeEffect.Spring)
      .opacity(1-(Math.abs(this.positionX/100)))
      .translate({x:`${this.positionX}%`})
      .size({width:'100%',height:'100%'})
      .expandSafeArea([SafeAreaType.SYSTEM])
      .animation({curve:Personal.springCurve})
    }
    .hideTitleBar(true)
    .size({width:'100%',height:'100%'})
    .expandSafeArea([SafeAreaType.SYSTEM])
    .mode(NavigationMode.Stack)
    .attributeModifier(backgroundBlurModifier)
    .customNavContentTransition((from:NavContentInfo,to:NavContentInfo,operation:NavigationOperation)=>{
      return {
        onTransitionEnd: (isSuccess: boolean) => {},
        timeout: 7000,
        // 转场开始时系统调用该方法，并传入转场上下文代理对象
        transition: (transitionProxy: NavigationTransitionProxy) => {
          this.getUIContext().animateTo({ onFinish:()=>{transitionProxy.finishTransition()}},()=>{ })
        }
      }
    })

  }

}

@ComponentV2
export struct OOBEDesBase{
  @Param title:string = ''
  @BuilderParam menus?:()=>void

  @BuilderParam content?:()=>void

  @Local positionX:number = 100
  @Local BarOffset:number = 50

  @Event onBack:()=>boolean = ()=>{return false}
  @Event onNext:()=>void = ()=>{}


  aboutToAppear(): void {
    setTimeout(()=>{
      this.getUIContext().animateTo({}, ()=>{
        this.BarOffset = 0
      })
    },30)
  }

  build() {
    NavDestination(){
      Scroll(){
        Column(){
          Row(){
            Text(this.title)
              .titleStyle()
            if (this.menus !== undefined){
              this.menus()
            }
          }
          .padding({left:20,right:20,top:8})
          .size({width:'100%',height:60})
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.SpaceBetween)
          .offset({left:`${this.BarOffset}%`})
          .animation({curve:Personal.springCurve})

          if (this.content !== undefined){
            this.content()
          }

          Row(){
            Button(){
              Row(){
                SymbolGlyph($r("sys.symbol.location_up_fill"))
                  .iconStyle()
                  .rotate({angle:-90})
                Text("上一步")
                  .fontSize(19)
                  .fontWeight(400)
                  .margin({left:5,right:15})
              }
            }
            .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
            .onClick(()=>{
              this.onBack()
            })
            Button(){
              Row(){
                Text("下一步")
                  .fontSize(19)
                  .fontWeight(400)
                  .margin({left:15,right:5})
                SymbolGlyph($r("sys.symbol.location_up_fill"))
                  .iconStyle()
                  .rotate({angle:90})
              }
            }
            .backgroundColor($r("app.color.AdaptiveWB_Transparent"))
            .onClick(()=>{
              this.onNext()
            })
          }
          .width("100%")
          .padding({left:35,right:35,bottom:WindowUtil.rotation=="horizon"?15:60,top:20})
          .justifyContent(FlexAlign.SpaceBetween)
        }
      }.edgeEffect(EdgeEffect.Spring)
    }
    .opacity(1-(Math.abs(this.positionX/100)))
    .hideTitleBar(true)
    .backgroundColor(Color.Transparent)
    .size({width:'100%',height:'100%'})
    .expandSafeArea([SafeAreaType.SYSTEM])
    .translate({x:`${this.positionX}%`})
    .animation({curve:Personal.springCurve})
    .onShown(()=>{
      this.getUIContext().animateTo({},()=>{
        this.positionX = 0
      })
      setTimeout(()=>{
        this.getUIContext().animateTo({},()=>{
          this.BarOffset = 0
        })
      },50)
    })
    .onHidden(()=>{
      this.getUIContext().animateTo({},()=>{
        if (NavOper.value == NavigationOperation.PUSH) {
          this.positionX = -100
          this.BarOffset = -50
        }else {
          this.positionX = 100
          this.BarOffset = 50
        }
      })
    })
    .onBackPressed(()=>{
      if (this.onBackPress !== undefined) {
        this.onBackPress()
        return true
      }else {
       return false
      }
    })
  }

}

@Extend(Text)
function titleStyle(){
  .fontSize(25)
  .fontWeight(500)
  .maxLines(1)
  .textOverflow({overflow:TextOverflow.Ellipsis})
}

@Extend(SymbolGlyph)
function iconStyle(){
  .fontSize(25)
  .fontWeight(400)
  .fontColor([$r('app.color.AdaptiveTextColor')])
  .borderRadius(25)
  .padding(6.5)
}