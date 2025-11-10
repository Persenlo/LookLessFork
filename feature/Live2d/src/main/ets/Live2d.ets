import { webview } from "@kit.ArkWeb"
import { application} from '@kit.AbilityKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { resourceManager } from "@kit.LocalizationKit";
import { toIndex } from "./indexGenerator";

/**
 * @param isRawFile 资源引用是否为rawfile
 * @param --
 * @param baseDir 模型文件夹所处的文件夹，如 base/dir1/dir2/now/model1 中，model1即为模型文件夹，则此处应填写base/dir1/dir2/now/
 * @param --
 * @param model 模型名。模型名与模型文件夹的名字必须相同，不确定的情况下可以将其更改model3.json文件的前缀名
 * @param --
 * @param uiContext UI上下文。在使用rawfile时需传入对应模块的上下文
 */
@ComponentV2
export struct Live2D {
  @Param isRawFile:boolean = false
  @Require @Param baseDir:string|undefined = undefined
  @Require @Param model:string|undefined = undefined
  @Require @Param uiContext:UIContext
  ctrl:WebviewController = new webview.WebviewController()

  private base:string = "http://live2d.local/"
  private live2dReMg:resourceManager.ResourceManager |undefined

  async aboutToAppear() {
    const moduleContext = await application.createModuleContext(this.uiContext.getHostContext() as Context,"Live2d")
    this.live2dReMg = moduleContext.resourceManager
    console.error("live2d path: "+JSON.stringify(this.live2dReMg.getRawFileListSync('dist/Resources/')))
  }

  @Monitor("model")
  onModelChange(){
    this.ctrl.runJavaScript(`window.loadModel('${this.model}')`)
  }

  build() {
    Column() {
      Web({
        src:this.base+"index.html",
        controller:this.ctrl
      })
        .layoutWeight(1)
        .backgroundColor(Color.Transparent)
        .onInterceptRequest((event)=>{
          if (this.live2dReMg == undefined){
            throw Error("reMg未初始化！！")
          }
          const pure = event.request.getRequestUrl().replace(this.base,"")
          console.debug("pure: "+pure)
          let url = pure

          if (pure == "index.html"){
            console.log("load model:"+this.model)
            return ResponceInit(this.model??"Hiyori")
          }

          try{
            //自定义资源
            if (pure.split("/")[0] == "Local") {
              url = url.replace("Local/","")
              // 默认Live2D
              if (this.baseDir == undefined || this.model == undefined) {
                return ResponseRawfile(this.live2dReMg,"dist/Resources/",url)
              }else if (this.isRawFile) {
                return ResponseRawfile(this.uiContext.getHostContext()?.resourceManager as resourceManager.ResourceManager ,this.baseDir,url)
              }else {
                return ResponseFs(this.baseDir,url)
              }
            }

            const rawfileURL = "dist/"+url
            //console.log("read path :"+rawfileURL)
            return ResponseRawfile(this.live2dReMg,"",rawfileURL)

          }catch (err) {
            console.error(JSON.stringify(err))
            throw Error("")
          }
        })
    }
  }

}

function ResponseRawfile(reMg:resourceManager.ResourceManager,dir:string,url:string){
  const fileExtention = url.split(".").pop()??''
  const response = new WebResourceResponse()
  //console.error(dir+url)
  try {
    const fileData = reMg.getRawFileContentSync(dir+url);
    const buffer = fileData.buffer;
    response.setResponseData(buffer);
  }catch (err) {
  }
  response.setResponseEncoding('utf-8');
  response.setResponseMimeType(toMime(fileExtention??"txt"))
  response.setResponseCode(200);
  response.setReasonMessage('OK');
  response.setResponseIsReady(true);
  return response;
}

/**
 * @param dir dir后要带 / 号，如：data/dir1/dir2/now/  表示模型文件夹存放在now文件夹中
 * @param url 资源路径
 */
function ResponseFs(dir:string,url:string){
  const fileExtention = url.split(".").pop()??''
  const response = new WebResourceResponse()
  try {
    const file = fs.openSync(dir+url)
    const buffer = new ArrayBuffer(fs.statSync(file.fd).size)
    fs.readSync(file.fd,buffer)
    response.setResponseData(buffer);
  }catch (err) {
  }
  response.setResponseEncoding('utf-8');
  response.setResponseMimeType(toMime(fileExtention??"txt"))
  response.setResponseCode(200);
  response.setReasonMessage('OK');
  response.setResponseIsReady(true);
  return response;
}

function ResponceInit(model:string){
  const response = new WebResourceResponse()
  response.setResponseData(toIndex(model));
  response.setResponseEncoding('utf-8');
  response.setResponseMimeType(toMime("html"))
  response.setResponseCode(200);
  response.setReasonMessage('OK');
  response.setResponseIsReady(true);
  return response;
}

function toMime(type:String){
  switch (type){
    case "html" : return "text/html"
    case "htm" : return "text/html"
    case "css" : return "text/css"
    case "txt" : return "text/plain"
    case "log" : return "text/plain"
    case "csv" : return "text/csv"
    case "xml" : return "text/xml"

    case "jpg" : return "image/jpeg"
    case "jpeg" : return "image/jpeg"
    case "png" : return "image/png"
    case "gif" : return "image/gif"
    case "svg" : return "image/svg"
    case "webp" : return "image/webp"
    case "ico" : return "image/ico"

    case "js" : return "application/javascript"
    case "json" : return "application/json"
    case "pdf" : return "application/pdf"
    case "zip" : return "application/zip"
    case "gz" : return "application/gz"
    case "php" : return "application/php"

    case "mpeg" : return "audio/mpeg"
    case "wav" : return "audio/wav"

    case "mp4" : return "video/mp4"
    case "mpeg" : return "video/mpeg"
    case "mpg" : return "video/mpeg"
    case "avi" : return "video/x-msvideo"

    //case "moc3" : return "video/x-msvideo"

    default :return "application/"+type
  }
}
