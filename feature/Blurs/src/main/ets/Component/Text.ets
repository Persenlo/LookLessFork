import { Blurs } from "../Blurs"
import display from "@ohos.display"


@ComponentV2
export struct BlurText{
  @Param text:string = ''
  @Param font:string|undefined = undefined
  @Param fontSize:number = 26
  @Param maxWidth:number|undefined = undefined
  @Param textAlign:TextAlign =TextAlign.Start
  @Param effect:BackgroundEffectOptions = {radius:40,saturation:1.3,brightness:1.4,color:"#34ffffff"}

  @Local private shapes:PathShape[] = []
  private Sizes:Size[] = []
  private textSplit:string[] = []

  private DPI:number = display.getDefaultDisplaySync().densityDPI

  @Monitor("text","font","fontSize")
  onChange(){
    if (this.text == undefined) {
      return
    }
    this.textSplit = []
    const paragraphs = this.text.split("\n")
    paragraphs.forEach((text)=>{
      this.textSplit = this.textSplit.concat(this.toParagraph(text,this.maxWidth))
    })
    this.shapes = []
    this.Sizes = []
    this.textSplit.forEach((str)=>{
      this.shapes?.push(this.toShape(str))
    })
  }

  toParagraph(text:string,max?:number):string[]{
    if (!max) { return [text] }
    const size = this.getUIContext().getMeasureUtils().measureTextSize({
      textContent:text,
      fontSize:`${this.fontSize}vp`,
      letterSpacing:1
    })
    let w = this.getUIContext().px2vp(Number(size.width?.valueOf()))
    if (w < max) {
      return [text]
    }
    //w += this.fontSize*2
    //const extra = Math.ceil((w-max)/this.fontSize)
    //const mutiple = Math.ceil(w/max)
    let sumText = text
    let chunkSize = Math.round(max/this.fontSize)
    const result: string[] = [];
    for (let i = 0; i < sumText.length; i += chunkSize) {
      const endIndex = i + chunkSize;
      let chunk = sumText.substring(i, endIndex > sumText.length ? sumText.length : endIndex);
      result.push(chunk);
    }
    return result;
  }

  toShape(str:string):PathShape{
    //console.log(`text :${str}`)
    const size = this.getUIContext().getMeasureUtils().measureTextSize({
      textContent:str,
      fontSize:`${this.fontSize}vp`,
      letterSpacing:1
    })
    //console.log(`text size:${JSON.stringify(size)}`)
    const width = this.getUIContext().px2vp(Number(size.width?.valueOf())) + Number(size.width?.valueOf())/300 * 5000/this.DPI
    const height = this.getUIContext().px2vp(Number(size.height?.valueOf()))
    this.Sizes.push({width:width,height:height})
    //console.log(`w:${width} h:${height}`)
    return Blurs.getPath(str,0,-(this.fontSize/2.5),this.getUIContext().vp2px(this.fontSize),this.font)
  }

  toAlign(align:TextAlign){
    switch (align){
      case TextAlign.Start  : return HorizontalAlign.Start
      case TextAlign.Center  : return HorizontalAlign.Center
      case TextAlign.End  : return HorizontalAlign.End
      default : return HorizontalAlign.Center
    }
  }

  aboutToAppear(): void {
    this.onChange()
  }

  build() {
    Column({space:3}){
      if (this.text != '' && this.text != undefined){
        ForEach(this.shapes,(shape:PathShape,index:number)=>{
          this.Text(shape,this.Sizes[index])
        },(item:PathShape,index:number)=>{return index.toString()+Date.now().toString()})
      }
    }
    .alignItems(this.toAlign(this.textAlign))
  }

  @Builder
  Text(shape:PathShape,size:Size){
    Column()
      .id(this.text)
      .backgroundEffect(this.effect)
      .shadow(ShadowStyle.OUTER_DEFAULT_XS)
      .clipShape(shape)
      .size({width:size.width,height: size.height - (
        size.height/8
      )})
      .offset({top:size.height - (
        size.height/4 * this.DPI/1000
      ),
        left:(size.width/35)
      })
  }


}