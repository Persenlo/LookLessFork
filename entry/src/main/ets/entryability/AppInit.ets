import { fileIo as fs } from '@kit.CoreFileKit'
import { Desktop } from '../Class/Desktop'
import Global from '../Data/Global'
import { DeskCtrl } from '../Class/DeskCtrl'
import { cLog } from '../Util/cLog'
import neoPreferencesUtil from '../Util/PreferanceUtil'
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import WindowUtil from '../Util/WindowUtil'
import display from '@ohos.display'

const TAG = "AppInit"

export async function AppInit(context:UIContext) {
  try {
    cLog.info(TAG,`DPI: ${display.getDefaultDisplaySync().densityDPI}`)

    await neoPreferencesUtil.localPreferences(context.getHostContext() as common.Context,"LookLess")
    Global.isOOBE = await neoPreferencesUtil.getPreferencesValue("LookLess","OOBE",false) as boolean

    const deskPath = Global.FilesURI + "/Desk"
    if (!fs.accessSync(deskPath)) {
      fs.mkdirSync(deskPath)
    }
    const desks = fs.listFileSync(deskPath)
    cLog.info(TAG, `desks: ${JSON.stringify(desks)}`)
    desks.forEach((desk) => {
     try {
       const d = new Desktop(false, desk)
       d.updatePreview()
       Global.deskTops.push(d)
     }catch (err) {
       cLog.error(TAG,`${desk} 初始化失败: ${JSON.stringify(err)}`)
     }
    })
    if (Global.deskTops.length < 1 ){
      const d = new Desktop()
      d.size.width = Math.floor(context.px2vp(display.getDefaultDisplaySync().width) / 50) - 1;
      d.size.height = Math.floor(context.px2vp(display.getDefaultDisplaySync().height) / 50) - 1;
      d.save()
      Global.deskTops.push(d)
      DeskCtrl.deskCurrant = d
    }else {
      DeskCtrl.deskCurrant = Global.deskTops[0]
    }


    cLog.info(TAG, `desk length: ${Global.deskTops.length}`)
    if (!fs.accessSync(Global.FilesURI + "/App")) {
      fs.mkdirSync(Global.FilesURI + "/App");
    }



  }catch (err) {
    cLog.fatal(TAG,JSON.stringify(err))
  }
}