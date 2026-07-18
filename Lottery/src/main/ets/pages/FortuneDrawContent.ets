/**
 * @file 抽签页面 - 签筒动画、摇一摇抽签、结果展示（古典寺庙+新国潮融合风格）
 * @author
 */
import { IndexViewModel } from "../viewmodel/IndexViewModel";
import { SensorService } from "../service/SensorService";

@ComponentV2
export struct FortuneDrawContent {
  @Param viewModel: IndexViewModel = new IndexViewModel();
  @Param privacyAccepted: boolean = false;
  @Local tubeShakeOffset: number = 0;
  @Local flyingStickY: number = 0;
  @Local flyingStickX: number = 0;
  @Local flyingStickRotate: number = 0;
  @Local flyingStickOpacity: number = 0;
  @Local revealingStickScale: number = 1;
  @Local revealingStickOpacity: number = 1;
  @Local resultCardOpacity: number = 0;
  @Local resultCardScale: number = 0.85;
  @Local resultCardTranslateY: number = 30;
  @Local stickWobbleX: number[] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
  @Local stickWobbleY: number[] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
  @Local isAnimating: boolean = false;
  private shakeTimer: number = 0;
  private wobbleTimer: number = 0;

  aboutToAppear(): void {
    // 隐私合规：仅当用户同意隐私政策后才启动传感器
    if (this.privacyAccepted) {
      SensorService.init(() => {
        if (!this.viewModel.isIdle() || this.isAnimating) {
          return;
        }
        this.onDraw();
      });
    }
  }

  aboutToDisappear(): void {
    SensorService.destroy();
    this.clearShakeTimer();
    this.stopStickWobble();
    this.viewModel.clearAllTimers();
  }

  clearShakeTimer(): void {
    if (this.shakeTimer !== 0) {
      clearTimeout(this.shakeTimer);
      this.shakeTimer = 0;
    }
  }

  async onDraw(): Promise<void> {
    // 先检查签筒是否为空，避免空签筒时动画卡住
    await this.viewModel.drawFortune();
    if (this.viewModel.errorMessage.length > 0) {
      return;
    }
    SensorService.vibrate(80);
    this.isAnimating = true;
    this.playShakeAnimation();
    this.startStickWobble();
  }

  startStickWobble(): void {
    const wobbleLoop = (): void => {
      if (!this.isAnimating) {
        return;
      }
      const newX: number[] = [];
      const newY: number[] = [];
      for (let i = 0; i < 10; i++) {
        newX[i] = (Math.random() - 0.5) * 10;
        newY[i] = (Math.random() - 0.5) * 4;
      }
      this.stickWobbleX = newX;
      this.stickWobbleY = newY;
      this.wobbleTimer = setTimeout(wobbleLoop, 60);
    };
    wobbleLoop();
  }

  stopStickWobble(): void {
    if (this.wobbleTimer !== 0) {
      clearTimeout(this.wobbleTimer);
      this.wobbleTimer = 0;
    }
    const zeros: number[] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
    this.stickWobbleX = zeros;
    this.stickWobbleY = zeros;
  }

  playShakeAnimation(): void {
    const shakePattern: number[] = [-12, 9, -7, 5, -4, 2, 0];
    let delay: number = 0;
    for (let i = 0; i < shakePattern.length; i++) {
      const offset: number = shakePattern[i];
      this.shakeTimer = setTimeout(() => {
        this.tubeShakeOffset = offset;
      }, delay);
      delay += 70;
    }

    // 签条飞出阶段 — 同时停止筒内签条晃动
    this.shakeTimer = setTimeout(() => {
      this.stopStickWobble();
      animateTo({ duration: 400, curve: Curve.EaseOut }, () => {
        this.flyingStickY = -55;
        this.flyingStickX = 20;
        this.flyingStickRotate = -15;
        this.flyingStickOpacity = 1;
      });
    }, 550);

    // 签条绽放消失阶段
    this.shakeTimer = setTimeout(() => {
      animateTo({ duration: 450, curve: Curve.EaseIn }, () => {
        this.revealingStickScale = 3.5;
        this.revealingStickOpacity = 0;
      });
    }, 1200);

    // 结果卡片入场阶段
    this.shakeTimer = setTimeout(() => {
      animateTo({ duration: 500, curve: Curve.EaseOut }, () => {
        this.resultCardOpacity = 1;
        this.resultCardScale = 1;
        this.resultCardTranslateY = 0;
      });
      this.isAnimating = false;
    }, 1700);
  }

  resetAnimationState(): void {
    this.clearShakeTimer();
    this.stopStickWobble();
    this.isAnimating = false;
    this.tubeShakeOffset = 0;
    this.flyingStickY = 0;
    this.flyingStickX = 0;
    this.flyingStickRotate = 0;
    this.flyingStickOpacity = 0;
    this.revealingStickScale = 1;
    this.revealingStickOpacity = 1;
    this.resultCardOpacity = 0;
    this.resultCardScale = 0.85;
    this.resultCardTranslateY = 30;
  }

