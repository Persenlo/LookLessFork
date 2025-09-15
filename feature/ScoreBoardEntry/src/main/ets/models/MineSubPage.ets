export interface subPage {
  name: ResourceStr
  icon: ResourceStr
  url: string
  text?: ResourceStr
}

export interface totalPage {
  name: ResourceStr
  sub: subPage[]
}

export let mineSubPage: totalPage[] = [
  {
    name: $r('app.string.setting'),
    sub: [
      {
        name: $r('app.string.rule_setting'),
        icon: $r('app.media.list_bullet'),
        url: 'Setting'
      },
      {
        name: $r('app.string.general_setting'),
        icon: $r('app.media.gearshape'),
        url: 'Setting'
      },
      // {
      //   name: $r('app.string.import_project'),
      //   icon: $r('app.media.import'),
      //   url: 'ImportProject'
      // }
    ]
  },
  {
    name: $r('app.string.about'),
    sub: [
      {
        name: $r('app.string.about'),
        icon: $r('app.media.info_circle'),
        url: 'About'
      }
    ]
  }
]

// export let developerSubPage: totalPage = {
//   name: $r('app.string.developer_options'),
//   sub: [
//     {
//       name: $r('app.string.developer_options'),
//       icon: $r('app.media.slider_vertical_3'),
//       url: 'Developer'
//     }
//   ]
// }

export let aboutSubPage: totalPage[] = [
  {
    name: $r('app.string.about'),
    sub: [
      {
        name: $r('app.string.version_info'),
        icon: $r('app.media.ic_public_calendar'),
        url: 'Version'
      },
      // {
      //   name: $r('app.string.usually_question_and_using_skills'),
      //   icon: $r('app.media.ic_public_help'),
      //   url: 'QS'
      // },
      // {
      //   name: $r('app.string.rate_us'),
      //   icon: $r('app.media.ic_public_appstore'),
      //   url: 'com.soulharbor.pixelartisan'
      // }
    ]
  },
  {
    name: ' ',
    sub: [
      {
        name: $r('app.string.email'),
        icon: $r('app.media.ic_public_email'),
        text: $r('app.string.email_detail'),
        url: 'mailto:isoneheart@petalmail.com?subject=【计分板反馈建议】'
      },
      // {
      //   name: $r('app.string.qq'),
      //   icon: $r('app.media.QQ'),
      //   text: $r('app.string.qq_detail'),
      //   url: 'QQ'
      // },
      // {
      //   name: $r('app.string.afdian'),
      //   icon: $r('app.media.aifadian'),
      //   text: $r('app.string.support_us'),
      //   url: 'https://afdian.com/a/PixelArtisan'
      // },
      // {
      //   name: $r('app.string.bilibili'),
      //   icon: $r('app.media.bilibili'),
      //   text: $r('app.string.see_us'),
      //   url: 'https://b23.tv/TlbrX0g'
      // }
    ]
  },
  // {
  //   name: '',
  //   sub: [
  //     // {
  //     //   name: $r('app.string.support_developer'),
  //     //   icon: $r('app.media.ic_contacts_nickname'),
  //     //   text: $r('app.string.support_us'),
  //     //   url: 'Support'
  //     // },
  //     // {
  //     //   name: $r('app.string.tec_share'),
  //     //   icon: $r('app.media.ic_message_ppt'),
  //     //   url: 'TecShare'
  //     // },
  //     // {
  //     //   name: $r('app.string.special_thank'),
  //     //   icon: $r('app.media.ic_public_favor'),
  //     //   url: 'SpecialThank'
  //     // }
  //   ]
  // },
  // {
  //   name: '',
  //   sub: [
  //     {
  //       name: $r('app.string.view_sandbox'),
  //       icon: $r('app.media.ic_public_folder'),
  //       url: 'viewSandbox'
  //     }
  //   ]
  // },
  {
    name: '',
    sub: [
      {
        name: $r('app.string.user_policy'),
        icon:
        $r('app.media.person_shield_fill'),
        url:
        'user'
      },
      {
        name: $r('app.string.privacy_policy'),
        icon:
        $r('app.media.ic_gallery_privacy_statement'),
        url:
        'privacy'
      }
    ]
  }
]

export interface indexData {
  index: number
}