import { fileIo as fs } from '@kit.CoreFileKit'
import { Desktop } from '../Class/Desktop'
import Global from '../Data/Global'
import { DeskCtrl } from '../Class/DeskCtrl'
import { cLog } from '../Util/cLog'

const TAG = "AppInit"

export async function AppInit() {
  const deskPath = Global.FilesURI + "/Desk"
  if (!fs.accessSync(deskPath)) {
    fs.mkdirSync(deskPath)
  }
  const desks = fs.listFileSync(deskPath)
  cLog.info(TAG, `desks: ${JSON.stringify(desks)}`)
  desks.forEach((desk) => {
    const d = new Desktop(false, desk)
    d.updatePreview()
    Global.deskTops.push(d)
  })
  DeskCtrl.deskCurrant = Global.deskTops[0] ?? new Desktop()
  cLog.info(TAG, `desk length: ${Global.deskTops.length}`)
  if (!fs.accessSync(Global.FilesURI + "/App")) {
    fs.mkdirSync(Global.FilesURI + "/App");
  }
}