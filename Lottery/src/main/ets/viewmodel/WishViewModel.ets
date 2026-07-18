/**
 * @file 许愿页面ViewModel - 管理愿望CRUD操作
 * @author
 */
import { WishService } from "../service/WishService";
import { WishModel } from "../model/WishModel";

@ObservedV2
export class WishViewModel {
  @Trace activeTab: string = "active";
  @Trace wishes: WishModel[] = [];
  @Trace showModal: boolean = false;
  @Trace editingWish: WishModel | null = null;
  @Trace modalContent: string = "";
  @Trace isLoading: boolean = false;
  @Trace showDeleteConfirm: boolean = false;
  @Trace showFulfillConfirm: boolean = false;
  @Trace deletingWish: WishModel | null = null;
  @Trace fulfillingWish: WishModel | null = null;

  // Batch delete (fulfilled tab)
  @Trace batchDeleteMode: boolean = false;
  @Trace selectedWishIds: number[] = [];

  async loadWishes(): Promise<void> {
    this.isLoading = true;
    const result: WishModel[] = await WishService.getWishes(this.activeTab);
    this.wishes = result;
    this.isLoading = false;
  }

  switchTab(tab: string): void {
    this.activeTab = tab;
    this.loadWishes();
  }

  openAddModal(): void {
    this.editingWish = null;
    this.modalContent = "";
    this.showModal = true;
  }

  openEditModal(wish: WishModel): void {
    this.editingWish = wish;
    this.modalContent = wish.content;
    this.showModal = true;
  }

  closeModal(): void {
    this.showModal = false;
    this.editingWish = null;
    this.modalContent = "";
  }

  updateModalContent(content: string): void {
    this.modalContent = content;
  }

  async submitWish(): Promise<void> {
    const trimmedContent: string = this.modalContent.trim();
    if (trimmedContent.length === 0) {
      return;
    }

    if (this.editingWish !== null) {
      await WishService.updateWish(this.editingWish.id, trimmedContent);
    } else {
      await WishService.addWish(trimmedContent);
    }

    this.closeModal();
    await this.loadWishes();
  }

  showDeleteConfirmDialog(wish: WishModel): void {
    this.deletingWish = wish;
    this.showDeleteConfirm = true;
  }

  hideDeleteConfirm(): void {
    this.showDeleteConfirm = false;
    this.deletingWish = null;
  }

  async confirmDeleteWish(): Promise<void> {
    if (this.deletingWish !== null) {
      await WishService.deleteWish(this.deletingWish.id);
    }
    this.hideDeleteConfirm();
    await this.loadWishes();
  }

  showFulfillConfirmDialog(wish: WishModel): void {
    this.fulfillingWish = wish;
    this.showFulfillConfirm = true;
  }

  hideFulfillConfirm(): void {
    this.showFulfillConfirm = false;
    this.fulfillingWish = null;
  }

  async confirmFulfillWish(): Promise<void> {
    if (this.fulfillingWish !== null) {
      await WishService.fulfillWish(this.fulfillingWish.id);
    }
    this.hideFulfillConfirm();
    await this.loadWishes();
  }

  canSubmit(): boolean {
    return this.modalContent.trim().length > 0 && this.modalContent.trim().length <= 200;
  }

  // ---- Batch Delete (fulfilled tab) ----

  toggleBatchDeleteMode(): void {
    this.batchDeleteMode = !this.batchDeleteMode;
    if (!this.batchDeleteMode) {
      this.selectedWishIds = [];
    }
  }

  toggleWishSelection(id: number): void {
    const idx: number = this.selectedWishIds.indexOf(id);
    if (idx >= 0) {
      this.selectedWishIds.splice(idx, 1);
    } else {
      this.selectedWishIds.push(id);
    }
  }

  isWishSelected(id: number): boolean {
    return this.selectedWishIds.indexOf(id) >= 0;
  }

  async batchDeleteWishes(): Promise<void> {
    const ids: number[] = this.selectedWishIds;
    for (let i = 0; i < ids.length; i++) {
      await WishService.deleteWish(ids[i]);
    }
    this.selectedWishIds = [];
    this.batchDeleteMode = false;
    await this.loadWishes();
  }
}
