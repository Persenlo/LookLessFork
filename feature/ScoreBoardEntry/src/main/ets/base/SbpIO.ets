import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { BusinessError, zlib } from '@kit.BasicServicesKit'
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { systemShare } from '@kit.ShareKit';
import { XContext } from './XContext';

export class SbpIO {
  static exportSBP(inFile: string, outFile: string) {
    let options: zlib.Options = {};
    zlib.compressFile(inFile, outFile, options).then((data: void) => {
      console.info('compressFile success, data: ' + JSON.stringify(data));
      return true;
    }).catch((errData: BusinessError) => {
      console.error(`compressFile errCode: ${errData.code}, message: ${errData.message}`);
      return false;
    })
  }

  static async importSBP(inFile: string, outFile: string): Promise<boolean> {
    let flag: boolean = true;
    try {
      fs.mkdirSync(outFile);
    } catch (e) {
    }
    await zlib.decompressFile(inFile, outFile);
    return flag;
  }

  static shareSBP(filePath: string) {
    // 构造ShareData，需配置一条有效数据信息
    // 获取精准的utd类型
    //let utdTypeId = uniformTypeDescriptor.getUniformDataTypeByMIMEType('zip-archive/pap');
    let utdTypeId = utd.getUniformDataTypeByFilenameExtension('.zip', utd.UniformDataType.ZIP_ARCHIVE);
    let shareData: systemShare.SharedData = new systemShare.SharedData({
      utd: utdTypeId,
      uri: fileUri.getUriFromPath(filePath)
    });
    // 进行分享面板显示
    let controller: systemShare.ShareController = new systemShare.ShareController(shareData);
    controller.show(XContext.getAbilityContext(), {
      selectionMode: systemShare.SelectionMode.SINGLE,
      previewMode: systemShare.SharePreviewMode.DETAIL,
    }).then(() => {
      console.info('ShareController show success.');
    }).catch((error: BusinessError) => {
      console.error(`ShareController show error. code: ${error.code}, message: ${error.message}`);
    });
  }
}