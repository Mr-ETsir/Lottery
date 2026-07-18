/**
 * @file 许愿墙页面 - 愿望CRUD管理（古典寺庙+新国潮融合风格）
 * @author
 */
import { WishViewModel } from "../viewmodel/WishViewModel";
import { WishModel } from "../model/WishModel";

@ComponentV2
export struct WishContent {
  @Param viewModel: WishViewModel = new WishViewModel();

  aboutToAppear(): void {
    this.viewModel.loadWishes();
  }

  build() {
    Stack() {
      Column() {
        // 标题区
        this.buildPageHeader()

        // Tab 切换器
        this.buildTabSwitcher()

        // 已还愿批量删除按钮
        if (this.viewModel.activeTab === "fulfilled" && this.viewModel.wishes.length > 0) {
          Row() {
            Blank()
            Button(this.viewModel.batchDeleteMode ? "取消" : "批量删除")
              .fontSize($r("app.float.font_size_small"))
              .height(28)
              .backgroundColor($r("app.color.color_card_bg"))
              .fontColor($r("app.color.color_text_secondary"))
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .borderRadius(14)
              .padding({ left: 12, right: 12 })
              .onClick(() => { this.viewModel.toggleBatchDeleteMode(); })
          }
          .width("100%")
          .margin({ bottom: 10 })
        }

        // 列表或空状态
        if (this.viewModel.wishes.length === 0) {
          this.buildEmptyState();
        } else {
          List() {
            ForEach(this.viewModel.wishes, (wish: WishModel) => {
              ListItem() {
                this.buildWishCard(wish);
              }
            })
          }
          .width("100%")
          .layoutWeight(1)
          .padding({ left: 4, right: 4 })
        }

        // 批量删除操作栏
        if (this.viewModel.batchDeleteMode && this.viewModel.activeTab === "fulfilled") {
          Row() {
            Text(`已选 ${this.viewModel.selectedWishIds.length} 项`)
              .fontSize($r("app.float.font_size_caption"))
              .fontColor($r("app.color.color_text_secondary"))

            Blank()

            Button("删除选中")
              .fontSize($r("app.float.font_size_small"))
              .height(34)
              .backgroundColor($r("app.color.color_danger"))
              .fontColor($r("app.color.color_text_on_dark"))
              .fontWeight(FontWeight.Bold)
              .borderRadius(15)
              .padding({ left: 16, right: 16 })
              .enabled(this.viewModel.selectedWishIds.length > 0)
              .opacity(this.viewModel.selectedWishIds.length > 0 ? 1 : 0.4)
              .onClick(() => { this.viewModel.batchDeleteWishes(); })
          }
          .width("100%")
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .borderRadius(12)
          .backgroundColor($r("app.color.color_card_bg"))
          .border({ width: 1, color: $r("app.color.color_border_gold") })
          .margin({ bottom: 8 })
        }

        // 悬浮添加按钮 — 批量删除模式时隐藏避免重叠
        if (!this.viewModel.batchDeleteMode) {
          this.buildFAB()
        }
      }
      .width("100%")
      .height("100%")
      .padding({ left: $r("app.float.space_md"), right: $r("app.float.space_md") })

      // 弹窗层
      if (this.viewModel.showModal) {
        this.buildWishModal();
      }
      if (this.viewModel.showDeleteConfirm) {
        this.buildConfirmDialog(
          $r("app.string.wish_confirm_delete"),
          () => { this.viewModel.confirmDeleteWish(); },
          () => { this.viewModel.hideDeleteConfirm(); }
        );
      }
      if (this.viewModel.showFulfillConfirm) {
        this.buildConfirmDialog(
          $r("app.string.wish_confirm_fulfill"),
          () => { this.viewModel.confirmFulfillWish(); },
          () => { this.viewModel.hideFulfillConfirm(); }
        );
      }
    }
    .width("100%")
    .height("100%")
  }

