import { NodeCtrl } from "../../../Class/NodeCtrl"
import { NavDes } from "../../components/base/NavAnimateBaseV2"
import { AppParam } from "../../components/common/app"
import { CloseAppUsageParam } from "../../components/common/closeApp"
import { CPUUsageParam } from "../../components/common/performance/cpu"
import { PowerUsageParam } from "../../components/common/performance/power"
import { TextTimeParam } from "../../components/common/time"
import { ComponentOption, ComponentPreview } from "./ComponentPreview"
import { deviceInfo } from "@kit.BasicServicesKit"
import WindowUtil from "../../../Util/WindowUtil"
import { Live2DParam } from "../../components/common/live2d"


@Builder
export function Component_TimeBuilder(){
  ComponentPreview({
    title:"时钟",
    nodes:[
    {
      title:"样式一",
      node:new NodeCtrl(new TextTimeParam("Vertical_text2bottom:1")),
      description:''
    },{
    title:"样式二",
    node:new NodeCtrl(new TextTimeParam( "Vertical_text2middle:1")),
    description:''
  },{
    title:"样式三",
    node:new NodeCtrl(new TextTimeParam( "Horizon_normal:1")),
    description:''
  },{
    title:"样式四",
    node:new NodeCtrl(new TextTimeParam("Horizon_mutiple:1")),
    description:''
  },{
    title:"样式五",
    node:new NodeCtrl(new TextTimeParam("Horizon_timeAndDate:1")),
    description:''
  },{
    title:"样式六",
    node:new NodeCtrl(new TextTimeParam("Horizon_date2left:1")),
    description:''
  },{
    title:"样式七",
    node:new NodeCtrl(new TextTimeParam("Horizon_dateInTime:1")),
    description:''
  },{
    title:"样式八",
    node:new NodeCtrl(new TextTimeParam("Horizon_mess:1")),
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
        description:'点击就会退出App哦~'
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

@Builder
export function Component_Live2dBuilder(){
  ComponentPreview({
    title:"Live2D",
    nodes:[
      {
        title:"Live2D",
        node:new NodeCtrl(new Live2DParam()),
        description:'live2d'
      }
    ],
    onAdd:(node)=>{
    }
  })
}

