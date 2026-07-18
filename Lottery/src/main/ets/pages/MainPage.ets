/**
 * @file 主页面 - 底部Tab导航容器（含隐私政策弹窗）
 * @author
 */
import { FortuneDrawContent } from "./FortuneDrawContent";
import { WishContent } from "./WishContent";
import { MineContent } from "./MineContent";
import { IndexViewModel } from "../viewmodel/IndexViewModel";
import { WishViewModel } from "../viewmodel/WishViewModel";
import { MineViewModel } from "../viewmodel/MineViewModel";
import { DatabaseService } from "../service/DatabaseService";
import { preferences } from "@kit.ArkData";
import { common } from "@kit.AbilityKit";

const PREF_NAME: string = "temple_fortune_prefs";
const PRIVACY_KEY: string = "privacy_accepted";

@Entry
@ComponentV2
export struct MainPage {
  @Local currentTab: number = 0;
  @Local fortuneViewModel: IndexViewModel = new IndexViewModel();
  @Local wishViewModel: WishViewModel = new WishViewModel();
  @Local mineViewModel: MineViewModel = new MineViewModel();
  @Local privacyAccepted: boolean = false;
  @Local privacyChecked: boolean = false;
  private appContext: common.UIAbilityContext | null = null;

  async aboutToAppear(): Promise<void> {
    // 检查隐私政策是否已被同意
    try {
      const context: common.UIAbilityContext =
        getContext(this) as common.UIAbilityContext;
      this.appContext = context;
      const prefs: preferences.Preferences =
        await preferences.getPreferences(context, PREF_NAME);
      const accepted: boolean =
        (prefs.getSync(PRIVACY_KEY, false) as boolean) === true;
      this.privacyAccepted = accepted;
      // 如果已同意隐私，需要在这里初始化数据库（首次同意走 onPrivacyAgree 分支）
      if (this.privacyAccepted && this.appContext !== null) {
        await DatabaseService.init(this.appContext);
      }
    } catch (e) {
      this.privacyAccepted = false;
    }
    this.privacyChecked = true;
  }

  async onPrivacyAgree(): Promise<void> {
    // 持久化同意状态
    try {
      if (this.appContext !== null) {
        const prefs: preferences.Preferences =
          await preferences.getPreferences(this.appContext, PREF_NAME);
        await prefs.put(PRIVACY_KEY, true);
        await prefs.flush();
      }
    } catch (e) {
      // 即使持久化失败也允许进入
    }

    // 同意后初始化数据库
    try {
      if (this.appContext !== null) {
        await DatabaseService.init(this.appContext);
      }
    } catch (e) {
      // DB init failure is non-fatal
    }

    this.privacyAccepted = true;
  }

  onPrivacyDisagree(): void {
    // 不同意则退出应用
    try {
      if (this.appContext !== null) {
        this.appContext.terminateSelf();
      }
    } catch (e) {
      // ignore
    }
  }

  build() {
    Column() {
      if (!this.privacyChecked) {
        // 加载中状态
        Column() {
          Text("加载中…")
            .fontSize(16)
            .fontColor($r("app.color.color_text_tertiary"))
        }
        .width("100%")
        .height("100%")
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor($r("app.color.bg_primary"))
      } else if (!this.privacyAccepted) {
        // 隐私政策弹窗
        this.buildPrivacyOverlay()
      } else {
        // 正常内容区
        Column() {
          Column() {
            if (this.currentTab === 0) {
              FortuneDrawContent({
                viewModel: this.fortuneViewModel,
                privacyAccepted: this.privacyAccepted
              })
            } else if (this.currentTab === 1) {
              WishContent({ viewModel: this.wishViewModel })
            } else {
              MineContent({ viewModel: this.mineViewModel })
            }
          }
          .width("100%")
          .layoutWeight(1)

          this.buildBottomNav()
        }
        .width("100%")
        .height("100%")
        .backgroundColor($r("app.color.bg_primary"))
      }
    }
    .width("100%")
    .height("100%")
    .backgroundColor($r("app.color.bg_primary"))
  }

