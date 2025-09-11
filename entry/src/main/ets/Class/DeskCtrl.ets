import { Desktop } from './Desktop'
import { ImageUtil } from "../Util/imageUtil"
import Global from '../Data/Global'
import { cLog } from '../Util/cLog'
import image from '@ohos.multimedia.image'

const TAG = "DeskCtrl"

@ObservedV2
export class DeskCtrl{
  @Trace static deskCurrant:Desktop = new Desktop(true)

  static updatePreview(uiComtext:UIContext): image.PixelMap{
    cLog.detail(TAG,`updatePreview id:${DeskCtrl.deskCurrant.id}`)
    const path = `${Global.FilesURI}/Desk/${DeskCtrl.deskCurrant.id}/`
    DeskCtrl.deskCurrant.Preview = ImageUtil.saveComponentSnapshot(uiComtext,"view"+DeskCtrl.deskCurrant.id,path,'Preview')
    return DeskCtrl.deskCurrant.Preview
  }
}