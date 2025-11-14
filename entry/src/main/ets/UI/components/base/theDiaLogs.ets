export interface ConfirmDialog_BuilderParam{
  operation:string,
  yesFunc:Function,
  notFunc:Function,
  Symbol?:Resource,
  item?:string
}

@Builder
export function ConfirmDialog_Builder(param:ConfirmDialog_BuilderParam){
  Column(){
    Text(){
      Span('是否'+param.operation+' ')

      if (Symbol != undefined) {
        SymbolSpan(param.Symbol)
          .fontWeight(400)
      }

      if (param.item != undefined) {
        Span(param.item)
      }

      Span('？')
    }.fontSize(21)

    Row(){
      Text('确定')
        .fontSize(18)
        .fontColor(Color.Blue)
        .onClick(()=>{param.yesFunc()})

      Text('取消')
        .fontSize(18)
        .fontColor(Color.Red)
        .onClick(()=>{param.notFunc()})
    }
    .width('80%')
    .padding(5)
    .margin({top:20})
    .justifyContent(FlexAlign.SpaceBetween)

  }
  .padding(20)
}


export interface LoadingDialog_BuilderParam{
  Tip:string
  color?:ResourceColor
}

@Builder
export function LoadingDialog_Builder(param:LoadingDialog_BuilderParam){
  Row(){

    Text(){
      Span(param.Tip+'  ')
    }.fontSize(20)

    LoadingProgress()
      .color(param.color == undefined? Color.Black : param.color )
      .size({width:25,height:25})

  }
  .padding(20)
  .width('80%')
}