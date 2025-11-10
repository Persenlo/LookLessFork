import { worker } from '@kit.ArkTS'
import { archiveLib } from '@mysoft/archive';
import { BusinessError, zlib } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';

export namespace portUtil{

  function imPort(){

  }

  export function decompress(path: string|undefined) {
    if (!path) return
    try {
      //fs.mkdirSync(path + '_decompress/')
    } catch {
    }
    archiveLib.decompress(path, path + '_decompress/').then((error) => {
      if (error.code == 0) {
      } else {
        zlib.decompressFile(path, path + '_decompress/', (error1: BusinessError) => {
          if (error1 == null) {
            //getFileList(path + '_decompress/')
          } else {
              promptAction.showToast({message:"导入失败"})//showToast($r('app.string.fail'))
            try {
              //fs.rmdirSync(path + '_decompress/')
            } catch {}
          }
        })
      }
    })
  }

  export async function compress( path: string, aimPath: string){
    const workerInstance: worker.ThreadWorker = new worker.ThreadWorker('entry/ets/workers/CompressWorker.ets')
    workerInstance.postMessage([ path, aimPath, 'zip'])
    workerInstance.onmessage = ((message) => {
      if(message.data == 'finish'){
      }else{
      }
    })
    workerInstance.onerror = (() => {

    })
  }


}