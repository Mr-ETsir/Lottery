import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from "@kit.AbilityKit";
import { hilog } from "@kit.PerformanceAnalysisKit";
import { window } from "@kit.ArkUI";

const DOMAIN: number = 0x0000;

export default class LotteryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, "Lottery", "Failed to set colorMode. Cause: %{public}s", JSON.stringify(err));
    }
    hilog.info(DOMAIN, "Lottery", "%{public}s", "Ability onCreate");
  }

  onDestroy(): void {
    hilog.info(DOMAIN, "Lottery", "%{public}s", "Ability onDestroy");
  }

  async onWindowStageCreate(windowStage: window.WindowStage): Promise<void> {
    hilog.info(DOMAIN, "Lottery", "%{public}s", "Ability onWindowStageCreate");

    // 隐私合规：不在同意隐私政策前初始化数据库或获取用户信息
    windowStage.loadContent("pages/MainPage", (err) => {
      if (err.code) {
        hilog.error(DOMAIN, "Lottery", "Failed to load the content. Cause: %{public}s", JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, "Lottery", "Succeeded in loading the content.");
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, "Lottery", "%{public}s", "Ability onWindowStageDestroy");
  }

  onForeground(): void {
    hilog.info(DOMAIN, "Lottery", "%{public}s", "Ability onForeground");
  }

  onBackground(): void {
    hilog.info(DOMAIN, "Lottery", "%{public}s", "Ability onBackground");
  }
}
