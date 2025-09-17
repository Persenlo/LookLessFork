import { Dot } from '../Definition/base/Point'
import { fileIo as fs } from '@kit.CoreFileKit'
import { JSON } from '@kit.ArkTS'
import { NodeCtrl } from './NodeCtrl'
import { AlbumParam } from '../UI/component/background/album'
import { LiquidFlowParam } from '../UI/component/background/liquidFlow'

@ObservedV2
export class BackGround{
  @Trace pictures:string[] = []
  @Trace node:NodeCtrl = new NodeCtrl(new LiquidFlowParam())

  constructor(path?:string,json?:object) {
    if (path==undefined){ return }
    if (!fs.accessSync(path+"Pictures")) {
      fs.mkdirSync(path+"Pictures",true)
    }
    const pics = fs.listFileSync(path+"Pictures")
    pics.forEach((pic)=>{
      this.pictures.push(path+"Pictures/"+pic)
    })

    if (json != undefined) {
      this.node = NodeCtrl.fromJson(json)
    }

  }

  toJson(){
    return this.node.toJson()
  }

}