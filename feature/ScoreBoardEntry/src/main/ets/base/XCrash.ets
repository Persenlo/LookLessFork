import { hiAppEvent, hilog } from "@kit.PerformanceAnalysisKit";
import { fileIo as fs, WriteOptions } from '@kit.CoreFileKit';
import { XFormat } from "./XFormat";
import { deviceInfo } from "@kit.BasicServicesKit";
import { deviceType } from "./XPreferencesUtil";

export class XCrash {
  private static saveFileDir: string = ''

  public static addWatcher(saveFileDir: string) {
    XCrash.saveFileDir = saveFileDir;
    let watcher: hiAppEvent.Watcher = {
      // 开发者可以自定义观察者名称，系统会使用名称来标识不同的观察者
      name: "XCrashWatcher",
      // 开发者可以订阅感兴趣的系统事件，此处是订阅了崩溃事件
      appEventFilters: [
        {
          domain: hiAppEvent.domain.OS,
          names: [hiAppEvent.event.APP_CRASH]
        }
      ],
      // 开发者可以自行实现订阅实时回调函数，以便对订阅获取到的事件数据进行自定义处理
      onReceive: (domain: string, appEventGroups: Array<hiAppEvent.AppEventGroup>) => {
        hilog.info(0x0000, 'testTag', `HiAppEvent onReceive: domain=${domain}`);
        for (const eventGroup of appEventGroups) {
          // 开发者可以根据事件集合中的事件名称区分不同的系统事件
          hilog.info(0x0000, 'testTag', `HiAppEvent eventName=${eventGroup.name}`);
          for (const eventInfo of eventGroup.appEventInfos) {
            const crashData: XCrashData = {
              domain: eventInfo.domain,
              name: eventInfo.name,
              eventType: eventInfo.eventType.toString(),
              time: XFormat.formatWithIntl(eventInfo.params['time']),
              crashType: eventInfo.params['crash_type'],
              foreground: eventInfo.params['foreground'],
              bundleVersion: eventInfo.params['bundle_version'],
              bundleName: eventInfo.params['bundle_name'],
              pid: eventInfo.params['pid'],
              uid: eventInfo.params['uid'],
              uuid: eventInfo.params['uuid'],
              exception: JSON.stringify(eventInfo.params['exception'])
            }
            let filePath = saveFileDir + '/crashInfo.json';
            let randomAccessFile = fs.createRandomAccessFileSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE);
            let writeOption: WriteOptions = {
              encoding: 'utf-8'
            };
            randomAccessFile.writeSync(JSON.stringify(crashData), writeOption);
            randomAccessFile.close();
            // // 开发者可以对事件集合中的事件数据进行自定义处理，此处是将事件数据打印在日志中
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.domain=${eventInfo.domain}`);
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.name=${eventInfo.name}`);
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.eventType=${eventInfo.eventType}`);
            // // 开发者可以获取到崩溃事件发生的时间戳
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.time=${eventInfo.params['time']}`);
            // // 开发者可以获取到崩溃事件发生的崩溃类型
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.crash_type=${eventInfo.params['crash_type']}`);
            // // 开发者可以获取到崩溃应用的前后台状态
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.foreground=${eventInfo.params['foreground']}`);
            // // 开发者可以获取到崩溃应用的版本信息
            // hilog.info(0x0000, 'testTag',
            //   `HiAppEvent eventInfo.params.bundle_version=${eventInfo.params['bundle_version']}`);
            // // 开发者可以获取到崩溃应用的包名
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.bundle_name=${eventInfo.params['bundle_name']}`);
            // // 开发者可以获取到崩溃应用的进程id
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.pid=${eventInfo.params['pid']}`);
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.uid=${eventInfo.params['uid']}`);
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.uuid=${eventInfo.params['uuid']}`);
            // // 开发者可以获取到崩溃事件发生的异常类型、异常原因和异常调用栈
            // hilog.info(0x0000, 'testTag',
            //   `HiAppEvent eventInfo.params.exception=${JSON.stringify(eventInfo.params['exception'])}`);
            // // 开发者可以获取到崩溃事件发生时日志信息
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.hilog.size=${eventInfo.params['hilog'].length}`);
            // // 开发者可以获取到崩溃事件发生时的崩溃日志文件
            // hilog.info(0x0000, 'testTag',
            //   `HiAppEvent eventInfo.params.external_log=${JSON.stringify(eventInfo.params['external_log'])}`);
            // hilog.info(0x0000, 'testTag',
            //   `HiAppEvent eventInfo.params.log_over_limit=${eventInfo.params['log_over_limit']}`);
            // // 开发者可以获取到崩溃事件的自定义数据test_data
            // hilog.info(0x0000, 'testTag', `HiAppEvent eventInfo.params.test_data=${eventInfo.params['test_data']}`);
          }
        }
      }
    };
    hiAppEvent.addWatcher(watcher);
  }

  public static getInfos() {
    let filePath = XCrash.saveFileDir + '/crashInfo.json';
    let result: XCrashInfo[] = [];
    if (fs.accessSync(filePath)) {
      let crashData: XCrashData = JSON.parse(fs.readTextSync(filePath));
      result = [
        {
          name: '系统版本',
          des: 'System Version',
          value: deviceInfo.osFullName,
          icon: $r('app.media.HarmonyOS')
        },
        {
          name: '设备型号',
          des: 'Device Type',
          value: deviceInfo.marketName,
          icon: deviceType === 'phone' ? $r('app.media.phone_fill_1') :
            (deviceType === 'tablet' ? $r('app.media.pad_fill') : $r('app.media.matebook_fill'))
        },
        {
          name: '崩溃时间',
          des: 'Crash Time',
          value: crashData.time,
          icon: $r('app.media.clock')
        },
        {
          name: '崩溃类型',
          des: 'Crash Type',
          value: crashData.crashType,
          icon: $r('app.media.mask_badge_nosign')
        },
        {
          name: '崩溃时处于前台',
          des: 'Foreground',
          value: crashData.foreground ? 'true' : 'false',
          icon: $r('app.media.darkcircles')
        },
        {
          name: '应用版本号',
          des: 'Bundle Version',
          value: crashData.bundleVersion,
          icon: $r('app.media.info_circle')
        },
        {
          name: '应用包名',
          des: 'Bundle Name',
          value: crashData.bundleName,
          icon: $r('app.media.square_grid_2x2')
        },
        {
          name: '异常信息',
          des: 'Exception',
          value: XFormat.formatJson(crashData.exception),
          icon: $r('app.media.role_play')
        },
        {
          name: '事件领域',
          des: 'Event Domain',
          value: crashData.domain,
          icon: $r('app.media.circle_circle_2')
        },
        {
          name: '事件名称',
          des: 'Event Name',
          value: crashData.name,
          icon: $r('app.media.label')
        },
        {
          name: '事件类型',
          des: 'Event Type',
          value: crashData.eventType,
          icon: $r('app.media.exclamationmark_triangle')
        },
      // {
      //   name: '进程ID',
      //   des: 'PID',
      //   value: crashData.pid
      // },
      // {
      //   name: '用户ID',
      //   des: 'UID',
      //   value: crashData.uid
      // },
      // {
      //   name: '崩溃唯一标识符',
      //   des: 'UUID',
      //   value: crashData.uuid
      // },
      ]
    }
    fs.rmdir(XCrash.saveFileDir + '/crashInfo.json');
    return result;
  }

  public static haveCrashed() {
    return fs.accessSync(XCrash.saveFileDir + '/crashInfo.json');
  }

  static sheetOptions: SheetOptions = {
    detents: [SheetSize.LARGE],
    dragBar: true,
    blurStyle: BlurStyle.Thick,
    showClose: true,
    preferType: deviceType === 'tablet' || deviceType === '2in1' ? SheetType.CENTER : SheetType.BOTTOM,
    title: { title: $r('app.string.app_crash'), subtitle: $r('app.string.app_crash_des') },
    // shadow: {
    //   radius: 25,
    //   color: Color.Gray,
    //   offsetX: 0,
    //   offsetY: 0
    // },
    enableOutsideInteractive: false
  }
}

export interface XCrashData {
  domain: string,
  name: string,
  eventType: string,
  time: string,
  crashType: string,
  foreground: boolean,
  bundleVersion: string,
  bundleName: string,
  pid: string,
  uid: string,
  uuid: string,
  exception: string
}

export interface XCrashInfo {
  name: string,
  des: string,
  value: string,
  icon: Resource
}