  onRetry(): void {
    SensorService.resetBaseline();
    this.viewModel.resetDraw();
    this.resetAnimationState();
  }

  build() {
    Stack() {
      Scroll() {
        Column() {
          if (this.viewModel.isResult() && this.viewModel.result !== null) {
            this.buildResultCard();
          } else {
            this.buildTubeSection();
          }
        }
        .width("100%")
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
      .width("100%")
      .height("100%")
      .scrollBar(BarState.Off)
    }
    .width("100%")
    .height("100%")
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [$r("app.color.bg_warm_light"), 0],
        [$r("app.color.bg_primary"), 0.4],
        [$r("app.color.bg_warm_dark"), 1]
      ]
    })
  }

  @Builder
  buildTubeSection() {
    Column() {
      Row() {
        Column().width(40).height(1).backgroundColor($r("app.color.color_gold")).opacity(0.2)
        Column().width(12)
        Column().width(40).height(1).backgroundColor($r("app.color.color_gold")).opacity(0.2)
      }
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 22 })

      Text($r("app.string.app_title"))
        .fontSize($r("app.float.font_size_hero"))
        .fontWeight(FontWeight.Bold)
        .fontColor($r("app.color.color_accent_dark"))
        .letterSpacing(14)
        .margin({ bottom: 6 })

      Text($r("app.string.app_subtitle"))
        .fontSize($r("app.float.font_size_caption"))
        .fontColor($r("app.color.color_gold_dark"))
        .letterSpacing(8)
        .margin({ bottom: 24 })

      this.buildFortuneTube()

      if (this.viewModel.errorMessage.length > 0) {
        Text(this.viewModel.errorMessage)
          .fontSize($r("app.float.font_size_caption"))
          .fontColor($r("app.color.color_danger"))
          .margin({ top: 20, bottom: 18 })
      } else {
        Text(this.viewModel.isDrawing() ?
          $r("app.string.drawing_hint") : $r("app.string.shake_hint"))
          .fontSize($r("app.float.font_size_caption"))
          .fontColor($r("app.color.color_text_tertiary"))
          .margin({ top: 20, bottom: 18 })
      }

      this.buildDrawButton()
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildFortuneTube() {
    Column() {
      Stack() {
        Row() {
          ForEach([0, 1, 2, 3, 4, 5, 6, 7, 8, 9], (i: number) => {
            Column() {
              Stack() {
                Column()
                  .width(5)
                  .height(9)
                  .borderRadius({ topLeft: 2, topRight: 2 })
                  .backgroundColor("#C0392B")
                Column()
                  .width(2)
                  .height(6)
                  .borderRadius(1)
                  .backgroundColor("#E0505080")
                  .margin({ top: 1 })
              }
            }
            .width(9)
            .height(62 + (i % 5) * 3)
            .borderRadius(4)
            .linearGradient({
              direction: GradientDirection.Left,
              colors: i % 2 === 0 ?
                [["#F5E6C8", 0], ["#E8C898", 0.6], ["#DEB887", 1]] :
                [["#FAEBD7", 0], ["#ECD5B0", 0.6], ["#E8D5B0", 1]]
            })
            .border({ width: 0.5, color: "#C8A88060" })
            .shadow({ radius: 2, color: "#18000000", offsetY: 1 })
            .alignItems(HorizontalAlign.Center)
            .margin({ left: 1, right: 1 })
            .translate({ x: this.stickWobbleX[i], y: this.stickWobbleY[i] })
          })
        }
        .width(160)
        .justifyContent(FlexAlign.Center)
      }
      .width(160)
      .height(60)
      .clip(false)

      Column()
        .width(164)
        .height(6)
        .borderRadius(3)
        .linearGradient({
          direction: GradientDirection.Top,
          colors: [
            ["#B8964A", 0],
            ["#A07830", 0.5],
            ["#8B6520", 1]
          ]
        })
        .shadow({ radius: 2, color: "#30907020" })

      Stack() {
        Column() {
          Column().width("85%").height(1).backgroundColor("#C9A04B").opacity(0.25).borderRadius(0.5).margin({ top: 14 })
          Column().width("85%").height(1).backgroundColor("#C9A04B").opacity(0.18).borderRadius(0.5).margin({ top: 22 })
          Column().width("85%").height(1).backgroundColor("#C9A04B").opacity(0.25).borderRadius(0.5).margin({ top: 22 })
          Column().width("85%").height(1).backgroundColor("#C9A04B").opacity(0.18).borderRadius(0.5).margin({ top: 22 })
        }
        .width(160)
        .height(200)
        .linearGradient({
          direction: GradientDirection.Top,
          colors: [
            ["#A07048", 0],
            ["#8B5E34", 0.15],
            ["#7A4F2A", 0.5],
            ["#684220", 0.85],
            ["#5A3618", 1]
          ]
        })
        .alignItems(HorizontalAlign.Center)

        Column()
          .width(30)
          .height(200)
          .linearGradient({
            direction: GradientDirection.Left,
            colors: [
              ["#FFFFFF00", 1],
              ["#FFFFFF08", 0.7],
              ["#FFFFFF12", 0.3],
              ["#FFFFFF00", 0]
            ]
          })
          .position({ left: 4, top: 0 })

        Column()
          .width(24)
          .height(200)
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [
              ["#00000000", 1],
              ["#00000010", 0.5],
              ["#00000025", 0]
            ]
          })
          .position({ right: 0, top: 0 })
      }
      .width(160)
      .height(200)

      Column()
        .width(166)
        .height(8)
        .borderRadius({ bottomLeft: 6, bottomRight: 6 })
        .linearGradient({
          direction: GradientDirection.Top,
          colors: [
            ["#B8964A", 0],
            ["#8B6520", 0.5],
            ["#6B4A10", 1]
          ]
        })
        .shadow({ radius: 4, color: "#406B4A10", offsetY: 2 })

      Column() {
        Column()
          .width(8)
          .height(14)
          .borderRadius({ topLeft: 3, topRight: 3 })
          .backgroundColor("#C0392B")
        Text("签")
          .fontSize(9)
          .fontColor("#8B4513")
          .fontWeight(FontWeight.Bold)
          .margin({ top: 4 })
      }
      .width(12)
      .height(110)
      .borderRadius(6)
      .linearGradient({
        direction: GradientDirection.Left,
        colors: [["#FAEBD7", 0], ["#E8D5B0", 1]]
      })
      .border({ width: 1, color: $r("app.color.color_gold") })
      .alignItems(HorizontalAlign.Center)
      .shadow({ radius: 8, color: "#30000000", offsetY: 2 })
      .position({ x: 74, y: -25 })
      .translate({ x: this.flyingStickX, y: this.flyingStickY })
      .rotate({ angle: this.flyingStickRotate })
      .opacity(this.flyingStickOpacity)
      .scale({ x: this.revealingStickScale, y: this.revealingStickScale })
    }
    .alignItems(HorizontalAlign.Center)
    .borderRadius(10)
    .translate({ x: this.tubeShakeOffset })
    .animation({ duration: 70, curve: Curve.EaseInOut })
  }

  @Builder
  buildDrawButton() {
    Button($r("app.string.draw_button"))
      .fontSize($r("app.float.font_size_button"))
      .fontWeight(FontWeight.Medium)
      .fontColor($r("app.color.color_text_primary"))
      .height(50)
      .borderRadius(25)
      .linearGradient({
        direction: GradientDirection.Top,
        colors: [
          [$r("app.color.color_card_bg"), 0],
          [$r("app.color.bg_warm_mid"), 1]
        ]
      })
      .border({ width: 1.5, color: $r("app.color.color_gold") })
      .shadow({ radius: 10, color: $r("app.color.color_shadow_button"), offsetY: 3 })
      .enabled(this.viewModel.isIdle())
      .opacity(this.viewModel.isIdle() ? 1 : 0.5)
      .onClick(() => { this.onDraw(); })
  }

  @Builder
  buildResultCard() {
    Column() {
      Column() {
        Text(this.viewModel.result!.level)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor("#FFFFFF")
          .padding({ left: 28, right: 28, top: 8, bottom: 8 })
          .borderRadius(10)
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [
              [this.viewModel.result!.color, 0],
              [this.viewModel.result!.color + "CC", 1]
            ]
          })
          .shadow({ radius: 6, color: this.viewModel.result!.color + "40", offsetY: 2 })

        Text(this.viewModel.result!.text)
          .fontSize(15)
          .fontColor($r("app.color.color_text_primary"))
          .textAlign(TextAlign.Center)
          .lineHeight(28)
          .width("100%")
          .margin({ top: 16 })
          .padding({ left: 8, right: 8 })

        Text(this.viewModel.result!.blessing)
          .fontSize(13)
          .fontColor($r("app.color.color_gold_dark"))
          .fontWeight(FontWeight.Medium)
          .letterSpacing(2)
          .textAlign(TextAlign.Center)
          .width("100%")
          .margin({ top: 14 })
      }
      .width("90%")
      .padding({ top: 22, bottom: 22, left: 20, right: 20 })
      .borderRadius(16)
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [
          [$r("app.color.color_card_bg"), 0],
          [$r("app.color.bg_warm_mid"), 0.5],
          ["#F5EDDF", 1]
        ]
      })
      .border({ width: 1, color: $r("app.color.color_border_gold") })
      .shadow({ radius: 20, color: "#1A000000", offsetY: 6 })
      .opacity(this.resultCardOpacity)
      .scale({ x: this.resultCardScale, y: this.resultCardScale })
      .translate({ y: this.resultCardTranslateY })

      Button($r("app.string.retry_button"))
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r("app.color.color_accent"))
        .height(46)
        .borderRadius(23)
        .backgroundColor($r("app.color.color_card_bg"))
        .border({ width: 1, color: $r("app.color.color_gold") })
        .margin({ top: 18 })
        .shadow({ radius: 6, color: "#12000000", offsetY: 2 })
        .onClick(() => { this.onRetry(); })
    }
    .alignItems(HorizontalAlign.Center)
  }
}
