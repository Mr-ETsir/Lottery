/**
 * @file 个人中心ViewModel - 管理签筒/历史/用户信息
 * @author
 */
import { FortuneService } from "../service/FortuneService";
import { HistoryService } from "../service/HistoryService";
import { DatabaseService } from "../service/DatabaseService";
import { FortuneModel } from "../model/FortuneModel";
import { HistoryModel } from "../model/HistoryModel";
import { preferences } from "@kit.ArkData";
import { common } from "@kit.AbilityKit";

const PREF_NAME: string = "temple_fortune_prefs";

// 预设头像渐变色
export const AVATAR_COLORS: string[][] = [
  ["#D4A017", "#B8860B", "#8B6914"],
  ["#B22222", "#991B1B", "#7A1515"],
  ["#5B8C5A", "#3D6B3E", "#2D4F2E"],
  ["#4A90D9", "#357ABD", "#2563A0"],
  ["#8B5CF6", "#7C3AED", "#6D28D9"],
  ["#E8927C", "#D4756B", "#C06056"]
];

@ObservedV2
export class MineViewModel {
  @Trace fortunes: FortuneModel[] = [];
  @Trace historyList: HistoryModel[] = [];
  @Trace nickname: string = "有缘人";
  @Trace avatarColorIndex: number = 0;
  @Trace avatarUri: string = "";
  @Trace signature: string = "心诚则灵 . 福至心灵";
  @Trace isLoading: boolean = false;

  // Avatar picker modal
  @Trace showAvatarPicker: boolean = false;
  @Trace showAvatarChoice: boolean = false;

  // Nickname & Signature modal
  @Trace showNicknameModal: boolean = false;
  @Trace showSignatureModal: boolean = false;
  @Trace nicknameInput: string = "";
  @Trace signatureInput: string = "";

  // Fortune modal state
  @Trace showFortuneModal: boolean = false;
  @Trace editingFortune: FortuneModel | null = null;
  @Trace fortuneFormLevel: string = "中平签";
  @Trace fortuneFormColor: string = "#8B7D72";
  @Trace fortuneFormWeight: string = "25";
  @Trace fortuneFormText: string = "";
  @Trace fortuneFormBlessing: string = "";

  // History note modal state
  @Trace showNoteModal: boolean = false;
  @Trace editingHistory: HistoryModel | null = null;
  @Trace noteContent: string = "";

  // Batch delete state
  @Trace fortuneBatchMode: boolean = false;
  @Trace historyBatchMode: boolean = false;
  @Trace selectedFortuneIds: number[] = [];
  @Trace selectedHistoryIds: number[] = [];

  // Delete confirm state
  @Trace showFortuneDeleteConfirm: boolean = false;
  @Trace deletingFortune: FortuneModel | null = null;
  @Trace showHistoryDeleteConfirm: boolean = false;
  @Trace deletingHistory: HistoryModel | null = null;

  getAvatarColors(): string[] {
    return AVATAR_COLORS[this.avatarColorIndex];
  }

  async loadData(): Promise<void> {
    this.isLoading = true;
    await this.loadNickname();
    await this.loadAvatarColor();
    await this.loadAvatarUri();
    await this.loadSignature();
    const fortuneList: FortuneModel[] = await FortuneService.getAllFortunes();
    this.fortunes = fortuneList;
    const histList: HistoryModel[] = await HistoryService.getHistory();
    this.historyList = histList;
    this.isLoading = false;
  }

