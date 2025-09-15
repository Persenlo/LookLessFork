import { common, OpenLinkOptions, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { productViewManager } from '@kit.StoreKit';
import { pasteboard } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';
import { systemShare } from '@kit.ShareKit';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { fileUri } from '@kit.CoreFileKit';
import { uniformTypeDescriptor } from '@kit.ArkData';

export class XAbility{
  // 拉起浏览器
  static startBrowsableAbility(context: common.UIAbilityContext, uri: string): void {
    let want: Want = {
      action: 'ohos.want.action.viewData',
      entities: ['entity.system.browsable'],
      uri: uri
    };
    context.startAbility(want)
      .then(() => {
        console.error('Start browsableAbility successfully.');
      })
      .catch((err: BusinessError) => {
        console.error(`Failed to startAbility. Code: ${err.code}, message: ${err.message}`);
      });
  }

  // 拉起应用市场对应的应用详情界面
  static startAppGalleryDetailAbility(context: common.UIAbilityContext, bundleName: string): void {
    try {
      let want: Want = {
        // action: 'ohos.want.action.appdetail',
        // uri: 'store://appgallery.huawei.com/app/detail?id=' + bundleName, //  bundleName为需要打开应用详情的应用的包名
        parameters: {
          bundleName: bundleName
        }
      };
      productViewManager.loadProduct(context, want, {
        onError: (error: BusinessError) => {
          //hilog.error(0, 'TAG', `loadProduct onError.code is ${error.code}, message is ${error.message}`);
        }
      })
      // context.startAbility(want).then(() => {
      //   console.info('Start Ability successfully.');
      // })
      // .catch((err: BusinessError) => {
      //   console.error(`Failed to startAbility. Code: ${err.code}, message: ${err.message}`);
      // });
    } catch (e) {
    }
  }

  static startEmailAbility(context: common.UIAbilityContext, uri?: string) {
    context.startAbility({
      action: 'ohos.want.action.sendToData',
      uri: uri ? uri : 'mailto:isoneheart@petalmail.com?subject=【像素匠反馈建议】'
    })
  }

  static  startQQGroupAbility(context: common.UIAbilityContext, groupNum: number) {
    let openLinkOptions: OpenLinkOptions = {
      appLinkingOnly: false,
    };
    try {
      context.openLink('mqqapi://card/show_pslcard?src_type=internal&version=1&uin=' + groupNum +
        '&card_type=group&source=qrcode', openLinkOptions)
    } catch (paramError) {
    }
  }

  static startQQPeopleAbility(context: common.UIAbilityContext, peopleNum: number) {
    let openLinkOptions: OpenLinkOptions = {
      appLinkingOnly: false,
    };
    try {
      context.openLink('mqqapi://card/show_pslcard?src_type=internal&version=1&uin='+peopleNum, openLinkOptions)
    } catch (paramError) {
    }
  }

  static copyStrToPasteBoard(copyStr: string) {
    const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, copyStr)
    const systemPasteboard = pasteboard.getSystemPasteboard()
    systemPasteboard.setData(pasteboardData) // 将数据放入剪切板
    systemPasteboard.getData().then((data) => {
      if (data) {
        promptAction.showToast({ message: $r('app.string.copy_success') })
      } else {
        promptAction.showToast({ message: $r('app.string.copy_fail') })
      }
    })
  }

  static shareImage(filePath: string, title: string, thumbnail: Uint8Array, context: common.UIAbilityContext) {
    // 构造ShareData，需配置一条有效数据信息
    // 获取精准的utd类型
    let utdTypeId = utd.getUniformDataTypeByFilenameExtension('.png', utd.UniformDataType.IMAGE);
    let shareData: systemShare.SharedData = new systemShare.SharedData({
      utd: utdTypeId,
      uri: fileUri.getUriFromPath(filePath),
      title: title, // 不传title字段时,显示图片文件名
      // description: '图片描述', // 不传description字段时,显示图片大小
      thumbnail: thumbnail // 优先使用传递的缩略图预览  不传则默认使用原图做预览图
    });
    // 进行分享面板显示
    let controller: systemShare.ShareController = new systemShare.ShareController(shareData);
    controller.show(context, {
      selectionMode: systemShare.SelectionMode.SINGLE,
      previewMode: systemShare.SharePreviewMode.DETAIL,
    }).then(() => {
      console.info('ShareController show success.');
    }).catch((error: BusinessError) => {
      console.error(`ShareController show error. code: ${error.code}, message: ${error.message}`);
    });
  }

  static sharePAP(filePath: string, title: string, thumbnail: Uint8Array, context: common.UIAbilityContext) {
    // 构造ShareData，需配置一条有效数据信息
    // 获取精准的utd类型
    //let utdTypeId = uniformTypeDescriptor.getUniformDataTypeByMIMEType('zip-archive/pap');
    let utdTypeId = utd.getUniformDataTypeByFilenameExtension('.zip', utd.UniformDataType.ZIP_ARCHIVE);
    let shareData: systemShare.SharedData = new systemShare.SharedData({
      utd: utdTypeId,
      uri: fileUri.getUriFromPath(filePath),
      title: title, // 不传title字段时,显示图片文件名
      // description: '图片描述', // 不传description字段时,显示图片大小
      thumbnail: thumbnail // 优先使用传递的缩略图预览  不传则默认使用原图做预览图
    });
    // 进行分享面板显示
    let controller: systemShare.ShareController = new systemShare.ShareController(shareData);
    controller.show(context, {
      selectionMode: systemShare.SelectionMode.SINGLE,
      previewMode: systemShare.SharePreviewMode.DETAIL,
    }).then(() => {
      console.info('ShareController show success.');
    }).catch((error: BusinessError) => {
      console.error(`ShareController show error. code: ${error.code}, message: ${error.message}`);
    });
  }
}