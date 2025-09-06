import { PathShape } from "@ohos.arkui.shape"
import Show from "../../../Data/Show"
import { cLog } from "../../../Util/cLog"
import { DragCorner } from "./DragCorner"

const TAG = 'ForeDrag'
@ComponentV2
export struct ForeDrag{
  @Param Show:boolean = true
  @Local Scale:number = 1
  @Local _Show:boolean = true

  aboutToAppear(): void {
    this.onChange()
  }

  @Monitor("Show")
  onChange(){
    if(this.Show){
      this._Show = true
    }else {
      setTimeout(()=>{
        if(!this.Show){
          this._Show = false
        }
      },200)
    }
  }

  build() {
    if(this._Show) {
      Column(){
        DragCorner({
          angel: 0,
          radius:25
        })
      }
      .size({width:"100%",height:"100%"})
      .alignItems(HorizontalAlign.End)
      .justifyContent(FlexAlign.End)
      .hitTestBehavior(HitTestMode.Transparent)
      .opacity(this.Show ? 1 : 0)
      .animation({
        duration:300,
        curve: Curve.Friction,
      })
    }
  }
}