  async loadNickname(): Promise<void> {
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        this.nickname = "有缘人";
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      const savedName: string = prefs.getSync("nickname", "有缘人") as string;
      this.nickname = savedName;
    } catch (e) {
      this.nickname = "有缘人";
    }
  }

  async loadAvatarColor(): Promise<void> {
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      const saved: number = prefs.getSync("avatar_color_index", 0) as number;
      this.avatarColorIndex = saved;
    } catch (e) {
      this.avatarColorIndex = 0;
    }
  }

  async loadAvatarUri(): Promise<void> {
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      const saved: string = prefs.getSync("avatar_uri", "") as string;
      this.avatarUri = saved;
    } catch (e) {
      this.avatarUri = "";
    }
  }

  async saveAvatarUri(uri: string): Promise<void> {
    this.avatarUri = uri;
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      await prefs.put("avatar_uri", uri);
      await prefs.flush();
    } catch (e) {
      // ignore save error
    }
  }

  async loadSignature(): Promise<void> {
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      const saved: string = prefs.getSync("signature", "心诚则灵 . 福至心灵") as string;
      this.signature = saved;
    } catch (e) {
      this.signature = "心诚则灵 . 福至心灵";
    }
  }

  // ---- Nickname modal ----

  openNicknameModal(): void {
    this.nicknameInput = this.nickname;
    this.showNicknameModal = true;
  }

  closeNicknameModal(): void {
    this.showNicknameModal = false;
  }

  async submitNickname(): Promise<void> {
    const trimmed: string = this.nicknameInput.trim();
    if (trimmed.length === 0) {
      return;
    }
    this.nickname = trimmed;
    this.showNicknameModal = false;
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      await prefs.put("nickname", trimmed);
      await prefs.flush();
    } catch (e) {
      // ignore
    }
  }

  // ---- Signature modal ----

  openSignatureModal(): void {
    this.signatureInput = this.signature;
    this.showSignatureModal = true;
  }

  closeSignatureModal(): void {
    this.showSignatureModal = false;
  }

  async submitSignature(): Promise<void> {
    const trimmed: string = this.signatureInput.trim();
    if (trimmed.length === 0) {
      return;
    }
    this.signature = trimmed;
    this.showSignatureModal = false;
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      await prefs.put("signature", trimmed);
      await prefs.flush();
    } catch (e) {
      // ignore
    }
  }

  async saveAvatarColor(index: number): Promise<void> {
    this.avatarColorIndex = index;
    try {
      const context: common.UIAbilityContext | null = DatabaseService.getContext();
      if (context === null) {
        return;
      }
      const prefs: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      await prefs.put("avatar_color_index", index);
      await prefs.flush();
    } catch (e) {
      // ignore save error
    }
  }

  // ---- Fortune Pool Management ----

  openAddFortuneModal(): void {
    this.editingFortune = null;
    this.fortuneFormLevel = "中平签";
    this.fortuneFormColor = "#8B7D72";
    this.fortuneFormWeight = "25";
    this.fortuneFormText = "";
    this.fortuneFormBlessing = "";
    this.showFortuneModal = true;
  }

  openEditFortuneModal(fortune: FortuneModel): void {
    this.editingFortune = fortune;
    this.fortuneFormLevel = fortune.level;
    this.fortuneFormColor = fortune.color;
    this.fortuneFormWeight = fortune.weight.toString();
    this.fortuneFormText = fortune.text;
    this.fortuneFormBlessing = fortune.blessing;
    this.showFortuneModal = true;
  }

  closeFortuneModal(): void {
    this.showFortuneModal = false;
    this.editingFortune = null;
  }

  updateFortuneForm(field: string, value: string): void {
    if (field === "level") {
      this.fortuneFormLevel = value;
    } else if (field === "color") {
      this.fortuneFormColor = value;
    } else if (field === "weight") {
      this.fortuneFormWeight = value;
    } else if (field === "text") {
      this.fortuneFormText = value;
    } else if (field === "blessing") {
      this.fortuneFormBlessing = value;
    }
  }

  async submitFortune(): Promise<void> {
    const weightNum: number = parseInt(this.fortuneFormWeight);
    const weight: number = isNaN(weightNum) ? 1 : weightNum;

    if (this.fortuneFormLevel.trim().length === 0 || this.fortuneFormText.trim().length === 0) {
      return;
    }

    const fortune = new FortuneModel(
      0, this.fortuneFormLevel.trim(), this.fortuneFormColor.trim(),
      this.fortuneFormText.trim(), this.fortuneFormBlessing.trim(), weight
    );

    if (this.editingFortune !== null) {
      fortune.id = this.editingFortune.id;
      await FortuneService.updateFortune(fortune);
    } else {
      await FortuneService.addFortune(fortune);
    }

    this.closeFortuneModal();
    await this.loadData();
  }

  showFortuneDeleteConfirmDialog(fortune: FortuneModel): void {
    this.deletingFortune = fortune;
    this.showFortuneDeleteConfirm = true;
  }

  hideFortuneDeleteConfirm(): void {
    this.showFortuneDeleteConfirm = false;
    this.deletingFortune = null;
  }

  async confirmDeleteFortune(): Promise<void> {
    if (this.deletingFortune !== null) {
      await FortuneService.deleteFortune(this.deletingFortune.id);
    }
    this.hideFortuneDeleteConfirm();
    await this.loadData();
  }

  // ---- History Management ----

  openNoteModal(history: HistoryModel): void {
    this.editingHistory = history;
    this.noteContent = history.note;
    this.showNoteModal = true;
  }

  closeNoteModal(): void {
    this.showNoteModal = false;
    this.editingHistory = null;
    this.noteContent = "";
  }

  updateNoteContent(content: string): void {
    this.noteContent = content;
  }

  async saveNote(): Promise<void> {
    if (this.editingHistory !== null) {
      await HistoryService.updateNote(this.editingHistory.id, this.noteContent.trim());
    }
    this.closeNoteModal();
    await this.loadData();
  }

  showHistoryDeleteConfirmDialog(history: HistoryModel): void {
    this.deletingHistory = history;
    this.showHistoryDeleteConfirm = true;
  }

  hideHistoryDeleteConfirm(): void {
    this.showHistoryDeleteConfirm = false;
    this.deletingHistory = null;
  }

  async confirmDeleteHistory(): Promise<void> {
    if (this.deletingHistory !== null) {
      await HistoryService.deleteHistory(this.deletingHistory.id);
    }
    this.hideHistoryDeleteConfirm();
    await this.loadData();
  }

  // ---- Batch Delete ----

  toggleFortuneBatchMode(): void {
    this.fortuneBatchMode = !this.fortuneBatchMode;
    if (!this.fortuneBatchMode) {
      this.selectedFortuneIds = [];
    }
  }

  toggleFortuneSelection(id: number): void {
    const idx: number = this.selectedFortuneIds.indexOf(id);
    if (idx >= 0) {
      this.selectedFortuneIds.splice(idx, 1);
    } else {
      this.selectedFortuneIds.push(id);
    }
  }

  isFortuneSelected(id: number): boolean {
    return this.selectedFortuneIds.indexOf(id) >= 0;
  }

  async batchDeleteFortunes(): Promise<void> {
    const ids: number[] = this.selectedFortuneIds;
    for (let i = 0; i < ids.length; i++) {
      await FortuneService.deleteFortune(ids[i]);
    }
    this.selectedFortuneIds = [];
    this.fortuneBatchMode = false;
    await this.loadData();
  }

  toggleHistoryBatchMode(): void {
    this.historyBatchMode = !this.historyBatchMode;
    if (!this.historyBatchMode) {
      this.selectedHistoryIds = [];
    }
  }

  toggleHistorySelection(id: number): void {
    const idx: number = this.selectedHistoryIds.indexOf(id);
    if (idx >= 0) {
      this.selectedHistoryIds.splice(idx, 1);
    } else {
      this.selectedHistoryIds.push(id);
    }
  }

  isHistorySelected(id: number): boolean {
    return this.selectedHistoryIds.indexOf(id) >= 0;
  }

  async batchDeleteHistories(): Promise<void> {
    const ids: number[] = this.selectedHistoryIds;
    for (let i = 0; i < ids.length; i++) {
      await HistoryService.deleteHistory(ids[i]);
    }
    this.selectedHistoryIds = [];
    this.historyBatchMode = false;
    await this.loadData();
  }
}
