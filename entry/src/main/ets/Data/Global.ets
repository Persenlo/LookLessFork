
@ObservedV2
class _Global{
  @Trace public isOOBE:boolean = false//是否显示过用户引导页

  @Trace public FilesURI:string = ''
  @Trace public ChatRecordURI:string = ''

  public UIcontext?:UIContext

}

let Global:_Global = new _Global()

export default Global