function share(){
  // try {
  //   const img = this.getUIContext().getComponentSnapshot().getSync(this.param.id,{scale:1,waitUntilRenderFinished : true })
  //
  //   const picFile = fs.openSync('/data/storage/el2/base/files/'+'Share.png',fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE|fs.OpenMode.TRUNC)
  //   const Packer = image.createImagePacker()
  //   const packOptions: image.PackingOption = { format:"image/png",quality:100 }
  //   Packer.packToFile(img ,picFile.fd,packOptions,(err)=>{
  //     let data: systemShare.SharedData = new systemShare.SharedData({
  //       utd: uniformTypeDescriptor.UniformDataType.PNG,
  //       uri: fileUri.getUriFromPath('/data/storage/el2/base/files/'+'Share.png')
  //     });
  //     let controller: systemShare.ShareController = new systemShare.ShareController(data);
  //     // 获取UIAbility上下文对象
  //     let context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
  //
  //     controller.show(context, {
  //       previewMode: systemShare.SharePreviewMode.DETAIL,
  //       selectionMode: systemShare.SelectionMode.SINGLE
  //     });
  //   })
  //
  // }catch (err) {
  //   cLog.error(TAG,"分享失败："+JSON.stringify(err))
  // }
}