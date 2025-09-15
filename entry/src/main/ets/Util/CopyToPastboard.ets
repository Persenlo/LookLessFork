import { pasteboard } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';

export async function  CopyToPasteboard(str:string){
  let t2 = pasteboard.createData('text/plain',str);
  let u2 = pasteboard.getSystemPasteboard();
  await u2.setData(t2).then((data) => {
    promptAction.showToast({
      message: '复制成功：'+str.slice(0,10)+( str.length > 10? '...' : '')
    });
  }).catch((err:Error) => {
    promptAction.showToast({
      message: '复制出错'
    });
  });
}