import { DragCorner } from "../components/base/DragCorner"
import { window } from "@kit.ArkUI"
import { AppCtrl } from "../../Class/AppCtrl"
import { ClickType } from "@kit.MediaLibraryKit"
import { common } from "@kit.AbilityKit"
import { SymStd } from "../components/base/SymStd"
import { Personal } from "../../Data/Personal"

@Entry
@ComponentV2
export struct App1 {
  build() {
    Column(){
      AppWindow({
        path:"UI/app/app1",
        icon:$r("app.media.startIcon"),
        title:'app1',
        content:()=>{this.content()}
      })
    }.size({ width: "100%", height: "100%" })
  }

  @Builder
  content(){
    Text("test")
      .fontSize(35)
  }

}

@ComponentV2
export struct AppWindow {
  @Require @Param path:string
  @Require @Param title:string
  @Require @Param icon:Resource

  @BuilderParam content?:()=>void

  @Local w:number = 300
  @Local bar:boolean = false

  sX:number = 0
  sY:number = 0

  oX:number = 0
  oY:number = 0

  dX:number = 0
  dY:number = 0

  timer:number = 0

  window?:window.Window

  aboutToAppear(): void {
    this.window = AppCtrl.map.get(this.path)
  }

  build() {
    RelativeContainer() {
      Column() {
        if (this.content !== undefined){
          this.content()
        }
      }
      .size({ width: "100%", height: "100%" })
      .borderRadius(25)
      .borderWidth(2)
      .backgroundColor(Color.White)
      .borderColor($r("app.color.AdaptiveWB_Color"))
      .alignRules({
        top: { anchor: "__container__", align: VerticalAlign.Top },
        left: { anchor: "__container__", align: HorizontalAlign.Start }
      })

      DragCorner({
        angel: 0,
        radius: 25,
        weight: 10
      })
        .alignRules({
          bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
          right: { anchor: "__container__", align: HorizontalAlign.End }
        })
        .onTouch((event)=>{
          const finger = event.touches[0]
          const l = this.window?.getWindowProperties().windowRect.left??0
          const t = this.window?.getWindowProperties().windowRect.top??0
          const x = Math.abs(this.getUIContext().vp2px(finger.displayX) - l) + 30
          const y = Math.abs(this.getUIContext().vp2px(finger.displayY) - t) + 30
          this.w = Math.max(x,300)
          try {
            this.window?.resize(Math.max(x,300),Math.max(y,350))
          }catch (err) {}
        })

      if (this.w >= 600){
        DecorBar({
          title:this.title,
          path:this.path,
          icon:this.icon
        })
          .alignRules({
            top: { anchor: "__container__", align: VerticalAlign.Top },
            middle: { anchor: "__container__", align: HorizontalAlign.Center }
          })
      }

    if (this.w < 600){
      Row({space:6}){
        if (this.bar){
          // SymStd({
          //   symbol:$r("sys.symbol.arrowshape_up_left_and_arrowshape_down_right"),
          //   type:"small",
          //   fontColor:[Color.White],
          //   OnClick:()=>{
          //     animateToImmediately({duration:300,curve:Personal.springCurve},()=>{
          //       this.bar = false
          //     })
          //   }
          // })
          SymStd({
            symbol:$r("sys.symbol.minus"),
            type:"small",
            fontColor:[Color.White],
            OnClick:()=>{
              AppCtrl.map.get(this.path)?.minimize()
              animateToImmediately({duration:300,curve:Personal.springCurve},()=>{
                this.bar = false
              })
            }
          })
          SymStd({
            symbol:$r("sys.symbol.xmark"),
            fontColor:[Color.White],
            type:"small",
            OnClick:()=>{
              AppCtrl.map.get(this.path)?.destroyWindow()
              AppCtrl.map.delete(this.path)
              animateToImmediately({duration:300,curve:Personal.springCurve},()=>{
                this.bar = false
              })
            }
          })
        }
      }
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .focusable(true)
      .focusOnTouch(true)
      .size(this.bar?{width:100,height:35}:{width:70,height:8})
      .margin(7)
      .systemBarEffect()
      .clip(true)
      .borderRadius(this.bar?18:4)
      .alignRules({
        top: { anchor: "__container__", align: VerticalAlign.Top },
        middle: { anchor: "__container__", align: HorizontalAlign.Center }
      })
      .onBlur(()=>{
        animateToImmediately({duration:300,curve:Personal.springCurve},()=>{
          this.bar = false
        })
      })
      .onTouch((event)=>{
        if (event.type == TouchType.Down) {
          this.sX = this.getUIContext().vp2px(event.touches[0].displayX)
          this.sY = this.getUIContext().vp2px(event.touches[0].displayY)

          this.dX = this.window?.getWindowProperties().windowRect.left??0
          this.dY = this.window?.getWindowProperties().windowRect.top??0

          this.timer = Date.now()

          return
        }
        if (event.type == TouchType.Up){
          if (Date.now() - this.timer < 500 && this.bar == false && this.w < 600) {
            animateToImmediately({duration:300,curve:Personal.springCurve},()=>{
              this.bar = true
            })
            setTimeout(()=>{
              animateToImmediately({duration:300,curve:Personal.springCurve},()=>{
                this.bar = false
              })
            },3000)
          }
        }
        this.oX = this.getUIContext().vp2px(event.touches[0].displayX) - this.sX
        this.oY = this.getUIContext().vp2px(event.touches[0].displayY) - this.sY
        try {
          this.window?.moveWindowTo(
            this.dX + this.oX,
            this.dY + this.oY
          )
        }catch (err) {}
      })
    }


    }
    .size({ width: "100%", height: "100%" })
    .padding(10)
    .backgroundColor(Color.Transparent)
  }
}

