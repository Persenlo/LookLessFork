import { common } from "@kit.AbilityKit"
import { XAbility } from "../base/XAbility"
import { XAnimation } from "../base/XAnimation"
import { XContext } from "../base/XContext"
import { PathData } from "../models/PathData"


@Builder
export function PolicyBuilder(name: string, param: Object) {
  Policy()
}

@ComponentV2
struct Policy {
  @Provider('currentIndex') currentIndex: number = 0
  pathStack: NavPathStack = new NavPathStack()

  @Builder
  CustomTitle() {
    Row() {
      Text(this.currentIndex === 0 ? $r('app.string.user_policy') : $r('app.string.privacy_policy'))
        .fontSize(24)
        .alignSelf(ItemAlign.Start)
        .margin({
          top: 15,
          left: 20
        })
        .fontWeight('bold')
    }.width('100%')
  }

  build() {
    NavDestination() {
      PolicyPanel()
    }
    .title(this.CustomTitle())
    .height('100%')
    .borderRadius(20)
    .hideBackButton(true)
    .onBackPressed(() => {
      this.pathStack.pop()
      return true
    })

    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const index: string = (context?.pathInfo?.param as PathData)?.path
      if (index === 'privacy') {
        this.currentIndex = 1;
      }
    })
  }
}

@ComponentV2
struct PolicyPanel {
  @Consumer('currentIndex') currentIndex: number = 0

  @Builder
  PolicyDetail(index: number) {
    Stepper({ index: index }) {
      StepperItem() {
        Scroll() {
          Column() {
            Text('欢迎您使用计分板（以下简称“本软件”）。为了保障您的权益，请在使用本软件前仔细阅读以下用户协议（以下简称“本协议”）。本协议构成您与我们的法律协议，一旦您开始使用本软件，即表示您已同意并接受本协议的全部内容。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n一、协议许可\n').fontWeight('bold').width('100%').textAlign(TextAlign.Start)
            Text('1. 授权范围\n' +
              '本软件授予您一项有限的、非独占的、不可转让的、可撤销的许可证，以便您在遵守本协议的前提下使用本软件进行计分板记分。\n' +
              '2. 商用许可\n' +
              '您可以在个人或商业项目中使用本软件。对于商业用途，您无需支付额外费用，但必须确保遵守本协议的所有条款。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n二、使用条款\n').fontWeight('bold').width('100%').textAlign(TextAlign.Start)
            Text('1. 合法使用\n' +
              '您应保证使用本软件创作的内容不违反任何法律法规，不侵犯任何第三方的合法权益。\n' +
              '2. 知识产权\n' +
              '本软件的版权、商标、专利等知识产权归我们所有。您使用本软件创作的内容，其知识产权归您所有。\n' +
              '3. 限制条款\n' +
              '您不得对本软件进行逆向工程、反编译、解密或以其他方式试图获取软件的源代码。未经我们书面同意，您不得将本软件用于任何非法用途。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n三、责任与免责\n').fontWeight('bold').width('100%').textAlign(TextAlign.Start)
            Text('1. 软件使用风险\n' +
              '您应自行承担使用本软件的风险，我们不对因使用本软件导致的任何损失承担责任。\n' +
              '2. 免责声明\n' +
              '我们对本软件的适用性、准确性、可靠性、安全性等不提供任何明示或暗示的保证。在任何情况下，我们不对任何间接、特殊、偶然或后果性的损失承担责任。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n四、协议变更与终止\n').fontWeight('bold').width('100%').textAlign(TextAlign.Start)
            Text('1. 协议变更\n' +
              '我们保留随时修改本协议的权利。修改后的协议将在本软件更新时生效，您继续使用本软件即表示您接受修改后的协议。\n' +
              '2. 协议终止\n' +
              '如您违反本协议的任何条款，我们有权立即终止本协议。协议终止后，您应停止使用本软件并销毁所有相关副本。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n五、法律适用与争议解决\n').fontWeight('bold').width('100%').textAlign(TextAlign.Start)
            Text('1. 本协议的签订、履行、解释及争议解决均适用中华人民共和国法律。\n' +
              '2. 如双方在本协议履行过程中发生争议，应首先通过友好协商解决；协商不成的，任何一方均有权向对方所在地的人民法院提起诉讼。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n请您仔细阅读本协议，如您同意以上条款，即可开始使用本软件。感谢您的支持与信任！')
              .width('100%')
              .textAlign(TextAlign.Start)
            Text('\n开发者 郴州液态科技有限公司').width('100%').textAlign(TextAlign.End)
          }
        }.scrollBar(BarState.Off)
        .fadingEdge(true)
      }.nextLabel(XContext.getStringFromResource($r('app.string.privacy_policy')))

      StepperItem() {
        Scroll() {
          Column() {
            Text('感谢您选择使用计分板（以下简称“本应用”）。作为开发者，我们深知隐私保护的重要性，并致力于为您提供一个安全、可靠且透明的使用环境。本隐私政策旨在阐述我们在处理个人信息方面的原则、措施以及您所享有的权利。\n' +
              '我们恳请您在使用我们的产品和服务前，仔细阅读本隐私政策（以下简称“本政策”）。一旦您开始使用“计分板”产品及相关服务，即表示您同意本政策所述的所有内容。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n一、信息收集使用与权限\n').width('100%').textAlign(TextAlign.Start).fontWeight('bold')
            Text('为了确保您能够正常使用本应用并提供卓越的服务体验，我们将在您使用本应用期间收集以下信息：\n' +
              '1.设备类型信息，以便适配不同设备的应用界面布局和功能。\n' +
              '2.深色模式与语言偏好设置，以便根据您的选择调整应用的显示模式和语言环境。\n' +
              '3.应用内的个性化设置选项，这些信息将根据您的个性化需求进行保存。\n' +
              '4.临时访问您选择的文件，以便您在应用中进行编辑。一旦您退出应用，我们将立即终止对该文件的访问权限。\n' +
              '5.在您点击保存时对文件进行修改，以确保您的计分板能够按照您的意愿存储。同样，一旦您退出应用，我们将终止对该文件的修改权限。\n')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n二、信息保护与共享\n').width('100%').textAlign(TextAlign.Start).fontWeight('bold')
            Text('我们承诺，作为单机应用，本应用不会将您的个人信息上传到服务器或分享给任何第三方。上述信息仅保存在您的本地设备中，除非您主动选择分享或备份。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n三、未成年人信息的保护\n').width('100%').textAlign(TextAlign.Start).fontWeight('bold')
            Text('我们重视未成年人的信息保护，如您为未成年人的，建议您请您的父母或法定监护人仔细阅读以上条款，并在征得您的父母或监护人同意的前提下使用我们的服务或向我们提供信息。我们将根据国家相关法律法规及以上条款的规定保护未成年人的个人信息。')
              .width('100%').textAlign(TextAlign.Start)
            Text('\n四、隐私政策的更新\n').width('100%').textAlign(TextAlign.Start).fontWeight('bold')
            Text('我们可能会根据法律法规的变化、业务发展需要或技术进步，不时更新本隐私政策。我们建议您定期查阅本政策，以了解最新的隐私保护措施。\n' +
              '您也可访问以下链接查阅本隐私政策：').width('100%').textAlign(TextAlign.Start)
            Text('\nhttps://scoreboard.mysxl.cn')
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontWeight('bold')
              .fontColor($r('app.color.text_can_click'))
              .onClick(() => {
                XAbility.startBrowsableAbility(XContext.getAbilityContext(), 'https://scoreboard.mysxl.cn');
              })
            Text('\n五、如何联系我们\n').width('100%').textAlign(TextAlign.Start).fontWeight('bold')
            Text('如果您对本隐私政策有任何疑问、意见或建议，欢迎通过以下邮箱与我们联系：')
              .width('100%')
              .textAlign(TextAlign.Start)
            Text('\nisoneheart@petalmail.com\n')
              .width('100%')
              .textAlign(TextAlign.Start)
              .fontWeight('bold')
              .fontColor($r('app.color.text_can_click'))
              .onClick(() => {
                XAbility.startEmailAbility(XContext.getAbilityContext());
              })
            Text('我们将尽快回复您的邮件，并在必要时采取措施保护您的隐私权益。').width('100%').textAlign(TextAlign.Start)
            Text('\n开发者 郴州液态科技有限公司').width('100%').textAlign(TextAlign.End)
          }
        }.scrollBar(BarState.Off)
        .fadingEdge(true)
      }.prevLabel(XContext.getStringFromResource($r('app.string.user_policy'))).nextLabel('')
    }.height('100%').margin({ left: 20, right: 20 })
    .onChange((index: number) => {
      XAnimation.run(() => {
        this.currentIndex = index === 0 ? 1 : 0;
      })
    })
  }