  @Builder
  buildPageHeader() {
    Row() {
      Column().width(36).height(1).backgroundColor($r("app.color.color_gold")).opacity(0.25)
      Text($r("app.string.gold_separator"))
        .fontSize(10)
        .fontColor($r("app.color.color_divider_gold"))
      Text($r("app.string.wish_page_title"))
        .fontSize($r("app.float.font_size_title"))
        .fontWeight(FontWeight.Bold)
        .fontColor($r("app.color.color_text_primary"))
        .letterSpacing(8)
      Text($r("app.string.gold_separator"))
        .fontSize(10)
        .fontColor($r("app.color.color_divider_gold"))
      Column().width(36).height(1).backgroundColor($r("app.color.color_gold")).opacity(0.25)
    }
    .margin({ top: 14, bottom: 4 })
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)

    Text($r("app.string.wish_tagline"))
      .fontSize($r("app.float.font_size_small"))
      .fontColor($r("app.color.color_gold_dark"))
      .letterSpacing(4)
      .margin({ bottom: 16 })
  }

  @Builder
  buildTabSwitcher() {
    Row() {
      this.buildTab("active", $r("app.string.wish_active_tab"))
      this.buildTab("fulfilled", $r("app.string.wish_fulfilled_tab"))
    }
    .height(36)
    .borderRadius(18)
    .backgroundColor($r("app.color.color_tab_active_bg"))
    .padding({ left: 3, right: 3 })
    .margin({ bottom: 16 })
  }

  @Builder
  buildTab(tabValue: string, label: ResourceStr) {
    Text(label)
      .fontSize($r("app.float.font_size_caption"))
      .fontWeight(this.viewModel.activeTab === tabValue ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.viewModel.activeTab === tabValue ?
        $r("app.color.color_text_on_dark") : $r("app.color.color_text_secondary"))
      .textAlign(TextAlign.Center)
      .constraintSize({ minWidth: 80 })
      .padding({ top: 6, bottom: 6, left: 20, right: 20 })
      .borderRadius(16)
      .backgroundColor(this.viewModel.activeTab === tabValue ?
        $r("app.color.color_accent") : Color.Transparent)
      .shadow(this.viewModel.activeTab === tabValue ?
        { radius: 6, color: "#308B1A1A", offsetY: 2 } :
        { radius: 0, color: Color.Transparent })
      .animation({ duration: 250, curve: Curve.EaseOut })
      .onClick(() => { this.viewModel.switchTab(tabValue); })
  }

  @Builder
  buildEmptyState() {
    Column() {
      // 双层鎏金装饰环
      Stack() {
        Column()
          .width(80)
          .height(80)
          .borderRadius(40)
          .border({ width: 2, color: $r("app.color.color_border_gold") })

        Column()
          .width(56)
          .height(56)
          .borderRadius(28)
          .border({ width: 1, color: "#C9A04B20" })
      }
      .margin({ bottom: 20 })

      Text($r("app.string.wish_empty_title"))
        .fontSize($r("app.float.font_size_body"))
        .fontColor($r("app.color.color_text_tertiary"))
        .fontWeight(FontWeight.Medium)
      Text($r("app.string.wish_empty_hint"))
        .fontSize($r("app.float.font_size_small"))
        .fontColor($r("app.color.color_text_muted"))
        .margin({ top: 6 })
    }
    .width("100%")
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildWishCard(wish: WishModel) {
    Column() {
      // 批量模式勾选框
      if (this.viewModel.batchDeleteMode && wish.status === "fulfilled") {
        Row() {
          Column() {
            Text(this.viewModel.isWishSelected(wish.id) ? "✓" : "")
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor($r("app.color.color_text_on_dark"))
          }
          .width(22)
          .height(22)
          .borderRadius(11)
          .border({ width: 2, color: this.viewModel.isWishSelected(wish.id) ?
            $r("app.color.color_accent") : $r("app.color.color_border_light") })
          .backgroundColor(this.viewModel.isWishSelected(wish.id) ?
            $r("app.color.color_accent") : Color.Transparent)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
        .width("100%")
        .justifyContent(FlexAlign.End)
        .margin({ bottom: 4 })
      }

      // 愿望内容
      Text(wish.content)
        .fontSize($r("app.float.font_size_body"))
        .fontColor(wish.status === "active" ?
          $r("app.color.color_text_primary") : $r("app.color.color_text_tertiary"))
        .lineHeight(22)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width("100%")

      // 日期 + 操作按钮同行
      Row() {
        Text(wish.createdAt)
          .fontSize(10)
          .fontColor($r("app.color.color_text_muted"))

        Blank()

        if (!this.viewModel.batchDeleteMode && wish.status === "active") {
          Button($r("app.string.wish_fulfill_btn"))
            .fontSize(10)
            .height(24)
            .fontColor($r("app.color.color_text_on_dark"))
            .backgroundColor($r("app.color.color_gold_dark"))
            .borderRadius(10)
            .padding({ left: 8, right: 8 })
            .onClick(() => { this.viewModel.showFulfillConfirmDialog(wish); })

          Button($r("app.string.wish_edit_btn"))
            .fontSize(10)
            .height(24)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_text_secondary"))
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .borderRadius(10)
            .padding({ left: 8, right: 8 })
            .margin({ left: 4 })
            .onClick(() => { this.viewModel.openEditModal(wish); })

          Button($r("app.string.wish_delete_btn"))
            .fontSize(10)
            .height(24)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_danger"))
            .border({ width: 1, color: $r("app.color.color_danger_border") })
            .borderRadius(10)
            .padding({ left: 8, right: 8 })
            .margin({ left: 4 })
            .onClick(() => { this.viewModel.showDeleteConfirmDialog(wish); })
        } else if (!this.viewModel.batchDeleteMode) {
          Button($r("app.string.wish_delete_btn"))
            .fontSize(10)
            .height(24)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_danger"))
            .border({ width: 1, color: $r("app.color.color_danger_border") })
            .borderRadius(10)
            .padding({ left: 8, right: 8 })
            .onClick(() => { this.viewModel.showDeleteConfirmDialog(wish); })
        }
      }
      .width("100%")
      .alignItems(VerticalAlign.Center)
      .margin({ top: 6 })
    }
    .width("100%")
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .borderRadius(8)
    .backgroundColor(wish.status === "active" ?
      $r("app.color.color_card_bg") : $r("app.color.bg_warm_mid"))
    .border({
      width: 0.5,
      color: $r("app.color.color_border_gold"),
      style: BorderStyle.Solid
    })
    .shadow({ radius: 3, color: $r("app.color.color_shadow_card"), offsetY: 1 })
    .opacity(wish.status === "fulfilled" ? 0.55 : 1)
    .margin({ top: 3, bottom: 3 })
    .onClick(() => {
      if (this.viewModel.batchDeleteMode && wish.status === "fulfilled") {
        this.viewModel.toggleWishSelection(wish.id);
      }
    })
  }

  @Builder
  buildFAB() {
    Column() {
      Button() {
        Text("+")
          .fontSize(30)
          .fontColor($r("app.color.color_text_on_dark"))
          .fontWeight(FontWeight.Lighter)
      }
      .width($r("app.float.fab_size"))
      .height($r("app.float.fab_size"))
      .borderRadius(28)
      .linearGradient({
        direction: GradientDirection.Top,
        colors: [
          [$r("app.color.color_btn_red_top"), 0],
          [$r("app.color.color_btn_red_mid"), 0.3],
          [$r("app.color.color_btn_red_bottom"), 1]
        ]
      })
      .shadow({ radius: 14, color: "#508B1A1A", offsetY: 3 })
      .border({ width: 1, color: "#C9A04B40" })
      .onClick(() => { this.viewModel.openAddModal(); })
    }
    .width(58)
    .height(58)
    .borderRadius(29)
    .border({ width: 1, color: "#C9A04B30" })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .position({ right: 16, bottom: 16 })
  }

  @Builder
  buildWishModal() {
    Stack() {
      Column() {
        Column() {
          // 标题 + 装饰线放在同一行 → 横矩形风格
          Row() {
            Text(this.viewModel.editingWish !== null ?
              $r("app.string.wish_edit_title") : $r("app.string.wish_add_title"))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r("app.color.color_text_primary"))

            Blank()

            // 鎏金装饰线在右侧
            Column()
              .width(36)
              .height(1.5)
              .backgroundColor($r("app.color.color_gold"))
              .opacity(0.5)
              .borderRadius(1)
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
          .margin({ bottom: 12 })

          TextArea({ text: this.viewModel.modalContent,
            placeholder: $r("app.string.wish_input_placeholder") })
            .height(100)
            .maxLength(200)
            .fontSize($r("app.float.font_size_body"))
            .backgroundColor($r("app.color.bg_primary"))
            .borderRadius(8)
            .padding(12)
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .onChange((value: string) => { this.viewModel.updateModalContent(value); })

          Text(`${this.viewModel.modalContent.length} / 200`)
            .fontSize($r("app.float.font_size_small"))
            .fontColor($r("app.color.color_text_muted"))
            .width("100%")
            .textAlign(TextAlign.End)
            .margin({ top: 4, bottom: 14 })

          Row() {
            Button($r("app.string.cancel"))
              .layoutWeight(1)
              .height(42)
              .backgroundColor($r("app.color.color_card_bg"))
              .fontColor($r("app.color.color_text_secondary"))
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .borderRadius(18)
              .onClick(() => { this.viewModel.closeModal(); })

            Button($r("app.string.wish_submit_btn"))
              .layoutWeight(1)
              .height(42)
              .linearGradient({
                direction: GradientDirection.Top,
                colors: [
                  [$r("app.color.color_btn_red_mid"), 0],
                  [$r("app.color.color_btn_red_bottom"), 1]
                ]
              })
              .fontColor($r("app.color.color_text_on_dark"))
              .fontWeight(FontWeight.Bold)
              .borderRadius(18)
              .margin({ left: 12 })
              .enabled(this.viewModel.canSubmit())
              .opacity(this.viewModel.canSubmit() ? 1 : 0.35)
              .onClick(() => { this.viewModel.submitWish(); })
          }
          .width("100%")
        }
        .width("92%")
        .padding({ top: 16, bottom: 16, left: 18, right: 18 })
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
      .backgroundColor($r("app.color.color_overlay_dark"))
      .onClick(() => { this.viewModel.closeModal(); })
    }
    .width("100%")
    .height("100%")
    .position({ x: 0, y: 0 })
    .zIndex(100)
  }

  @Builder
  buildConfirmDialog(message: ResourceStr, onConfirm: () => void, onCancel: () => void) {
    Stack() {
      Column() {
        // 左侧金线 + 文字 + 右侧金线 = 横矩形标题行
        Row() {
          Column().width(28).height(1).backgroundColor($r("app.color.color_gold")).opacity(0.3)
          Text(message)
            .fontSize($r("app.float.font_size_body"))
            .fontColor($r("app.color.color_text_primary"))
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
          Column().width(28).height(1).backgroundColor($r("app.color.color_gold")).opacity(0.3)
        }
        .width("100%")
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 18 })

        Row() {
          Button($r("app.string.cancel"))
            .layoutWeight(1)
            .height(42)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_text_secondary"))
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .borderRadius(18)
            .onClick(onCancel)

          Button($r("app.string.confirm"))
            .layoutWeight(1)
            .height(42)
            .linearGradient({
              direction: GradientDirection.Top,
              colors: [
                [$r("app.color.color_btn_red_mid"), 0],
                [$r("app.color.color_btn_red_bottom"), 1]
              ]
            })
            .fontColor($r("app.color.color_text_on_dark"))
            .fontWeight(FontWeight.Bold)
            .borderRadius(18)
            .margin({ left: 12 })
            .onClick(onConfirm)
        }
        .width("100%")
      }
      .width("88%")
      .padding({ top: 18, bottom: 16, left: 20, right: 20 })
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
    .position({ x: 0, y: 0 })
    .alignContent(Alignment.Center)
    .backgroundColor($r("app.color.color_overlay_dark"))
    .zIndex(101)
    .onClick(onCancel)
  }
}
