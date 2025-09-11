import { Desktop } from "../Class/Desktop"
import application from "@ohos.app.ability.application"

@ObservedV2
class _Global{
  @Trace public isOOBE:boolean = false//是否显示过用户引导页

  @Trace public FilesURI:string = application.getApplicationContext().filesDir//'/data/storage/el2/base/files/'

  public UIcontext?:UIContext

  @Trace public deskTops:Desktop[] = []

}

let Global:_Global = new _Global()

export default Global