/**
 * @file 个人中心页面 - 签筒管理、抽签历史、用户信息（古典寺庙+新国潮融合风格）
 * @author
 */
import { MineViewModel, AVATAR_COLORS } from "../viewmodel/MineViewModel";
import { FortuneModel } from "../model/FortuneModel";
import { HistoryModel } from "../model/HistoryModel";
import { photoAccessHelper } from "@kit.MediaLibraryKit";

const LEVEL_OPTIONS: string[] = ["上上签", "上吉签", "中吉签", "中平签", "下下签"];
const COLOR_OPTIONS: string[] = ["#C59B3C", "#D4A017", "#5B8C5A", "#8B7D72", "#999999"];

@ComponentV2
export struct MineContent {
  @Param viewModel: MineViewModel = new MineViewModel();

  aboutToAppear(): void {
    this.viewModel.loadData();
  }

  build() {
    Stack() {
      Scroll() {
        Column() {
          this.buildUserCard();
          this.buildFortunePoolSection();
          if (this.viewModel.fortuneBatchMode) {
            this.buildBatchBar("fortune");
          }
          this.buildHistorySection();
          if (this.viewModel.historyBatchMode) {
            this.buildBatchBar("history");
          }
          this.buildFeedbackSection();
          Column().height(28)
        }
        .width("100%")
        .padding({ left: $r("app.float.space_md"), right: $r("app.float.space_md") })
      }
      .width("100%")
      .height("100%")

      // 弹窗层
      if (this.viewModel.showNicknameModal) {
        this.buildEditModal("nickname");
      }
      if (this.viewModel.showSignatureModal) {
        this.buildEditModal("signature");
      }
      if (this.viewModel.showAvatarChoice) {
        this.buildAvatarChoiceModal();
      }
      if (this.viewModel.showAvatarPicker) {
        this.buildAvatarPickerModal();
      }
      if (this.viewModel.showFortuneModal) {
        this.buildFortuneFormModal();
      }
      if (this.viewModel.showNoteModal) {
        this.buildNoteModal();
      }
      if (this.viewModel.showFortuneDeleteConfirm) {
        this.buildConfirmDialog(
          $r("app.string.mine_confirm_delete_fortune"),
          () => { this.viewModel.confirmDeleteFortune(); },
          () => { this.viewModel.hideFortuneDeleteConfirm(); }
        );
      }
      if (this.viewModel.showHistoryDeleteConfirm) {
        this.buildConfirmDialog(
          $r("app.string.mine_confirm_delete_history"),
          () => { this.viewModel.confirmDeleteHistory(); },
          () => { this.viewModel.hideHistoryDeleteConfirm(); }
        );
      }
    }
    .width("100%")
    .height("100%")
  }

  // ==================== 用户卡片 ====================

