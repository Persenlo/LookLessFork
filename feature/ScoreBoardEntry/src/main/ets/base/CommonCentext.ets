import { common, ConfigurationConstant } from "@kit.AbilityKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { window } from "@kit.ArkUI";

const setColorMode = (context: common.UIAbilityContext, colorMode: ConfigurationConstant.ColorMode) => {
  context.getApplicationContext().setColorMode(colorMode);
}

export const setAutoColorMode = (context: common.UIAbilityContext) => {
  setColorMode(context, ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
}

export const setDarkColorMode = (context: common.UIAbilityContext) => {
  setColorMode(context, ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
}

export const setLightColorMode = (context: common.UIAbilityContext) => {
  setColorMode(context, ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
}

export const killAllProcesses = (context: common.UIAbilityContext) => {
  context.getApplicationContext().killAllProcesses();
}

export async function setWindowKeepScreenOn(isKeepScreenOn: boolean, ctx: common.UIAbilityContext) {
  try {
    let windowClass = await window.getLastWindow(ctx);
    windowClass.setWindowKeepScreenOn(isKeepScreenOn, (err: BusinessError) => {
      const errCode: number = err.code;
      if (errCode) {
        console.error(`Failed to set the screen to be always on. Cause code: ${err.code}, message: ${err.message}`);
        return;
      }
      console.info('Succeeded in setting the screen to be always on.');
    });
  } catch (exception) {
    console.error(`Failed to set the screen to be always on. Cause code: ${exception.code}, message: ${exception.message}`);
  }
}