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
    version: '1.0.0',
    date: '2025年9月17日',
    content: '开始邀请测试',
    isExpanded: false
  })
]