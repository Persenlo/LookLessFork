import { Dot } from '../Definition/base/Point'
import { fileIo as fs } from '@kit.CoreFileKit'
import { JSON } from '@kit.ArkTS'

@ObservedV2
export class BackGround{
  @Trace pictures:string[] = []
  @Trace color:string = '#ff000000'
  @Trace offset:Dot.Point = {x:0,y:0}
  @Trace scale:number = 1

  constructor(path:string,jsonStr?:string) {
    if (!fs.accessSync(path+"Pictures")) {
      fs.mkdirSync(path+"Pictures",true)
    }
    const pics = fs.listFileSync(path+"Pictures")
    pics.forEach((pic)=>{
      this.pictures.push(path+"Pictures/"+pic)
    })

    if (jsonStr != undefined) {
      const json = JSON.parse(jsonStr) as object
      this.color = json["color"]
      this.offset = json["offset"]
      this.scale = json["scale"]
    }

  }

  toJson(){
    const json = JSON.parse("{}") as object
    json["color"] = this.color
    json["offset"] = this.offset
    json["scale"] = this.scale
    return JSON.stringify(json)
  }

}