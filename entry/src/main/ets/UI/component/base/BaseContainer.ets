import { cLog } from "../../../Util/cLog"

const TAG = "BaseContainer"
@ComponentV2
export struct BaseContainer{
  @BuilderParam content?:()=>void

  build() {
    Row(){
      if (this.content !== undefined){
        this.content()
      }
    }
    .gesture(
      LongPressGesture({ repeat: true })
      // 由于repeat设置为true，长按动作存在时会连续触发，触发间隔为duration（默认值500ms）
        .onAction((event: GestureEvent) => {
          if (event && event.repeat) {
            cLog.detail(TAG,"LongPress")
          }
        })
        // 长按动作一结束触发
        .onActionEnd((event: GestureEvent) => {
          cLog.detail(TAG,"LongPress End")
        })
    )
  }
}

//class BaseModifier