  build() {
    Column() {
      this.PolicyDetail(this.currentIndex)
    }
    .height('100%')
  }
}

@ComponentV2
struct PolicyInAbout0 {
  @Provider('currentIndex') currentIndex: number = 0

  build() {
    Column() {
      Row() {
        Text(this.currentIndex === 0 ? $r('app.string.user_policy') : $r('app.string.privacy_policy'))
          .fontSize(24)
          .alignSelf(ItemAlign.Start)
          .margin({
            top: 15,
            left: 20,
            bottom: 15
          })
          .fontWeight('bold')
      }.width('100%')

      PolicyPanel()
    }.height('100%')
    .padding({ bottom: 20 })
  }
}

@Builder
export function PolicyInAbout0Builder() {
  PolicyInAbout0().height('100%').padding({ bottom: 50 })
}

@ComponentV2
struct PolicyInAbout1 {
  @Provider('currentIndex') currentIndex: number = 1

  build() {
    Column() {
      Row() {
        Text(this.currentIndex === 0 ? $r('app.string.user_policy') : $r('app.string.privacy_policy'))
          .fontSize(24)
          .alignSelf(ItemAlign.Start)
          .margin({
            top: 15,
            left: 20,
            bottom: 15
          })
          .fontWeight('bold')
      }.width('100%')

      PolicyPanel()
    }.height('100%')
    .padding({ bottom: 20 })
  }
}

@Builder
export function PolicyInAbout1Builder() {
  PolicyInAbout1().height('100%').padding({ bottom: 50 })
}
