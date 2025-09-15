import { common, ConfigurationConstant } from "@kit.AbilityKit";
import { i18n } from "@kit.LocalizationKit";
import { BusinessError } from "@kit.BasicServicesKit";

export const setLanguage = (context: common.UIAbilityContext, language: string) => {
  context.getApplicationContext().setLanguage(language);
}

export const changeLanguage = (index: number) => {
  let lang: string = 'zh-Hans'
  switch (index) {
    case 0: {
      //获取系统语言
      lang = i18n.System.getSystemLanguage() // systemLanguage为当前系统语言
      // lang = 'default';
      break
    }
    case 1:
      //lang = 'zh-CN'
      break;
    case 2:
      lang = 'zh-HK';
      break
    case 3:
      lang = 'zh-TW';
      break;
    case 4:
      lang = 'nb';
      break;
    case 5:
      lang = 'en-US';
      break;
    case 6:
      lang = 'ru-RU';
      break;
    case 7:
      lang = 'de-DE';
      break;
  }
  try {
    i18n.System.setAppPreferredLanguage(lang); // 设置应用偏好语言
  } catch (error) {
  } finally {
    if (index === 0) {
      i18n.System.setAppPreferredLanguage('default');
    }
  }
}