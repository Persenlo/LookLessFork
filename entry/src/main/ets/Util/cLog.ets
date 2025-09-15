import { fileIo as fs} from "@kit.CoreFileKit"
import hilog from "@ohos.hilog"


const TAG = 'cLog'

export class cLog{
    static  record:Array<[string,string]> = new Array<[string,string]>()
    static  file:fs.File = cLog.getFile()
    private static  errorTimes = 0
    static get theErrs()  {
            return cLog.errorTimes
        }

    static info(TAG:string,str:string) {
        cLog.save(TAG,str,'i')
        hilog.info(0x1,TAG,'%{public}s',str)
    }
    static detail(TAG:string,str:string) {
        hilog.info(0x1,TAG,'%{public}s',str)
        if(cLog.errorTimes > 0){
           cLog.save(TAG,str,'d')
        }
    }
    static error(TAG:string,str:string) {
        cLog.save(TAG,str,'e')
        hilog.error(0x1,TAG,'%{public}s',str)
        cLog.errorTimes++
    }
    static fatal(TAG:string,str:string) {
        cLog.save(TAG,str,'f')
        hilog.fatal(0x1,TAG,'%{public}s',str)
        cLog.errorTimes++
    }

    private static save(TAG:string,str:string,Type:string,saveToFile?:boolean) {
      let now = new Date(Date.now())
      cLog.record.push([Type,
`[${now.getHours()}:${now.getMinutes()}:${now.getSeconds()}]
    [${TAG}] ${str}`])
      fs.writeSync(cLog.file.fd,
`[${now.getHours()}:${now.getMinutes()}:${now.getSeconds()}] - ${Type}
    [${TAG}] ${str}
`)

      if (cLog.record.length >1000) {
        	cLog.record.slice(0,100)
      }
    }

    private static getFile(){
     // console.error(`files :${fs.listFileSync(`/data/storage/el2/base/files`)}`)
      let basePath = `/data/storage/el2/base/files/Log`//'/data/storage/el2/base/haps/entry/files/Log'
      let isLoggedToday = false
      if (!fs.accessSync(basePath)) {
        fs.mkdirSync(basePath,true)
      }
      let logFileList = fs.listFileSync(basePath)
     try {
       logFileList.sort((a,b)=>{return Number(a) - Number(b)})
       if (logFileList.length > 5) {
         for (let index = 0; index < (logFileList.length - 5); index++) {
           fs.unlinkSync(basePath+"/"+logFileList[index])
         }
       }
       logFileList.forEach((str)=>{
         if (new Date(Number(str)).toDateString() == new Date(Date.now()).toDateString()) {
           isLoggedToday = true
           console.info(TAG,"已创建今日日志文件")
         }
       })
     }catch (err) {
        console.error(`log初始化失败：${JSON.stringify(err)}`)
     }
      let file = (isLoggedToday == false) ?
        fs.openSync(`${basePath}/${Date.now().toString()}`,fs.OpenMode.CREATE|fs.OpenMode.WRITE_ONLY|fs.OpenMode.APPEND)
      :
        fs.openSync(`${basePath}/${logFileList[logFileList.length-1]}`,fs.OpenMode.WRITE_ONLY|fs.OpenMode.APPEND)

      console.info(`
|
当前日志文件路径：${basePath}/${file.name}
|`
      )
      return file
    }
}

export class CErr implements  Error {
  name: string = "CErr"
  message: string
  stack?: string | undefined

  constructor(tag:string,message: string,stack?: string ) {
    cLog.error(tag, message)
    this.message = `[${tag}] ${message}`
  }
}