@ComponentV2
struct DecorBar {
  @Require @Param path:string
  @Require @Param title:string
  @Require @Param icon:Resource

  @Local isTop: boolean = false
  @Local isHover: boolean = false
  isClicked: boolean = false
  max:boolean = false

  sX:number = 0
  sY:number = 0

  oX:number = 0
  oY:number = 0

  dX:number = 0
  dY:number = 0

  window?:window.Window


  aboutToAppear(): void {
    this.window = AppCtrl.map.get(this.path)
  }

  click() {
    if (this.isClicked) {
      try {
        if (this.max) {
          AppCtrl.map.get(this.path)?.recover()
          this.max = false
        } else {
          AppCtrl.map.get(this.path)?.maximize()
          this.max = true
        }
      } catch {
      }
      this.isClicked = false
    } else {
      this.isClicked = true
      setTimeout(() => {
        this.isClicked = false
      }, 300)
    }
  }

  build() {
    Stack() {
      Flex({
        justifyContent: FlexAlign.SpaceBetween,
        alignItems: ItemAlign.Center
      }) {
        Row({ space: 10 }) {
            Image(this.icon).size({ height: 20, width: 20 }).borderRadius(5).draggable(false)
            Text(this.title).fontSize(16).fontWeight(FontWeight.Medium)
        }.hitTestBehavior(HitTestMode.Transparent)

        Row({ space: 10 }) {
          // DecorBarButton({
          //   //置顶
          //   symbol: this.isTop ? $r('sys.symbol.pin_fill') : $r('sys.symbol.pin'),
          //   symbolColor: $r('sys.color.font'),
          //   symbolColorSelected: $r('sys.color.font'),
          //   buttonColorSelected: $r('sys.color.comp_background_tertiary'),
          //   symbolSize: 20,
          //   buttonSize: 30
          // })
          //   .onClick(() => {
          //     AppCtrl.map.get(this.path)?.setWindowTopmost(!this.isTop)
          //     this.isTop = !this.isTop
          //   })


          // DecorBarButton({
          //   //最大化
          //   symbol: this.max ?
          //     $r('sys.symbol.arrow_down_right_and_arrow_up_left') : $r('sys.symbol.arrow_up_left_and_arrow_down_right'),
          //   symbolColor: $r('sys.color.font'),
          //   symbolColorSelected: $r('sys.color.font'),
          //   buttonColorSelected: $r('sys.color.comp_background_tertiary'),
          //   symbolSize: 17,
          //   buttonSize: 30
          // })
          //   .onClick(() => {
          //     try {
          //       if (this.max) {
          //         AppCtrl.map.get(this.path)?.recover()
          //         this.max = false
          //       } else {
          //         AppCtrl.map.get(this.path)?.maximize()
          //         this.max = true
          //       }
          //     } catch {
          //     }
          //   })

          DecorBarButton({
            //最小化
            symbol: $r('sys.symbol.line'),
            symbolColor: $r('sys.color.font'),
            symbolColorSelected: $r('sys.color.font'),
            buttonColorSelected: $r('sys.color.comp_background_tertiary'),
            symbolSize: 19,
            buttonSize: 30
          })
            .onClick(() => {
              try {
                AppCtrl.map.get(this.path)?.minimize()
              } catch {
              }
            })

          DecorBarButton({
            //关闭
            symbol: $r('sys.symbol.xmark'),
            symbolColor: $r('sys.color.warning'),
            symbolColorSelected: Color.White,
            buttonColorSelected: $r('sys.color.warning'),
            symbolSize: 20,
            buttonSize: 30
          })
            .onClick(() => {
              AppCtrl.map.get(this.path)?.destroyWindow()
              AppCtrl.map.delete(this.path)
            })
        }
        .onClick(() => {
          if(this.isHover) return
          this.click()
        })
        .onMouse((event) => {
          if (event.button == MouseButton.Left && event.action == MouseAction.Press) {
            this.click()
          }
        })
        .onHover((event)=>{
          this.isHover = event
        })
      }
      .hitTestBehavior(HitTestMode.Transparent)
      .size({ width: '100%', height: 36 })
      .padding({ left: 20, right: 20 })
    }
    .hitTestBehavior(HitTestMode.Transparent)
    .onTouch((event)=>{
      if (event.type == TouchType.Down) {
        this.sX = this.getUIContext().vp2px(event.touches[0].displayX)
        this.sY = this.getUIContext().vp2px(event.touches[0].displayY)

        this.dX = this.window?.getWindowProperties().windowRect.left??0
        this.dY = this.window?.getWindowProperties().windowRect.top??0

        return
      }
      this.oX = this.getUIContext().vp2px(event.touches[0].displayX) - this.sX
      this.oY = this.getUIContext().vp2px(event.touches[0].displayY) - this.sY
      try {
        this.window?.moveWindowTo(
          this.dX + this.oX,
          this.dY + this.oY
        )
      }catch (err) {}
    })
  }
}


