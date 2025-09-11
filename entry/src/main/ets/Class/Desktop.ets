import { TextTimeParam } from "../UI/component/common/time"
import { NodeCtrl } from "./NodeCtrl"
import { cLog } from "../Util/cLog"
import { componentUtils, promptAction } from "@kit.ArkUI"
import { Dot } from "../Definition/base/Point"
import { BackGround } from "./BackGround"
import Global from "../Data/Global"
import { fileIo as fs } from '@kit.CoreFileKit'
import { NodeParam, ParamInstance } from "./NodeParam"
import { DragCtrl } from "../UI/component/DragLayer"
import { JSON } from "@kit.ArkTS"
import { ImageUtil } from "../Util/imageUtil"
import { photoAccessHelper } from "@kit.MediaLibraryKit"

const TAG = "Desktop"

@ObservedV2
export class Desktop{
  public rectangle:componentUtils.ComponentInfo|undefined
  public path:string = ''

  id:string = `desk${Date.now()}`
  @Trace public name:string = 'desk'
  @Trace public size:Size = { width: 0, height: 0 }
  @Trace public background:BackGround = new BackGround()
  @Trace public Preview?:PixelMap


  @Trace nodes: Array<NodeCtrl |undefined> = [
    new NodeCtrl(new TextTimeParam()),
    //new DragMenus_NodeCtrl(new MenusParam()),
    //new Live2DNodeCtrl(new Live2DParam()),
  ]

  constructor(toAwait?:boolean,ID?:string) {
    if (toAwait == true) { return }
    if (ID != undefined) { this.id = ID }
    //return
    const path = `${Global.FilesURI}/Desk/${this.id}/`
    this.path = path
    if ( ! fs.accessSync(path+'desk')) {
      this.save()
    }
    const json = JSON.parse(fs.readTextSync(path+'desk')) as object
    this.name = json["name"]??"desk"
    this.size = json["size"]?? { width: 1, height: 1 }
    this.nodes = Desktop.jsonToNode(json["nodes"] as object[])
    this.background = new BackGround(path,json["background"])
  }



  async updatePreview(){
    try {
      cLog.detail(TAG,`updatePreview`)
      const path = `${Global.FilesURI}/Desk/${this.id}/Preview.png`
      this.Preview = ImageUtil.getPixelMap(path)
    }catch (err) {
      cLog.error(TAG,`${this.id} load Preview faile: ${JSON.stringify(err)}`)
    }
  }

  public save(){
    const path = `${Global.FilesURI}/Desk/${this.id}/`
    if (!fs.accessSync(path)) {
      fs.mkdirSync(path,true)
    }
    const file = fs.openSync(path+'desk',fs.OpenMode.CREATE|fs.OpenMode.READ_WRITE|fs.OpenMode.TRUNC)
    const json = JSON.parse("{}") as object
    json["size"] = this.size
    json["name"] = this.name
    json["nodes"] = this.nodeToJson()
    json["background"] = this.background?.toJson()
    fs.writeSync(file.fd,JSON.stringify(json))
    fs.close(file)
  }

  public async addPic(){
    try {
      let PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      {
        PhotoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
        PhotoSelectOptions.maxSelectNumber = 1;
        PhotoSelectOptions.isEditSupported = true;
        PhotoSelectOptions.isPreviewForSingleSelectionSupported = true;
        PhotoSelectOptions.isSearchSupported = true;
        PhotoSelectOptions.subWindowName = '设置聊天壁纸';
      }
      let photoPicker = new photoAccessHelper.PhotoViewPicker();
      const PhotoSelectResult = await photoPicker.select(PhotoSelectOptions)
      const photoUri = PhotoSelectResult.photoUris[0]
      console.debug(photoUri)

      const colors = ImageUtil.getPixelMap(photoUri)
      await ImageUtil.savePixelMap2Png(colors,this.path+'Pictures/',Date.now().toString())
      //console.debug(base64Str)
      promptAction.showToast({message:'更换壁纸成功！(～￣▽￣)～'})

      return
    } catch (error) {
      promptAction.showToast({message:'获取壁纸失败:'+JSON.stringify(error)})
      return
    }
  }


  public nodeToJson(){
    let json:object[] = []
    this.nodes.forEach((node)=>{
      json.push(node?.toJson()??(DragCtrl.currantNode?.toJson()??JSON.parse(`{"type":"ParamInstance","size":{"width":0,"height":0},"position":{"x":0,"y":0}}`)as object))
    })
    return json
  }

  static jsonToNode(objs:object[]):Array<NodeCtrl>{
    const nodes:Array<NodeCtrl> = []
    objs.forEach((obj)=>{
      nodes.push(NodeCtrl.fromJson(obj))
    })
    return nodes
  }
}