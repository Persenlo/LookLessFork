import { vibrator } from "@kit.SensorServiceKit";
import NeoPreferencesUtil from "./XPreferencesUtil";

export class XVibration {
  static async defaultVibration() {
    const canVib = await NeoPreferencesUtil.getPreferencesValue('ScoreBoard', 'canVib', true) as boolean;
    if (canVib) {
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
  }
}