  @Builder
  buildUserCard() {
    Column() {
      Row() {
        // 头像 - 点击选择照片或配色
        Stack() {
          if (this.viewModel.avatarUri.length > 0) {
            Image(this.viewModel.avatarUri)
              .width($r("app.float.avatar_size"))
              .height($r("app.float.avatar_size"))
              .borderRadius(38)
              .objectFit(ImageFit.Cover)
          } else {
            Column() {
              Text(this.viewModel.nickname.charAt(0))
                .fontSize($r("app.float.font_size_icon_lg"))
                .fontWeight(FontWeight.Bold)
                .fontColor($r("app.color.color_text_on_dark"))
            }
            .width($r("app.float.avatar_size"))
            .height($r("app.float.avatar_size"))
            .borderRadius(38)
            .linearGradient({
              direction: GradientDirection.Top,
              colors: [
                [this.viewModel.getAvatarColors()[0], 0],
                [this.viewModel.getAvatarColors()[1], 0.5],
                [this.viewModel.getAvatarColors()[2], 1]
              ]
            })
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width($r("app.float.avatar_size"))
        .height($r("app.float.avatar_size"))
        .borderRadius(38)
        .border({ width: 2, color: "#FFD70040" })
        .shadow({ radius: 14, color: "#50B8860B", offsetY: 2 })
        .clip(true)
        .onClick(() => { this.viewModel.showAvatarChoice = true; })

        Column() {
          Row() {
            Text(this.viewModel.nickname)
              .fontSize($r("app.float.font_size_title"))
              .fontWeight(FontWeight.Bold)
              .fontColor($r("app.color.color_text_on_dark"))

            Text("✎")
              .fontSize(12)
              .fontColor("#FFF8E7")
              .opacity(0.85)
              .margin({ left: 8 })
              .onClick(() => { this.viewModel.openNicknameModal(); })
          }
          // 可编辑签名
          Row() {
            Text(this.viewModel.signature)
              .fontSize($r("app.float.font_size_small"))
              .fontColor("#FFF2DC")
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .constraintSize({ maxWidth: "70%" })

            Text("✎")
              .fontSize(12)
              .fontColor("#FFF8E7")
              .opacity(0.85)
              .margin({ left: 8 })
              .onClick(() => { this.viewModel.openSignatureModal(); })
          }
          .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })
        .layoutWeight(1)
      }
      .width("100%")
      .padding($r("app.float.space_lg"))

    }
    .width("100%")
    .borderRadius($r("app.float.border_radius_lg"))
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [
        ["#C49B6C", 0],
        ["#B8895A", 0.3],
        ["#A87848", 0.6],
        ["#966838", 1]
      ]
    })
    .shadow({ radius: 18, color: "#408B1A1A", offsetY: 4 })
    .margin({ top: 14, bottom: $r("app.float.space_section") })
  }

  // ==================== 签筒管理 ====================

  @Builder
  buildFortunePoolSection() {
    Column() {
      Row() {
        Column() {
          Text($r("app.string.mine_fortune_pool"))
            .fontSize($r("app.float.font_size_subtitle"))
            .fontWeight(FontWeight.Bold)
            .fontColor($r("app.color.color_text_primary"))
          Text($r("app.string.mine_fortune_count", this.viewModel.fortunes.length))
            .fontSize($r("app.float.font_size_small"))
            .fontColor($r("app.color.color_text_tertiary"))
            .margin({ top: 2 })
        }
        Blank()
        if (this.viewModel.fortunes.length > 0) {
          Button(this.viewModel.fortuneBatchMode ? "取消" : "批量删除")
            .fontSize($r("app.float.font_size_small"))
            .height($r("app.float.button_height_sm"))
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_text_secondary"))
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .borderRadius(16)
            .padding({ left: 12, right: 12 })
            .margin({ right: 8 })
            .onClick(() => { this.viewModel.toggleFortuneBatchMode(); })
        }
        Button($r("app.string.mine_add_fortune"))
          .fontSize($r("app.float.font_size_small"))
          .height($r("app.float.button_height_sm"))
          .backgroundColor($r("app.color.color_accent"))
          .fontColor($r("app.color.color_text_on_dark"))
          .fontWeight(FontWeight.Medium)
          .borderRadius(16)
          .padding({ left: 16, right: 16 })
          .shadow({ radius: 6, color: "#308B1A1A", offsetY: 2 })
          .onClick(() => { this.viewModel.openAddFortuneModal(); })
      }
      .width("100%")
      .margin({ bottom: 12 })

      if (this.viewModel.fortunes.length === 0) {
        Text($r("app.string.mine_fortune_empty"))
          .fontSize($r("app.float.font_size_caption"))
          .fontColor($r("app.color.color_text_tertiary"))
          .width("100%")
          .textAlign(TextAlign.Center)
          .padding({ top: 28, bottom: 28 })
      } else {
        List() {
          ForEach(this.viewModel.fortunes, (fortune: FortuneModel) => {
            ListItem() {
              this.buildFortuneCard(fortune);
            }
          })
        }
        .width("100%")
        .constraintSize({ maxHeight: 320 })
      }
    }
    .width("100%")
    .padding($r("app.float.space_card_padding"))
    .borderRadius($r("app.float.border_radius_lg"))
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [$r("app.color.color_card_bg"), 0],
        [$r("app.color.bg_warm_mid"), 1]
      ]
    })
    .border({ width: 0.5, color: $r("app.color.color_border_gold") })
    .shadow({ radius: 8, color: $r("app.color.color_shadow_card"), offsetY: 2 })
    .margin({ bottom: $r("app.float.space_md") })
  }

  @Builder
  buildFortuneCard(fortune: FortuneModel) {
    Row() {
      // 批量模式下的勾选框
      if (this.viewModel.fortuneBatchMode) {
        Column() {
          Text(this.viewModel.isFortuneSelected(fortune.id) ? "✓" : "")
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor($r("app.color.color_text_on_dark"))
        }
        .width(24)
        .height(24)
        .borderRadius(12)
        .border({ width: 2, color: this.viewModel.isFortuneSelected(fortune.id) ?
          $r("app.color.color_accent") : $r("app.color.color_border_light") })
        .backgroundColor(this.viewModel.isFortuneSelected(fortune.id) ?
          $r("app.color.color_accent") : Color.Transparent)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .margin({ right: 10 })
      }

      // 签等标签
      Text(fortune.level)
        .fontSize($r("app.float.font_size_small"))
        .fontWeight(FontWeight.Bold)
        .fontColor($r("app.color.color_text_on_dark"))
        .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        .borderRadius($r("app.float.border_radius_sm"))
        .backgroundColor(fortune.color)
        .shadow({ radius: 3, color: fortune.color + "40", offsetY: 1 })

      Column() {
        Text(fortune.text.split("\n")[0])
          .fontSize($r("app.float.font_size_caption"))
          .fontColor($r("app.color.color_text_primary"))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`权重 ${fortune.weight}`)
          .fontSize(10)
          .fontColor($r("app.color.color_text_tertiary"))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .padding({ left: 12, right: 8 })
      .alignItems(HorizontalAlign.Start)

      if (!this.viewModel.fortuneBatchMode) {
        Button($r("app.string.mine_edit_btn"))
          .fontSize(11)
          .height(30)
          .backgroundColor($r("app.color.color_card_bg"))
          .fontColor($r("app.color.color_text_secondary"))
          .border({ width: 1, color: $r("app.color.color_border_light") })
          .borderRadius(12)
          .padding({ left: 12, right: 12 })
          .constraintSize({ minWidth: 44 })
          .onClick(() => { this.viewModel.openEditFortuneModal(fortune); })

        Button($r("app.string.mine_delete_btn"))
          .fontSize(11)
          .height(30)
          .backgroundColor($r("app.color.color_card_bg"))
          .fontColor($r("app.color.color_danger"))
          .border({ width: 1, color: $r("app.color.color_danger_border") })
          .borderRadius(12)
          .padding({ left: 12, right: 12 })
          .constraintSize({ minWidth: 44 })
          .margin({ left: 6 })
          .onClick(() => { this.viewModel.showFortuneDeleteConfirmDialog(fortune); })
      }
    }
    .width("100%")
    .padding({ top: 10, bottom: 10 })
    .onClick(() => {
      if (this.viewModel.fortuneBatchMode) {
        this.viewModel.toggleFortuneSelection(fortune.id);
      }
    })
  }

  // ==================== 抽签历史 ====================

  @Builder
  buildBatchBar(type: string) {
    Row() {
      Text(`已选 ${type === "fortune" ? this.viewModel.selectedFortuneIds.length :
        this.viewModel.selectedHistoryIds.length} 项`)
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
        .enabled(type === "fortune" ?
          this.viewModel.selectedFortuneIds.length > 0 :
          this.viewModel.selectedHistoryIds.length > 0)
        .opacity(type === "fortune" ?
          (this.viewModel.selectedFortuneIds.length > 0 ? 1 : 0.4) :
          (this.viewModel.selectedHistoryIds.length > 0 ? 1 : 0.4))
        .onClick(() => {
          if (type === "fortune") {
            this.viewModel.batchDeleteFortunes();
          } else {
            this.viewModel.batchDeleteHistories();
          }
        })
    }
    .width("100%")
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
    .borderRadius(12)
    .backgroundColor($r("app.color.color_card_bg"))
    .border({ width: 1, color: $r("app.color.color_border_gold") })
    .margin({ bottom: 14 })
  }

  @Builder
  buildHistorySection() {
    Column() {
      Row() {
        Text($r("app.string.mine_draw_history"))
          .fontSize($r("app.float.font_size_subtitle"))
          .fontWeight(FontWeight.Bold)
          .fontColor($r("app.color.color_text_primary"))
        Blank()
        if (this.viewModel.historyList.length > 0) {
          Button(this.viewModel.historyBatchMode ? "取消" : "批量删除")
            .fontSize($r("app.float.font_size_small"))
            .height(28)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_text_secondary"))
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .borderRadius(14)
            .padding({ left: 10, right: 10 })
            .margin({ right: 8 })
            .onClick(() => { this.viewModel.toggleHistoryBatchMode(); })
        }
        Text($r("app.string.mine_history_count", this.viewModel.historyList.length))
          .fontSize($r("app.float.font_size_small"))
          .fontColor($r("app.color.color_text_tertiary"))
      }
      .width("100%")
      .margin({ bottom: 12 })

      if (this.viewModel.historyList.length === 0) {
        Text($r("app.string.mine_history_empty"))
          .fontSize($r("app.float.font_size_caption"))
          .fontColor($r("app.color.color_text_tertiary"))
          .width("100%")
          .textAlign(TextAlign.Center)
          .padding({ top: 28, bottom: 28 })
      } else {
        List() {
          ForEach(this.viewModel.historyList, (history: HistoryModel) => {
            ListItem() {
              this.buildHistoryCard(history);
            }
          })
        }
        .width("100%")
        .constraintSize({ maxHeight: 420 })
      }
    }
    .width("100%")
    .padding($r("app.float.space_card_padding"))
    .borderRadius($r("app.float.border_radius_lg"))
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [$r("app.color.color_card_bg"), 0],
        [$r("app.color.bg_warm_mid"), 1]
      ]
    })
    .border({ width: 0.5, color: $r("app.color.color_border_gold") })
    .shadow({ radius: 8, color: $r("app.color.color_shadow_card"), offsetY: 2 })
  }

  @Builder
  buildHistoryCard(history: HistoryModel) {
    Column() {
      Row() {
        // 批量模式下的勾选框
        if (this.viewModel.historyBatchMode) {
          Column() {
            Text(this.viewModel.isHistorySelected(history.id) ? "✓" : "")
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor($r("app.color.color_text_on_dark"))
          }
          .width(24)
          .height(24)
          .borderRadius(12)
          .border({ width: 2, color: this.viewModel.isHistorySelected(history.id) ?
            $r("app.color.color_accent") : $r("app.color.color_border_light") })
          .backgroundColor(this.viewModel.isHistorySelected(history.id) ?
            $r("app.color.color_accent") : Color.Transparent)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .margin({ right: 10 })
        }

        // 签等 chip
        Text(history.level)
          .fontSize($r("app.float.font_size_small"))
          .fontWeight(FontWeight.Bold)
          .fontColor($r("app.color.color_text_on_dark"))
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .borderRadius($r("app.float.border_radius_sm"))
          .backgroundColor(history.color)
          .shadow({ radius: 3, color: history.color + "30", offsetY: 1 })

        Text(history.createdAt)
          .fontSize($r("app.float.font_size_small"))
          .fontColor($r("app.color.color_text_tertiary"))
          .margin({ left: 10 })

        Blank()

        if (!this.viewModel.historyBatchMode) {
          Button($r("app.string.mine_note_btn"))
            .fontSize(11)
            .height(30)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_gold_dark"))
            .border({ width: 1, color: $r("app.color.color_gold") })
            .borderRadius(12)
            .padding({ left: 12, right: 12 })
            .constraintSize({ minWidth: 44 })
            .onClick(() => { this.viewModel.openNoteModal(history); })

          Button($r("app.string.mine_delete_btn"))
            .fontSize(11)
            .height(30)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_danger"))
            .border({ width: 1, color: $r("app.color.color_danger_border") })
            .borderRadius(12)
            .padding({ left: 12, right: 12 })
            .constraintSize({ minWidth: 44 })
            .margin({ left: 6 })
            .onClick(() => { this.viewModel.showHistoryDeleteConfirmDialog(history); })
        }
      }
      .width("100%")
      .onClick(() => {
        if (this.viewModel.historyBatchMode) {
          this.viewModel.toggleHistorySelection(history.id);
        }
      })

      Text(history.text.split("\n")[0])
        .fontSize($r("app.float.font_size_caption"))
        .fontColor($r("app.color.color_text_primary"))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width("100%")
        .margin({ top: 10 })

      // 感悟区块
      if (history.note.length > 0) {
        Row() {
          Column()
            .width(3)
            .height("100%")
            .borderRadius(2)
            .backgroundColor($r("app.color.color_gold"))
          Column() {
            Text($r("app.string.mine_note_label"))
              .fontSize(10)
              .fontColor($r("app.color.color_gold_dark"))
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 4 })
            Text(history.note)
              .fontSize($r("app.float.font_size_caption"))
              .fontColor($r("app.color.color_text_primary"))
              .lineHeight(20)
          }
          .padding({ left: 10 })
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width("100%")
        .padding({ top: 10, bottom: 4 })
        .margin({ top: 8 })
      }
    }
    .width("100%")
    .padding({ top: 12, bottom: 12 })
  }

  // ==================== 昵称/签名编辑弹窗 ====================

  @Builder
  buildEditModal(type: string) {
    Stack() {
      Column() {
        Column() {
          Row() {
            Text(type === "nickname" ? "修改昵称" : "修改签名")
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r("app.color.color_text_primary"))

            Blank()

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

          TextInput({
            text: type === "nickname" ? this.viewModel.nicknameInput :
              this.viewModel.signatureInput,
            placeholder: type === "nickname" ? "输入昵称" : "输入签名"
          })
            .width("100%")
            .height(44)
            .fontSize($r("app.float.font_size_body"))
            .backgroundColor($r("app.color.bg_primary"))
            .borderRadius(8)
            .padding({ left: 14, right: 14 })
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .onChange((value: string) => {
              if (type === "nickname") {
                this.viewModel.nicknameInput = value;
              } else {
                this.viewModel.signatureInput = value;
              }
            })
            .margin({ bottom: 16 })

          Row() {
            Button($r("app.string.cancel"))
              .layoutWeight(1)
              .height(42)
              .backgroundColor($r("app.color.color_card_bg"))
              .fontColor($r("app.color.color_text_secondary"))
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .borderRadius(18)
              .onClick(() => {
                if (type === "nickname") {
                  this.viewModel.closeNicknameModal();
                } else {
                  this.viewModel.closeSignatureModal();
                }
              })

            Button($r("app.string.save_btn"))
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
              .onClick(() => {
                if (type === "nickname") {
                  this.viewModel.submitNickname();
                } else {
                  this.viewModel.submitSignature();
                }
              })
          }
          .width("100%")
        }
        .width("88%")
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
      .onClick(() => {
        if (type === "nickname") {
          this.viewModel.closeNicknameModal();
        } else {
          this.viewModel.closeSignatureModal();
        }
      })
    }
    .width("100%")
    .height("100%")
    .position({ x: 0, y: 0 })
    .zIndex(97)
  }

  // ==================== 头像选择弹窗 ====================

  async pickPhotoFromGallery(): Promise<void> {
    try {
      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      const uris: string[] = result.photoUris;
      if (uris.length > 0) {
        await this.viewModel.saveAvatarUri(uris[0]);
      }
    } catch (e) {
      // user cancelled or error
    }
    this.viewModel.showAvatarChoice = false;
  }

  @Builder
  buildAvatarChoiceModal() {
    Stack() {
      Column() {
        Text("更换头像")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r("app.color.color_text_primary"))
          .margin({ bottom: 18 })

        Button("从相册选择")
          .width("100%")
          .height(48)
          .fontSize($r("app.float.font_size_body"))
          .fontColor($r("app.color.color_text_on_dark"))
          .linearGradient({
            direction: GradientDirection.Top,
            colors: [
              [$r("app.color.color_btn_red_mid"), 0],
              [$r("app.color.color_btn_red_bottom"), 1]
            ]
          })
          .fontWeight(FontWeight.Bold)
          .borderRadius(20)
          .margin({ bottom: 10 })
          .onClick(() => { this.pickPhotoFromGallery(); })

        Button("选择配色")
          .width("100%")
          .height(48)
          .fontSize($r("app.float.font_size_body"))
          .backgroundColor($r("app.color.color_card_bg"))
          .fontColor($r("app.color.color_text_secondary"))
          .border({ width: 1, color: $r("app.color.color_border_light") })
          .borderRadius(20)
          .margin({ bottom: 10 })
          .onClick(() => {
            this.viewModel.showAvatarChoice = false;
            this.viewModel.showAvatarPicker = true;
          })

        Button("取消")
          .width("100%")
          .height(40)
          .backgroundColor(Color.Transparent)
          .fontColor($r("app.color.color_text_tertiary"))
          .fontSize($r("app.float.font_size_caption"))
          .onClick(() => { this.viewModel.showAvatarChoice = false; })
      }
      .width("80%")
      .padding({ top: 22, bottom: 16, left: 22, right: 22 })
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
    .zIndex(98)
    .onClick(() => { this.viewModel.showAvatarChoice = false; })
  }

  // ==================== 配色选择弹窗 ====================

  @Builder
  buildAvatarPickerModal() {
    Stack() {
      Column() {
        Text("选择头像配色")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r("app.color.color_text_primary"))
          .margin({ bottom: 14 })

        // 色块网格 2行×3列
        Column() {
          ForEach([0, 1], (row: number) => {
            Row() {
              ForEach([0, 1, 2], (col: number) => {
                Column() {
                  if (this.viewModel.avatarColorIndex === row * 3 + col) {
                    Text("✓")
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                      .fontColor("#FFFFFF")
                  }
                }
                .width(52)
                .height(52)
                .borderRadius(26)
                .linearGradient({
                  direction: GradientDirection.Top,
                  colors: [
                    [AVATAR_COLORS[row * 3 + col][0], 0],
                    [AVATAR_COLORS[row * 3 + col][1], 0.5],
                    [AVATAR_COLORS[row * 3 + col][2], 1]
                  ]
                })
                .border({
                  width: this.viewModel.avatarColorIndex === row * 3 + col ? 3 : 0,
                  color: "#FFFFFF"
                })
                .shadow({ radius: 6, color: "#30000000", offsetY: 2 })
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .margin(col === 0 ? { right: 14 } : col === 1 ?
                  { left: 7, right: 7 } : { left: 14 })
                .onClick(() => {
                  this.viewModel.saveAvatarColor(row * 3 + col);
                })
              })
            }
            .width("100%")
            .justifyContent(FlexAlign.Center)
            .margin({ bottom: 12 })
          })
        }
        .margin({ bottom: 14 })

        Button("关闭")
          .height(40)
          .width("100%")
          .backgroundColor($r("app.color.color_card_bg"))
          .fontColor($r("app.color.color_text_secondary"))
          .border({ width: 1, color: $r("app.color.color_border_light") })
          .borderRadius(18)
          .onClick(() => { this.viewModel.showAvatarPicker = false; })
      }
      .width("82%")
      .padding({ top: 20, bottom: 16, left: 20, right: 20 })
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
    .zIndex(99)
    .onClick(() => { this.viewModel.showAvatarPicker = false; })
  }

  // ==================== 签文表单弹窗 ====================

  @Builder
  buildFortuneFormModal() {
    Stack() {
      Column() {
        Scroll() {
          Column() {
            // 标题行：标题 + 右侧金线 → 横矩形风格
            Row() {
              Text(this.viewModel.editingFortune !== null ?
                $r("app.string.mine_edit_fortune_title") :
                $r("app.string.mine_add_fortune_title"))
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor($r("app.color.color_text_primary"))

              Blank()

              Column()
                .width(36)
                .height(1.5)
                .backgroundColor($r("app.color.color_gold"))
                .opacity(0.5)
                .borderRadius(1)
            }
            .width("100%")
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 14 })

            this.buildFormLabel($r("app.string.mine_fortune_level"))
            Row() {
              ForEach(LEVEL_OPTIONS, (level: string, index: number) => {
                Text(level)
                  .fontSize($r("app.float.font_size_small"))
                  .fontWeight(this.viewModel.fortuneFormLevel === level ?
                    FontWeight.Bold : FontWeight.Normal)
                  .fontColor(this.viewModel.fortuneFormLevel === level ?
                    $r("app.color.color_text_on_dark") : $r("app.color.color_text_primary"))
                  .padding({ left: 12, right: 12, top: 5, bottom: 5 })
                  .borderRadius(7)
                  .backgroundColor(this.viewModel.fortuneFormLevel === level ?
                    COLOR_OPTIONS[index] : $r("app.color.bg_primary"))
                  .shadow(this.viewModel.fortuneFormLevel === level ?
                    { radius: 5, color: COLOR_OPTIONS[index] + "40", offsetY: 2 } :
                    { radius: 0, color: Color.Transparent })
                  .margin({ right: 6 })
                  .onClick(() => {
                    this.viewModel.updateFortuneForm("level", level);
                    this.viewModel.updateFortuneForm("color", COLOR_OPTIONS[index]);
                  })
              })
            }
            .width("100%")
            .margin({ bottom: 10 })

            this.buildFormLabel($r("app.string.mine_fortune_weight"))
            TextInput({ text: this.viewModel.fortuneFormWeight })
              .width("100%")
              .height(38)
              .fontSize($r("app.float.font_size_body"))
              .type(InputType.Number)
              .backgroundColor($r("app.color.bg_primary"))
              .borderRadius(10)
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .padding({ left: 14, right: 14 })
              .onChange((value: string) => {
                this.viewModel.updateFortuneForm("weight", value);
              })
              .margin({ bottom: 10 })

            this.buildFormLabel($r("app.string.mine_fortune_text"))
            TextArea({ text: this.viewModel.fortuneFormText,
              placeholder: "输入签文内容..." })
              .height(80)
              .fontSize($r("app.float.font_size_body"))
              .backgroundColor($r("app.color.bg_primary"))
              .borderRadius(8)
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .padding(12)
              .onChange((value: string) => {
                this.viewModel.updateFortuneForm("text", value);
              })
              .margin({ bottom: 10 })

            this.buildFormLabel($r("app.string.mine_fortune_blessing"))
            TextInput({ text: this.viewModel.fortuneFormBlessing,
              placeholder: "输入祝福语..." })
              .width("100%")
              .height(38)
              .fontSize($r("app.float.font_size_body"))
              .backgroundColor($r("app.color.bg_primary"))
              .borderRadius(8)
              .border({ width: 1, color: $r("app.color.color_border_light") })
              .padding({ left: 14, right: 14 })
              .onChange((value: string) => {
                this.viewModel.updateFortuneForm("blessing", value);
              })
              .margin({ bottom: 14 })

            Row() {
              Button($r("app.string.cancel"))
                .layoutWeight(1)
                .height(42)
                .backgroundColor($r("app.color.color_card_bg"))
                .fontColor($r("app.color.color_text_secondary"))
                .border({ width: 1, color: $r("app.color.color_border_light") })
                .borderRadius(18)
                .onClick(() => { this.viewModel.closeFortuneModal(); })

              Button($r("app.string.save_btn"))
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
                .onClick(() => { this.viewModel.submitFortune(); })
            }
            .width("100%")
          }
          .width("100%")
        }
        .constraintSize({ maxHeight: "75%" })
      }
      .width("94%")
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
    .position({ x: 0, y: 0 })
    .alignContent(Alignment.Center)
    .backgroundColor($r("app.color.color_overlay_dark"))
    .zIndex(100)
    .onClick(() => { this.viewModel.closeFortuneModal(); })
  }

  @Builder
  buildFormLabel(label: ResourceStr) {
    Text(label)
      .fontSize($r("app.float.font_size_caption"))
      .fontColor($r("app.color.color_text_secondary"))
      .fontWeight(FontWeight.Medium)
      .width("100%")
      .margin({ bottom: 6 })
  }

  // ==================== 感悟编辑弹窗 ====================

  @Builder
  buildNoteModal() {
    Stack() {
      Column() {
        // 标题 + 装饰线同行
        Row() {
          Text($r("app.string.mine_note_title"))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r("app.color.color_text_primary"))

          Blank()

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

        TextArea({ text: this.viewModel.noteContent,
          placeholder: $r("app.string.mine_note_placeholder") })
          .height(80)
          .fontSize($r("app.float.font_size_body"))
          .backgroundColor($r("app.color.bg_primary"))
          .borderRadius(8)
          .border({ width: 1, color: $r("app.color.color_border_light") })
          .padding(12)
          .onChange((value: string) => { this.viewModel.updateNoteContent(value); })
          .margin({ bottom: 14 })

        Row() {
          Button($r("app.string.cancel"))
            .layoutWeight(1)
            .height(42)
            .backgroundColor($r("app.color.color_card_bg"))
            .fontColor($r("app.color.color_text_secondary"))
            .border({ width: 1, color: $r("app.color.color_border_light") })
            .borderRadius(18)
            .onClick(() => { this.viewModel.closeNoteModal(); })

          Button($r("app.string.save_btn"))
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
            .onClick(() => { this.viewModel.saveNote(); })
        }
        .width("100%")
      }
      .width("90%")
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
    .position({ x: 0, y: 0 })
    .alignContent(Alignment.Center)
    .backgroundColor($r("app.color.color_overlay_dark"))
    .zIndex(101)
    .onClick(() => { this.viewModel.closeNoteModal(); })
  }

  // ==================== 通用确认弹窗 ====================

  @Builder
  buildConfirmDialog(message: ResourceStr, onConfirm: () => void, onCancel: () => void) {
    Stack() {
      Column() {
        // 左金线 + 文字 + 右金线 = 横矩形标题行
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
    .zIndex(102)
    .onClick(onCancel)
  }

  @Builder
  buildFeedbackSection() {
    Column() {
      Row() {
        Text("BUG反馈")
          .fontSize($r("app.float.font_size_subtitle"))
          .fontWeight(FontWeight.Bold)
          .fontColor($r("app.color.color_text_primary"))
      }
      .width("100%")
      .margin({ bottom: 6 })

      Text("如遇到应用问题，请发送邮件至：")
        .fontSize($r("app.float.font_size_small"))
        .fontColor($r("app.color.color_text_tertiary"))
        .width("100%")
        .margin({ bottom: 6 })

      Row() {
        Text("liu2305814584@163.com")
          .fontSize($r("app.float.font_size_caption"))
          .fontColor($r("app.color.color_gold_dark"))
          .fontWeight(FontWeight.Medium)
          .lineHeight(20)
      }
      .width("100%")
      .padding({ left: 14, right: 14, top: 10, bottom: 10 })
      .borderRadius(8)
      .backgroundColor($r("app.color.bg_primary"))
      .border({ width: 0.5, color: $r("app.color.color_border_gold") })
      .shadow({ radius: 3, color: $r("app.color.color_shadow_card"), offsetY: 1 })
    }
    .width("100%")
    .padding($r("app.float.space_card_padding"))
    .borderRadius($r("app.float.border_radius_lg"))
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [$r("app.color.color_card_bg"), 0],
        [$r("app.color.bg_warm_mid"), 1]
      ]
    })
    .border({ width: 0.5, color: $r("app.color.color_border_gold") })
    .shadow({ radius: 8, color: $r("app.color.color_shadow_card"), offsetY: 2 })
    .margin({ top: $r("app.float.space_section"), bottom: $r("app.float.space_md") })
  }
}
