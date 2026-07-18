/**
 * @file 愿望服务 - 愿望CRUD
 * @author
 */
import { relationalStore } from "@kit.ArkData";
import { DatabaseService } from "./DatabaseService";
import { WishModel } from "../model/WishModel";

export class WishService {

  static async getWishes(status: string): Promise<WishModel[]> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates("wishes");
    predicates.equalTo("status", status);
    predicates.orderByDesc("created_at");
    const resultSet: relationalStore.ResultSet = await store.query(predicates);
    const wishes: WishModel[] = [];

    while (resultSet.goToNextRow()) {
      const id: number = resultSet.getLong(resultSet.getColumnIndex("id"));
      const content: string = resultSet.getString(resultSet.getColumnIndex("content"));
      const statusVal: string = resultSet.getString(resultSet.getColumnIndex("status"));
      const createdAt: string = resultSet.getString(resultSet.getColumnIndex("created_at"));
      const model = new WishModel(id, content, statusVal, createdAt);
      wishes.push(model);
    }
    resultSet.close();
    return wishes;
  }

  static async addWish(content: string): Promise<number> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return -1;
    }

    const valueBucket: relationalStore.ValuesBucket = {};
    valueBucket["content"] = content;
    valueBucket["status"] = "active";
    const rowId: number = await store.insert("wishes", valueBucket);
    return rowId;
  }

  static async updateWish(wishId: number, content: string): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const valueBucket: relationalStore.ValuesBucket = {};
    valueBucket["content"] = content;

    const predicates = new relationalStore.RdbPredicates("wishes");
    predicates.equalTo("id", wishId);
    const rowsAffected: number = await store.update(valueBucket, predicates);
    return rowsAffected > 0;
  }

  static async fulfillWish(wishId: number): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const valueBucket: relationalStore.ValuesBucket = {};
    valueBucket["status"] = "fulfilled";

    const predicates = new relationalStore.RdbPredicates("wishes");
    predicates.equalTo("id", wishId);
    const rowsAffected: number = await store.update(valueBucket, predicates);
    return rowsAffected > 0;
  }

  static async deleteWish(wishId: number): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates("wishes");
    predicates.equalTo("id", wishId);
    const rowsAffected: number = await store.delete(predicates);
    return rowsAffected > 0;
  }
}
