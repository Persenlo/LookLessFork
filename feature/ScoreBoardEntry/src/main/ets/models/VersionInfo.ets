import { resourceManager } from '@kit.LocalizationKit'

export interface versionInfo {
  version: string,
  type: string,
  relTime: string,
  info: string,
  text?: string
}

export interface bigVersion {
  bigVersionName: string,
  subVersionInfo: versionInfo[],
  logs: bigVersionLog[],
  des: string
}

export interface bigVersionLog {
  title: string,
  iconFg: ResourceStr,
  iconBgColor: string,
  info: string
}

export let versions_v2: bigVersion[] = [
  {
    bigVersionName: '',
    des: '计分板发布了首个版本。',
    logs: [
    ],
    subVersionInfo: [
      {
        version: '1.0.0 Rel',
        type: 'rel',
        relTime: '2025年8月30日',
        info: '发布了首个版本。'
      }
    ]
  }
]

export function getVersionDetailFromRawFile(bigVersion: string, index: number, context: Context) {
  let fileName: string = bigVersion + '/' + index + '.txt';
  // 获取文件内容
  context.resourceManager.getRawFileContent(fileName, (_err, value) => {
    // 这里读取到文件内容可以进行下一步操作
    let myBuffer: ArrayBufferLike = value.buffer;
  });
}