@ComponentV2
struct DecorBarButton {
  @Param @Require buttonSize: number
  @Param @Require symbol: Resource
  @Param @Require symbolColor: ResourceStr | Color
  @Param @Require symbolSize: number
  @Param @Require symbolColorSelected: ResourceStr | Color
  @Param @Require buttonColorSelected: ResourceStr | Color
  @Local isHover: boolean = false

  build() {
    Button({ type: ButtonType.Normal, stateEffect: false }) {
      SymbolGlyph(this.symbol)
        .fontSize(this.symbolSize)
        .fontColor([this.isHover ? this.symbolColorSelected : this.symbolColor])
        .translate({ z: this.isHover ? 50 : 0 })
    }
    .size({ width: this.buttonSize, height: this.buttonSize })
    .borderRadius(this.buttonSize / 8)
    .backgroundColor(this.isHover ? this.buttonColorSelected : Color.Transparent)
    .onHover((isHover) => {
      animateToImmediately({ duration: 200, curve: Curve.Ease }, () => this.isHover = isHover)
    })
    .onTouch((event) => {
      if (event.type == TouchType.Down) {
        animateToImmediately({ duration: 200, curve: Curve.Ease }, () => this.isHover = true)
      } else if (event.type == TouchType.Up || event.type == TouchType.Cancel) {
        setTimeout(() => {
          animateToImmediately({ duration: 200, curve: Curve.Ease }, () => this.isHover = false)
        }, 100)
      }
    })
  }
}