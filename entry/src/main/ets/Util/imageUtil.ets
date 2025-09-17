import { fileIo as fs } from '@kit.CoreFileKit'
import image from '@ohos.multimedia.image'
import { cLog } from './cLog'
import WindowUtil from './WindowUtil'
import { photoAccessHelper } from '@kit.MediaLibraryKit'
import { promptAction } from '@kit.ArkUI'

const TAG = "ImageUtil"

export namespace ImageUtil{

  export function saveComponentSnapshot(uiContext:UIContext,ComponentID:string,savePath:string,fileName:string){
  try {
    cLog.detail(TAG,`saveComponentSnapshot Dtart`)
    const img = uiContext.getComponentSnapshot().getSync(ComponentID,{scale:1,waitUntilRenderFinished : true })
    const picFile = fs.openSync(`${savePath}${fileName}.png`,fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE|fs.OpenMode.TRUNC)
    const Packer = image.createImagePacker()
    const packOptions: image.PackingOption = { format:"image/png",quality:5 }
    Packer.packToFile(img ,picFile.fd,packOptions,()=>{
      Packer.release()
    })
    cLog.detail(TAG,`saveComponentSnapshot Done`)
    return img
  }catch (err) {
    cLog.error(TAG,JSON.stringify(err))
    return image.createPixelMapSync({size:{width:1,height:1}})
  }
  }

  export function getPixelMap(path:string){
    const is =image.createImageSource(path)
    const info = is.getImageInfoSync()
    const pix =  is.createPixelMapSync({
      desiredSize:{width:info.size.width,height:info.size.height}
    })
    return pix
  }

  export function getThumbnail(path:string){
    const is =image.createImageSource(path)
    const info = is.getImageInfoSync()
    const pix =  is.createPixelMapSync({
      desiredSize:{width:info.size.width,height:info.size.height}
    })
    pix.scaleSync(2,2)
    return pix
  }

  export async function savePixelMap2Png(colors:image.PixelMap,savePath:string,fileName:string){
    const picFile = fs.openSync(`${savePath}${fileName}.png`,fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE|fs.OpenMode.TRUNC)
    const Packer = image.createImagePacker()
    const packOptions: image.PackingOption = { format:"image/png",quality:5 }
    await Packer.packToFile(colors ,picFile.fd,packOptions)
    Packer.release()
  }

  export async function get5ImagesFromPicker(savePath:string,callBack:(filePath?:string[],err?:Error)=>void){
    try {
      let PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      PhotoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      PhotoSelectOptions.maxSelectNumber = 5;
      PhotoSelectOptions.isEditSupported = true;
      PhotoSelectOptions.isPreviewForSingleSelectionSupported = true;
      PhotoSelectOptions.isSearchSupported = true;
      PhotoSelectOptions.subWindowName = '获取壁纸';

      let photoPicker = new photoAccessHelper.PhotoViewPicker();
      const PhotoSelectResult = await photoPicker.select(PhotoSelectOptions)
      promptAction.showToast({message:"导入中..."})
      const photos = PhotoSelectResult.photoUris.slice(0,5)
      const paths:string[] = []
      photos.forEach((photoUri)=>{
        const image = fs.openSync(photoUri,fs.OpenMode.READ_ONLY)
        const buffer = new ArrayBuffer(fs.statSync(image.fd).size)
        fs.readSync(image.fd,buffer)
        const path = `${savePath}${Date.now().toString()}.${photoUri.split(".")[1]}`
        paths.push(path)
        const pic = fs.openSync(path,fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE)
        fs.writeSync(pic.fd,buffer)
        cLog.info(TAG,`getImageFromPicker success: ${path}`)
      })
      callBack(paths)
    }catch (err) {
      cLog.info(TAG,`getImageFromPicker failed: ${JSON.stringify(err)}`)
      callBack(undefined,err)
    }
  }

}