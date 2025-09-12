import { batteryInfo, BusinessError, deviceInfo, thermal } from "@kit.BasicServicesKit"
import hidebug from "@ohos.hidebug";
import { statfs } from "@kit.CoreFileKit";
import { gamePerformance } from "@kit.GameServiceKit";
import { hilog } from "@kit.PerformanceAnalysisKit";

@ObservedV2
class deviceInfoUtil{
  @Trace deviceName: string = ''
  @Trace totalROM: number = 0
  @Trace freeROM: number = 0
  @Trace totalRAM: bigint = BigInt(0)

  init() {
    this.deviceName = deviceInfo.marketName
    this.totalRAM = hidebug.getSystemMemInfo().totalMem
    this.totalROM = statfs.getTotalSizeSync('/data/storage/el2/base')
    this.freeROM = statfs.getFreeSizeSync('/data/storage/el2/base')
  }

}

export const DeviceInfoUtil = new deviceInfoUtil()

@ObservedV2
class performanceUtil{
  private intervalID: number|undefined = undefined

  @Trace voltage: number = 0
  @Trace current: number = 0
  @Trace power: number = 0
  @Trace temperature: number = 0
  @Trace batteryLevel: number = 0
  @Trace pluggedState: batteryInfo.BatteryPluggedType = batteryInfo.BatteryPluggedType.NONE

  @Trace thermalLevel: thermal.ThermalLevel = thermal.ThermalLevel.COOL

  @Trace cpuUsage: number = 0
  @Trace availableRAM: bigint = BigInt(0)

  private updateData(){
    this.voltage = batteryInfo.voltage
    this.current = batteryInfo.nowCurrent
    this.temperature = batteryInfo.batteryTemperature
    this.power = this.voltage / 1000000 * this.current / 1000
    this.batteryLevel = batteryInfo.batterySOC
    this.pluggedState = batteryInfo.pluggedType
    this.thermalLevel = thermal.getLevel()

    this.cpuUsage = hidebug.getSystemCpuUsage() * 100
    this.availableRAM = hidebug.getSystemMemInfo().availableMem
  }

  onDeviceStateChange(data:gamePerformance.DeviceInfo){
    console.log('testTAG', JSON.stringify(data.gpuInfo))
  }

  start(){
    if(!this.intervalID){
      this.updateData()
      this.intervalID = setInterval(()=>{
        this.updateData()
      }, 1000)
    }
  }

  stop(){
    clearInterval(this.intervalID)
    this.intervalID = undefined
  }

}

export const PerformanceUtil = new performanceUtil()