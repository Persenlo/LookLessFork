import { curves, promptAction } from "@kit.ArkUI"
import PathSack from "../../../Data/PathSatck"
import Show from "../../../Data/Show"
import backgroundBlurModifier from "../../effects/backGroundEffect"
import { SymStd } from "./SymStd"
import { deviceInfo } from "@kit.BasicServicesKit"
import { cLog } from "../../../Util/cLog"
import WindowUtil from "../../../Util/WindowUtil"

const TAG = "NavAni"

/**
 * 此类用于传递页面栈操作（PUSH，POP，REPLACE等）
 */
@ObservedV2
class NavOper{
  @Trace static value:number = 0
}

export interface MenuParam{
  icon:Resource
  onClick:()=>void
}

@ComponentV2
export struct NavBase{
  @Param pageStack: NavPathStack = new NavPathStack()
  @Param title:string = ''
  @Param menu:MenuParam[] = []
  @Param isClose:boolean = true
  @Param transparent:boolean = false

  @Local positionX:number = 0
  @Local BarOffset:number = 0

  @Event onClose:()=>void = ()=>{
    Show.Sheet = false
    PathSack.Main.clear(true)
  }

  @BuilderParam content?:()=>void

  aboutToAppear(): void {
    this.pageStack.setInterception({
      willShow:(from,to,operation)=>{
        cLog.detail(TAG,`${this.pageStack.getParamByIndex(this.pageStack.size()-1)}  `+JSON.stringify(operation))
        NavOper.value = operation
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
      Column(){
        Row(){
          Text(this.title)
            .titleStyle()


          Row({space:10}){
            ForEach(this.menu,(theParam:MenuParam)=>{
              SymStd({
                symbol:theParam.icon,
                OnClick:theParam.onClick
              })
            })

           if (this.isClose){
             SymStd({
               symbol:$r('sys.symbol.xmark'),
               OnClick:this.onClose
             })
           }
          }

        }
        .padding({left:25,right:20,top:8} )
        .size({width:'100%',height: 60 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)
        .offset({left:`${this.BarOffset}%`})
        .animation({curve:curves.springMotion(0.500,0.625)})

        if (this.content !== undefined){
          this.content()
        }
      }
      .opacity(1-(Math.abs(this.positionX/100)))
      .translate({x:`${this.positionX}%`})
      .size({width:'100%',height:'100%'})
      .expandSafeArea([SafeAreaType.SYSTEM])
      .animation({curve:curves.springMotion(0.500,0.625)})
    }
    .hideTitleBar(true)
    .size({width:'100%',height:'100%'})
    .expandSafeArea([SafeAreaType.SYSTEM])
    .mode(NavigationMode.Stack)
    .attributeModifier(this.transparent?undefined:backgroundBlurModifier)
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
export struct NavDes{
  @Param title:string = ''
  @Param menu:MenuParam[] = []

  @BuilderParam content?:()=>void

  @Local positionX:number = 100
  @Local BarOffset:number = 50

  @Event onBackPress:()=>boolean = ()=>{
    PathSack.Main.pop()
    return false
  }
  @Event onClose:()=>void = ()=>{
  Show.Sheet = false
  PathSack.Main.clear(true)
}


  aboutToAppear(): void {
    setTimeout(()=>{
      this.getUIContext().animateTo({}, ()=>{
        this.BarOffset = 0
      })
    },30)


  }

  build() {
    NavDestination(){
      Row(){
        Row(){
          //返回按钮
          SymStd({
            symbol:$r('sys.symbol.chevron_left'),
            OnClick:()=>{
              this.onBackPress()
            }
          })

          Text(this.title)
            .titleStyle()
        }

        Row({space:10}){
          ForEach(this.menu,(theParam:MenuParam)=>{
            SymStd({
              symbol:theParam.icon,
              OnClick:theParam.onClick
            })
          })

          //关闭按钮
          SymStd({
            symbol:$r('sys.symbol.xmark'),
            OnClick:this.onClose
          })
        }

      }
      .padding({left:20,right:20,top:8})
      .size({width:'100%',height:60})
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.SpaceBetween)
      .offset({left:`${this.BarOffset}%`})
      .animation({curve:curves.springMotion(0.500,0.625)})

      if (this.content !== undefined){
        this.content()
      }
    }
    .opacity(1-(Math.abs(this.positionX/100)))
    .padding({bottom:60})
    .hideTitleBar(true)
    .backgroundColor(Color.Transparent)
    .size({width:'100%',height:'100%'})
    .expandSafeArea([SafeAreaType.SYSTEM])
    .translate({x:`${this.positionX}%`})
    .animation({curve:curves.springMotion(0.500,0.625)})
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


@ComponentV2
export struct Nav{
  @Param Title:string = ""
  @Param pageStack: NavPathStack = new NavPathStack()
  @Param menu:MenuParam[] = []

  @BuilderParam Content?:()=>void
  @BuilderParam PlaceHolder?:()=>void

  @Event onClose:()=>void = ()=>{
    Show.Sheet = false
    PathSack.Main.clear(true)
  }

  build() {
    if (WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone"){
      NavBase({
        pageStack:this.pageStack,
        title:this.Title,
        content:this.Content,
        menu:this.menu,
        onClose:this.onClose
      })
    }else {
      Row(){
        NavBase({
          title:this.Title,
          content:this.Content,
          isClose:false,
          transparent:true
        })
          .size({width:"35%",height:"100%"})

        NavBase({
          pageStack:this.pageStack,
          content:this.PlaceHolder,
          menu:this.menu,
          onClose:this.onClose,
          transparent:true
        })
          .layoutWeight(1)
      }
      .size({width:"100%",height:"100%"})
      .attributeModifier(backgroundBlurModifier)
    }
  }
}

@Extend(Text)
function titleStyle(){
  .fontSize(25)
  .fontWeight(500)
  .maxLines(1)
  .margin({left:10})
  .textOverflow({overflow:TextOverflow.Ellipsis})
}