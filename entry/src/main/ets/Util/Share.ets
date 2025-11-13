import { fileIo as fs ,fileUri} from '@kit.CoreFileKit'
import { application } from "@kit.AbilityKit"
import zlib from "@ohos.zlib"
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { common, ConfigurationConstant } from "@kit.AbilityKit"
import { systemShare } from "@kit.ShareKit"
import Global from '../Data/Global';
import { DeskCtrl } from '../Class/DeskCtrl';
import { cLog } from './cLog';

const TAG = "Share"

export function shareDesk(context:common.UIAbilityContext){
  try {
    const inP = Global.FilesURI+"/Desk/"+DeskCtrl.deskCurrant.id.toString()
    const outP = application.getApplicationContext().tempDir+"/壁纸"+DeskCtrl.deskCurrant.id.toString()
    zlib.compressFile(inP,outP,{},()=>{
      try {
        let data: systemShare.SharedData = new systemShare.SharedData({
          utd: utd.UniformDataType.ZIP_ARCHIVE,
          uri: fileUri.getUriFromPath(outP+".zip"),
          thumbnailUri:fileUri.getUriFromPath(inP+"/Preview.png")
        });
        let controller: systemShare.ShareController = new systemShare.ShareController(data);
        // 获取UIAbility上下文对象

        controller.show(context, {
          previewMode: systemShare.SharePreviewMode.DETAIL,
          selectionMode: systemShare.SelectionMode.SINGLE
        });

        cLog.detail(TAG,Global.FilesURI+"/Desk/"+DeskCtrl.deskCurrant.id.toString()+"\n"+application.getApplicationContext().tempDir+"/"+DeskCtrl.deskCurrant.id.toString())
      }catch (err) {
        cLog.error(TAG,"分享失败："+JSON.stringify(err))
      }
    })
  }catch (err) {
    cLog.error(TAG,"分享失败："+JSON.stringify(err))
  }
}