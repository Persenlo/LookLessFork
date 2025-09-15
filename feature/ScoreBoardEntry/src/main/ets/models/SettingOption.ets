import { XComposeType } from "../components/base/XCompose"

export interface settingOptionModel {
  name: ResourceStr
  icon: Resource[]
  prefKey: string
  defaultValue: boolean | number
  type: XComposeType
  selectOptions?: ResourceStr[],
  min?: number
  max?: number
  text?: ResourceStr,
  action?: () => void
}

export interface settOptionModelGroup {
  name: ResourceStr
  sub: settingOptionModel[]
}

export let ruleSettingOption: settOptionModelGroup[] = [
  {
    name: $r('app.string.base'),
    sub: [
      {
        name: $r('app.string.count'),
        icon: [$r('app.media.person_filled_2_badge_plus_fill')],
        prefKey: 'teamCount',
        defaultValue: 2,
        type: XComposeType.Counter
      }
    ]
  }
]

export let generalSettingOption: settOptionModelGroup[] = [
  {
    name: $r('app.string.show'),
    sub: [
      {
        name: $r('app.string.dark_mode'),
        icon: [$r('app.media.ic_controlcenter_dark_filled'), $r('app.media.moon_fill'), $r('app.media.sun_max')],
        prefKey: 'darkMode',
        defaultValue: 0,
        type: XComposeType.Text,
        selectOptions: [$r('app.string.follow_system'), $r('app.string.on'), $r('app.string.off')]
      },
    // {
    //   name: $r('app.string.dark_mode_for_canvas'),
    //   icon: [$r('app.media.ic_gallery_fliter')],
    //   prefKey: 'darkCanvas',
    //   defaultValue: true,
    //   type: SETTINGTYPE.TOGGLE
    // },
    // {
    //   name: $r('app.string.lang'),
    //   icon: [$r('app.media.ic_public_community_messages')],
    //   prefKey: 'lang',
    //   defaultValue: 0,
    //   type: SETTINGTYPE.SELECT,
    //   selectOptions: [$r('app.string.follow_system_with_symbol'), $r('app.string.zh_CN'), $r('app.string.zh_HK'),
    //     $r('app.string.zh_TW'), $r('app.string.classical_chinese'), $r('app.string.en_US'), $r('app.string.russian'),
    //     $r('app.string.de_de')]
    // },
    ]
  },
  //   {
  //   name: $r('app.string.animation'),
  //   sub: [
  //     {
  //       name: $r('app.string.flow_light_effect'),
  //       icon: [$r('app.media.ic_gallery_org')],
  //       prefKey: 'flowLight',
  //       defaultValue: true,
  //       type: SETTINGTYPE.TOGGLE
  //     },
  //     {
  //       name: $r('app.string.animation_dir'),
  //       icon: [$r('app.media.auto'), $r('app.media.ic_desktop_squeeze_up'), $r('app.media.ic_desktop_squeeze_down'),
  //         $r('app.media.ic_desktop_squeeze_right'), $r('app.media.ic_desktop_squeeze_left'),],
  //       prefKey: 'animDir',
  //       defaultValue: 0,
  //       type: SETTINGTYPE.SELECT,
  //       selectOptions: [$r('app.string.auto'), $r('app.string.up'), $r('app.string.down'), $r('app.string.right'),
  //         $r('app.string.left')]
  //     }
  //   ]
  // },
  {
    name: $r('app.string.control'),
    sub: [
      {
        name: $r('app.string.auto_roate_r'),
        icon: [$r('app.media.rotate_lock')],
        prefKey: 'rotateLock',
        defaultValue: true,
        type: XComposeType.Switch,
        text: $r('app.string.auto_roate_r_des')
      }
    ]
  }
]

export let onlyInMiscDeviceOptions: settOptionModelGroup[] = [
  {
    name: $r('app.string.vir'),
    sub: [
      {
        name: $r('app.string.vir_event'),
        icon: [$r('app.media.ic_controlcenter_vibration_filled')],
        prefKey: 'canVib',
        defaultValue: true,
        type: XComposeType.Switch,
      }
    ]
  }
]

export let onlyInTabletAnd2in1Options: settOptionModelGroup[] = []


// export let developerSettingOption: settOptionModelGroup[] = [
//   {
//     name: $r('app.string.developer_options'),
//     sub: [
//       {
//         name: $r('app.string.developer_options'),
//         icon: [$r('app.media.slider_vertical_3')],
//         prefKey: 'developerOptions',
//         defaultValue: true,
//         type: SETTINGTYPE.TOGGLE
//       }
//     ]
//   },
//   {
//     name: $r('app.string.view_sandbox'),
//     sub: [
//       {
//         name: $r('app.string.view_sandbox'),
//         icon: [$r('app.media.ic_public_folder')],
//         prefKey: 'viewSandbox',
//         defaultValue: 0,
//         type: SETTINGTYPE.ENTRY
//       }
//     ]
//   },
//   {
//     name: '',
//     sub: [
//       {
//         name: $r('app.string.reset_welcome'),
//         icon: [$r('app.media.ic_message_ppt')],
//         prefKey: '',
//         defaultValue: 0,
//         type: SETTINGTYPE.BUTTON,
//         action: () => {
//           XPreferencesUtil.putPreferencesValue('ScoreBoard', 'finishWelcome', false);
//           promptAction.showToast({ message: $r('app.string.please_restart') });
//         }
//       },
//       {
//         name: '制造崩溃',
//         icon: [$r('app.media.mask_badge_nosign')],
//         prefKey: '',
//         defaultValue: 0,
//         type: SETTINGTYPE.BUTTON,
//         action: () => {
//           // 构造一个JsError类型崩溃，触发应用崩溃事件
//           let result: object = JSON.parse("");
//         }
//       }
//     ]
//   }
// ]

export function makeSelectOption(icons: ResourceStr[], label: ResourceStr[]): SelectOption[] {
  let result: SelectOption[] = []
  for (let i = 0; i < label.length; i++) {
    result.push({
      icon: icons[i], value: label[i]
    })
  }
  return result
}