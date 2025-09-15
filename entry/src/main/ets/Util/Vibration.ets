import { vibrator } from "@kit.SensorServiceKit";

export async function toVibration() {
  try {
    vibrator.startVibration({
      type: 'preset',
      effectId: 'haptic.effect.hard',
      count: 1
    }, {
      usage: 'touch'
    })
  } catch (e) {
  }
}