  @Builder
  buildPrivacyOverlay() {
    Stack() {
      Column() {
        // 隐私政策卡片
        Column() {
          // 标题
          Text("隐私政策与用户协议")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r("app.color.color_text_primary"))
            .margin({ bottom: 6 })

          // 装饰线
          Row() {
            Column().width(40).height(1)
              .backgroundColor($r("app.color.color_gold")).opacity(0.3)
            Column().width(12)
            Column().width(40).height(1)
              .backgroundColor($r("app.color.color_gold")).opacity(0.3)
          }
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 16 })

          // 隐私政策正文（可滚动）
          Scroll() {
            Column() {
              Text("更新日期：2026年7月9日\n生效日期：2026年7月9日")
                .fontSize(11)
                .fontColor($r("app.color.color_text_tertiary"))
                .margin({ bottom: 12 })

              Text(
                "欢迎使用庙签！我们深知个人信息对您的重要性，并会尽全力保护您的个人信息安全。" +
                "本隐私政策旨在向您说明我们如何收集、使用和保护您的个人信息。请您在使用本应用前仔细阅读并理解本隐私政策。\n\n" +
                "一、我们收集的信息\n" +
                "庙签是一款纯本地运行的应用程序，我们不收集、不存储、不上传您的任何个人信息到远程服务器。" +
                "应用内的所有数据（包括签文记录、许愿内容、个人偏好设置等）均仅存储在您的设备本地。\n" +
                "为提供摇一摇抽签功能，本应用会使用您设备的加速度传感器数据。" +
                "传感器数据仅用于实时检测摇动动作以触发抽签动画，不会被存储或传输。\n" +
                "为提供个性化头像功能，在您主动选择从相册选取图片时，本应用会访问您的相册。" +
                "照片仅用于本地头像显示，不会上传至任何服务器。\n" +
                "为提供振动反馈功能，本应用会调用设备振动马达。" +
                "此功能仅用于增强交互体验，不涉及任何数据收集。\n\n" +
                "二、信息的存储\n" +
                "本应用所有数据均存储在您的设备本地数据库中，我们不会将您的数据上传至任何远程服务器。" +
                "您可以随时在应用内删除您的数据。卸载应用将清除所有本地数据。\n\n" +
                "三、第三方服务\n" +
                "本应用不集成任何第三方SDK，不嵌入任何第三方广告，不进行任何数据统计或用户行为分析。" +
                "本应用是纯本地化应用，不会与任何第三方共享您的信息。\n\n" +
                "四、您的权利\n" +
                "您可以随时查看、修改、删除应用内的所有数据。" +
                "如果您对本隐私政策有任何疑问，请联系我们。\n\n" +
                "五、隐私政策的更新\n" +
                "我们可能会适时更新本隐私政策。更新后的隐私政策将在应用内公布。" +
                "请您定期查看本隐私政策以了解最新内容。\n\n" +
                "六、联系我们\n" +
                "如果您对本隐私政策或个人信息保护有任何疑问，请通过以下方式联系我们：\n" +
                "邮箱：liu2305814584@163.com"
              )
                .fontSize(13)
                .fontColor($r("app.color.color_text_secondary"))
                .lineHeight(22)
                .width("100%")
            }
            .width("100%")
            .alignItems(HorizontalAlign.Start)
          }
          .width("100%")
          .constraintSize({ maxHeight: "50%" })
          .scrollBar(BarState.Off)

          // 分隔
          Column()
            .width("80%")
            .height(0.5)
            .backgroundColor($r("app.color.color_gold"))
            .opacity(0.2)
            .margin({ top: 14, bottom: 16 })

          // 按钮区域
          Row() {
            Button("不同意并退出")
              .layoutWeight(1)
              .height(44)
              .fontSize(15)
              .backgroundColor($r("app.color.bg_warm_mid"))
              .fontColor($r("app.color.color_text_secondary"))
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .borderRadius(22)
              .onClick(() => { this.onPrivacyDisagree(); })

            Button("同意并继续")
              .layoutWeight(1)
              .height(44)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .linearGradient({
                direction: GradientDirection.Top,
                colors: [
                  [$r("app.color.color_btn_red_mid"), 0],
                  [$r("app.color.color_btn_red_bottom"), 1]
                ]
              })
              .fontColor($r("app.color.color_text_on_dark"))
              .borderRadius(22)
              .margin({ left: 16 })
              .onClick(() => { this.onPrivacyAgree(); })
          }
          .width("100%")
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width("88%")
        .padding({ top: 22, bottom: 20, left: 22, right: 22 })
        .borderRadius(14)
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [
            [$r("app.color.color_card_bg"), 0],
            [$r("app.color.bg_warm_mid"), 1]
          ]
        })
        .border({ width: 1, color: $r("app.color.color_border_gold") })
        .shadow({ radius: 32, color: $r("app.color.color_shadow_modal"), offsetY: 12 })
      }
      .width("100%")
      .height("100%")
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width("100%")
    .height("100%")
    .backgroundColor($r("app.color.bg_primary"))
  }

  @Builder
  buildBottomNav() {
    Column() {
      Column()
        .width("55%")
        .height(1)
        .backgroundColor($r("app.color.color_gold"))
        .opacity(0.4)
        .borderRadius(0.5)

      Row() {
        this.buildTabItem(0, $r("app.string.tab_fortune_icon"), $r("app.string.tab_fortune"))
        this.buildTabItem(1, $r("app.string.tab_wish_icon"), $r("app.string.tab_wish"))
        this.buildTabItem(2, $r("app.string.tab_mine_icon"), $r("app.string.tab_mine"))
      }
      .width("100%")
      .height($r("app.float.nav_height"))
    }
    .width("100%")
    .linearGradient({
      direction: GradientDirection.Top,
      colors: [
        [$r("app.color.color_card_bg"), 0],
        [$r("app.color.bg_warm_mid"), 1]
      ]
    })
    .shadow({ radius: 14, color: "#12000000", offsetY: -3 })
  }

  @Builder
  buildTabItem(index: number, icon: ResourceStr, label: ResourceStr) {
    Column() {
      if (this.currentTab === index) {
        Column()
          .width(36)
          .height(3)
          .borderRadius(1.5)
          .backgroundColor($r("app.color.color_gold_dark"))
          .shadow({ radius: 6, color: "#50B8860B" })
          .margin({ bottom: 4 })
          .animation({ duration: 250, curve: Curve.EaseOut })
      } else {
        Column()
          .width(36)
          .height(3)
          .borderRadius(1.5)
          .backgroundColor(Color.Transparent)
          .margin({ bottom: 4 })
      }

      Text(icon)
        .fontSize($r("app.float.font_size_icon_md"))
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentTab === index ?
          $r("app.color.color_accent") : $r("app.color.color_text_tertiary"))
        .scale({ x: this.currentTab === index ? 1.1 : 1, y: this.currentTab === index ? 1.1 : 1 })
        .animation({ duration: 200, curve: Curve.EaseOut })

      Text(label)
        .fontSize($r("app.float.font_size_tab"))
        .fontColor(this.currentTab === index ?
          $r("app.color.color_accent") : $r("app.color.color_text_tertiary"))
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .height("100%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      if (this.currentTab !== index) {
        this.currentTab = index;
        if (index === 1) {
          this.wishViewModel.loadWishes();
        } else if (index === 2) {
          this.mineViewModel.loadData();
        }
      }
    })
  }
}
