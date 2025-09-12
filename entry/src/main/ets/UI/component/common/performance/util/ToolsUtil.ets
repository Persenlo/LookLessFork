import { deviceInfo } from "@kit.BasicServicesKit"
import { photoAccessHelper } from "@kit.MediaLibraryKit"
import { effectKit } from "@kit.ArkGraphics2D"
import { fileUri, statfs } from "@kit.CoreFileKit"
import { image } from "@kit.ImageKit"
import { hidebug } from "@kit.PerformanceAnalysisKit"

export function getDeviceIcon(deviceType: string|undefined = undefined): Resource {
  deviceType = deviceType ?? deviceInfo.deviceType
  switch (deviceType.toUpperCase()) {
    case 'PHONE':
      return $r('sys.symbol.phone_fill_1')
    case 'TABLET':
      return $r('sys.symbol.pad_fill')
    case 'TV':
      return $r('sys.symbol.smartscreen_fill')
    case 'PC':
      return $r('sys.symbol.pc_fill')
    case '2IN1':
      return $r('sys.symbol.pc_fill')
    case 'WATCH':
      return $r('sys.symbol.watch_fill')
    default:
      return $r('sys.symbol.phone_fill_1')
  }
}

export function bytesToMBGB(bytes: number | undefined): string|undefined {
  if (!bytes) {
    return undefined
  }
  try {
    const units = ['B', 'KB', 'MB', 'GB'];
    let unitIndex = 0;
    while (bytes >= 1000 && unitIndex < units.length - 1) {
      bytes /= 1000;
      unitIndex++;
    }
    if (unitIndex === 3 && bytes >= 1000) {
      bytes /= 1000;
    }
    return `${bytes?.toFixed(1)} ${units[unitIndex]}`;
  } catch {
    return undefined
  }
}

export async function selectImage(): Promise<string | undefined> {
  return new Promise<string | undefined>(async (resolve) => {
    let photoPicker = new photoAccessHelper.PhotoViewPicker();
    const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    photoSelectOptions.maxSelectNumber = 1;
    photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE
    photoPicker.select(photoSelectOptions).then((photoSelectResult: photoAccessHelper.PhotoSelectResult) => {
      if (photoSelectResult.photoUris.length > 0) {
        resolve(photoSelectResult.photoUris[0])
      }
      resolve(undefined)
    })
  })
}

export async function getColorFromImage(): Promise<string | undefined> {
  let photoPicker = new photoAccessHelper.PhotoViewPicker();
  const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
  photoSelectOptions.maxSelectNumber = 1;
  photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE
  const result = await photoPicker.select(photoSelectOptions)
  try {
    const imageSource = image.createImageSource(new fileUri.FileUri(result.photoUris[0]).path)
    const pixelMap = imageSource.createPixelMapSync()
    const colorPicker = await effectKit.createColorPicker(pixelMap)
    const rgb = colorPicker.getAverageColor()
    return  '#' + ((1 << 24) + (rgb.red << 16) + (rgb.green << 8) + rgb.blue).toString(16).slice(1).toUpperCase()
  } catch {
    return undefined
  }
}

export function getRAMUsage(): number{
  const info = hidebug.getSystemMemInfo()
  return parseInt((info.totalMem - info.availableMem).toString()) / parseInt((info.totalMem).toString()) * 100
}

export function getROMUsage(): number{
  return (statfs.getTotalSizeSync('/data/storage/el2/base') - statfs.getFreeSizeSync('/data/storage/el2/base')) / statfs.getTotalSizeSync('/data/storage/el2/base') * 100

}