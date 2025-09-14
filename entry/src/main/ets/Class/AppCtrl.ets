import WindowUtil from "../Util/WindowUtil";
import { BusinessError } from "@kit.BasicServicesKit";
import { cLog } from "../Util/cLog";
import { window } from "@kit.ArkUI";

const TAG = "AppCtrl"

export class AppCtrl{
  static map:Map<string,window.Window> = new Map()

  static entry(path:string){
    if (AppCtrl.map.has(path)){
      return
    }
    WindowUtil.Stage?.createSubWindow("App:"+path, (err: BusinessError, data) => {
      if (err.code) {
        cLog.fatal(TAG,`App:${path} 窗口创建失败：${JSON.stringify(err)}`)
        return
      }
      AppCtrl.map.set(path,data)
      data.moveWindowTo(300,300);
      data.resize(1800, 1200);
      data.setUIContent(path, (err: BusinessError) => {
        if (err.code) {
          cLog.error(TAG,`App:${path} 加载页面失败：${JSON.stringify(err)}`)
          return
        }
        if (!AppCtrl.map.has(path)){
          cLog.fatal(TAG,`App:${path} 窗口不存在！？：${JSON.stringify(err)}`)
          return
        }
        data.setWindowBackgroundColor("#00000000")
        try {
          const shadow = 0.0
          cLog.detail(TAG,`shadow: ${shadow}`)
          data.setWindowShadowRadius(shadow)
        }catch (err) {
          cLog.error(TAG,`设置阴影失败：${JSON.stringify(err)}`)
        }
        cLog.info(TAG,`App:${path} 初始化完成`)
        data.showWindow()
      });

    })
  }
}