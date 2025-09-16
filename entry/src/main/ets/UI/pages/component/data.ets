import { NodeCtrl } from "../../../Class/NodeCtrl"
import { NavDes } from "../../component/base/NavAnimateBaseV2"
import { AppParam } from "../../component/common/app"
import { CloseAppUsageParam } from "../../component/common/closeApp"
import { CPUUsageParam } from "../../component/common/performance/cpu"
import { PowerUsageParam } from "../../component/common/performance/power"
import { TextTimeParam } from "../../component/common/time"
import { ComponentOption, ComponentPreview } from "./ComponentPreview"
import { deviceInfo } from "@kit.BasicServicesKit"
import WindowUtil from "../../../Util/WindowUtil"


@Builder
export function Component_TimeBuilder(){
  ComponentPreview({
    title:"时钟",
    nodes:[
    {
      title:"样式一",
      node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")? "Vertical_text2bottom:2": "Vertical_text2bottom:1")),
      description:''
    },{
    title:"样式二",
    node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")?  "Vertical_text2middle:2" : "Vertical_text2middle:1")),
    description:''
  },{
    title:"样式三",
    node:new NodeCtrl(new TextTimeParam( (WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")?  "Horizon_normal:2":"Horizon_normal:1")),
    description:''
  },{
    title:"样式四",
    node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")? "Horizon_mutiple:2":"Horizon_mutiple:1")),
    description:''
  },{
    title:"样式五",
    node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")? "Horizon_timeAndDate:2":"Horizon_timeAndDate:1")),
    description:''
  },{
    title:"样式六",
    node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")? "Horizon_date2left:2":"Horizon_date2left:1")),
    description:''
  },{
    title:"样式七",
    node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")? "Horizon_dateInTime:2":"Horizon_dateInTime:1")),
    description:''
  },{
    title:"样式八",
    node:new NodeCtrl(new TextTimeParam((WindowUtil.rotation == "vertical" && deviceInfo.deviceType == "phone")? "Horizon_mess:2" : "Horizon_mess:1")),
    description:''
  },
  ],
    onAdd:(node)=>{
      (node.param as TextTimeParam).effect.radius = 40
    }
  })
}

@Builder
export function Component_PerformanceBuilder(){
  ComponentPreview({
    title:"性能仪表盘",
    nodes:[
      {
        title:"CPU",
        node:new NodeCtrl(new CPUUsageParam()),
        description:''
      },
      {
        title:"电量",
        node:new NodeCtrl(new PowerUsageParam()),
        description:''
      }
    ],
    onAdd:(node)=>{
    }
  })
}

@Builder
export function Component_CloseAppBuilder(){
  ComponentPreview({
    title:"一键退出",
    nodes:[
      {
        title:"一键退出",
        node:new NodeCtrl(new CloseAppUsageParam()),
        description:''
      }
    ],
    onAdd:(node)=>{
    }
  })
}

@Builder
export function Component_AppBuilder(){
  ComponentPreview({
    title:"计分板",
    nodes:[
      // {
      //   title:"testApp",
      //   node:new NodeCtrl(new AppParam("UI/app/app1")),
      //   description:''
      // },
      {
        title:"计分板",
        node:new NodeCtrl(new AppParam("UI/app/ScoreBoard",$r("app.media.scoreBoard"))),
        description:''
      }
    ],
    onAdd:(node)=>{
    }
  })
}

