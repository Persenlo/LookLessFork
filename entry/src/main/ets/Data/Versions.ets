interface VersionParam{
  version: string
  date: string
  content: string
  isExpanded: boolean
}

@ObservedV2
export class VersionType {
  version: string = ''
  date: string = ''
  content: string = ''
  @Trace
  isExpanded: boolean = false

  constructor(data:VersionParam) {
    this.version = data.version
    this.date = data.date
    this.content = data.content
    this.isExpanded = data.isExpanded
  }
}

export const versionList:VersionType[] = [
  new VersionType({
    version: '1.0.1',
    date: '2025年9月20日',
    content: `新增组件 - Live2D
水球壁纸新增两个参数： 播放速度，背景色
！！如遇时间组件错位，请将系统系统设为默认即可！！
修复些许Bug
`,
    isExpanded: true
  })
  ,
  new VersionType({
    version: '1.0.0',
    date: '2025年9月17日',
    content: '开始邀请测试',
    isExpanded: false
  })
]