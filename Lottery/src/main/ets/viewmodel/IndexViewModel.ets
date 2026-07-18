/**
 * @file 抽签页面ViewModel - 管理抽签动画状态与随机抽取逻辑
 * @author
 */
import { FortuneService } from "../service/FortuneService";
import { FortuneModel } from "../model/FortuneModel";

export type DrawState = "idle" | "shaking" | "flying" | "revealing" | "result";

@ObservedV2
export class IndexViewModel {
  @Trace state: DrawState = "idle";
  @Trace result: FortuneModel | null = null;
  @Trace errorMessage: string = "";
  private animTimer: number = 0;
  private apiResult: FortuneModel | null = null;

  isIdle(): boolean {
    return this.state === "idle";
  }

  isDrawing(): boolean {
    return this.state === "shaking" || this.state === "flying" || this.state === "revealing";
  }

  isResult(): boolean {
    return this.state === "result";
  }

  async drawFortune(): Promise<void> {
    if (this.state !== "idle") {
      return;
    }

    // 清除上次可能遗留的错误
    this.errorMessage = "";

    // 先检查签筒是否为空，避免动画卡住
    const count: number = await FortuneService.getFortuneCount();
    if (count === 0) {
      this.errorMessage = "签筒为空，请先添加签文";
      return;
    }

    // Reset
    this.apiResult = null;
    this.result = null;
    this.state = "shaking";

    // 并行发起随机抽取
    FortuneService.drawRandom().then((fortune: FortuneModel | null) => {
      if (fortune !== null) {
        this.apiResult = fortune;
      }
    }).catch(() => {
      this.apiResult = null;
    });

    // 阶段2：签条飞出 (600ms后)
    this.animTimer = setTimeout(() => {
      if (this.apiResult === null) {
        this.state = "idle";
        this.errorMessage = "签筒为空，请先添加签文";
        return;
      }
      this.state = "flying";
    }, 600);

    // 阶段3：签条展开 (1300ms后)
    this.animTimer = setTimeout(() => {
      if (this.apiResult === null) {
        return;
      }
      this.state = "revealing";
    }, 1300);

    // 阶段4：显示结果 (1900ms后)
    this.animTimer = setTimeout(() => {
      if (this.apiResult === null) {
        return;
      }
      this.result = this.apiResult;
      this.state = "result";
      this.apiResult = null;
    }, 1900);
  }

  resetDraw(): void {
    this.clearAllTimers();
    this.apiResult = null;
    this.result = null;
    this.errorMessage = "";
    this.state = "idle";
  }

  clearError(): void {
    this.errorMessage = "";
  }

  clearAllTimers(): void {
    if (this.animTimer !== 0) {
      clearTimeout(this.animTimer);
      this.animTimer = 0;
    }
  }
}
