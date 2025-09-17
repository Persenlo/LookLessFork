import { application } from "@kit.AbilityKit"
import Opentype, { Font_O } from "./Common/opentype"
import { PathShape } from "@kit.ArkUI"
import { fileIo as fs } from "@kit.CoreFileKit"
import hilog from "@ohos.hilog"

const TAG = "Blurs"
export namespace Blurs{

  export const fonts:Map<string,Font_O> = new Map()

  export async function init(uiContext:UIContext){
    const moduleContext = await application.createModuleContext(uiContext.getHostContext() as Context,"Blurs")
    const reMg = moduleContext.resourceManager
    try {
      const font = Opentype.parse(reMg.getRawFileContentSync("HMOS_Sans.ttf").buffer)
      fonts.set("default",font)
      hilog.error(0x1,TAG,'%{public}s',`default加载完成`);
      /*setTimeout(()=>{
        (async ()=>{
          const sysFonts = fs.listFileSync("/system/fonts/")
          sysFonts.forEach(async (fontF)=>{
            if (fontF.slice(0,9) !== "HarmonyOS") {
              return
            }
            const file = fs.openSync("/system/fonts/"+fontF)
            const buffer = new ArrayBuffer(fs.statSync(file.fd).size)
            fs.readSync(file.fd,buffer)
            const font = Opentype.parse(buffer)
            fonts.set(fontF.split(".")[0]??"?",font)
            hilog.error(0x1,TAG,'%{public}s',`字体${fontF.split(".")[0]??"?"}加载完成`)
          })
        })()
      },5000)*/
    }catch (err) {
      hilog.error(0x1,TAG,'%{public}s',`加载字体失败：${JSON.stringify(err)}`)
    }
  }

  export function registerFont(name:string,fontBuffer:ArrayBufferLike){
    const font = Opentype.parse(fontBuffer)
    fonts.set(name,font)
  }

  export function getPath(str:string,x:number,y:number,fontSize:number,font?:string,uiContext?:UIContext):PathShape{
    const F = fonts.get(font==undefined?"default":font)
    if (F == undefined) {
      throw Error(`字体:${font}未注册！！！`)
    }
    const commands = F?.getPath(str,x,y,fontSize).toPathData()
    //console.log(`commands: ${commands}`)
    return new PathShape({commands:commands})
  }

  function toVpPath(path: string,uic:UIContext): string {
    const arr: (string | number)[] = [];

    // 正则表达式匹配命令和数字（包括负数和小数）
    const regex = /[a-df-z]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?/gi;

    let match:RegExpExecArray|null
    while ((match = regex.exec(path)) !== null) {
      const token = match[0];
      // 检查是否为字母（命令）
      if (/[a-df-z]/i.test(token)) {
        arr.push(token);
      } else {
        // 转换为数字
        arr.push(parseFloat(token));
      }
    }
    let result = ""

    arr.forEach((s)=>{
      if (typeof s == "string") {
        result = result +s
      }else if (typeof s == "number") {
        result = result + uic.px2vp(s) +" "
      }
    })

    return result
  }
  //
  // // 示例用法
  // const pathString = "M100 0 L200 240 C100 240 100 120 200 120 Z";
  // const parsed = parseSvgPath(pathString);
  // console.log(parsed);

}