import { BusinessError } from '@ohos.base';
import picker from '@ohos.file.picker';

export class GetFile {
  public static async getImagePath(): Promise<string> {
    let DocumentSelectOptions = new picker.DocumentSelectOptions();
    let documentPicker = new picker.DocumentViewPicker();
    DocumentSelectOptions.fileSuffixFilters = ['.png', '.jpg', '.jpeg', '.tiff', '.tif', '.webp'];
    DocumentSelectOptions.maxSelectNumber = 1;
    let uri: string = '';
    try {
      const uris: string[] = await documentPicker.select(DocumentSelectOptions);
      if (uris.length === 0) {
        // 用户没有选择任何文件
        return '';
      }
      uri = uris[0];
      return uri;
    } catch (error) {
      let err: BusinessError = error as BusinessError;
      console.error(`调用 documentPicker.select 失败，错误代码是 ${err.code}，错误信息是${err.message}`);
      return '';
    }
  }

  public static getFileFormat(uri: string): string {
    if (!uri) {
      return 'pap';
    }
    let format = '';
    for (let i = uri.length - 1; i >= 0; i--) {
      if (uri[i] === '.') {
        format = uri.slice(i + 1);
        break;
      }
    }
    return format;
  }

  public static getFileName(uri: string) {
    const filename = uri.split(/[\\/]/).pop() as string;
    const lastDotIndex = filename.lastIndexOf('.');
    return (lastDotIndex > 0)  // 确保不是隐藏文件或没有扩展名
      ? filename.slice(0, lastDotIndex)
      : filename;
  }

  static splitFilePath(fullPath: string): string[] {
    // 统一处理不同操作系统的路径分隔符
    const normalizedPath = fullPath.replace(/\\/g, '/');

    // 查找最后一个分隔符的位置
    const lastSlashIndex = normalizedPath.lastIndexOf('/');

    if (lastSlashIndex === -1) {
      // 没有找到分隔符，整个字符串都是文件名
      return ['', fullPath]
    }

    // 拆分路径和文件名
    const path = fullPath.substring(0, lastSlashIndex);
    const fileName = fullPath.substring(lastSlashIndex + 1);

    return [path, fileName];
  }
}

