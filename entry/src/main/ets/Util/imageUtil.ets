import { fileIo as fs } from '@kit.CoreFileKit'
import image from '@ohos.multimedia.image'

namespace ImageUtil{

  export function saveComponentSnapshot(uiContext:UIContext,ComponentID:string,savePath:string,fileName:string){
      const img = uiContext.getComponentSnapshot().getSync(ComponentID,{scale:1,waitUntilRenderFinished : true })

      const picFile = fs.openSync(`${savePath}${fileName}.png`,fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE|fs.OpenMode.TRUNC)
      const Packer = image.createImagePacker()
      const packOptions: image.PackingOption = { format:"image/png",quality:100 }
      Packer.packToFile(img ,picFile.fd,packOptions,(err)=>{
        // let data: systemShare.SharedData = new systemShare.SharedData({
        //   utd: uniformTypeDescriptor.UniformDataType.PNG,
        //   uri: fileUri.getUriFromPath('/data/storage/el2/base/files/'+'Share.png')
        // });
        // let controller: systemShare.ShareController = new systemShare.ShareController(data);
        // // 获取UIAbility上下文对象
        // let context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
        //
        // controller.show(context, {w
        //   previewMode: systemShare.SharePreviewMode.DETAIL,
        //   selectionMode: systemShare.SelectionMode.SINGLE
        // });
      })

  }

}