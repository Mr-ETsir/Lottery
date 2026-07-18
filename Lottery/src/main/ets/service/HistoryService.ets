/**
 * @file 抽签历史服务 - 历史记录CRUD与感悟笔记
 * @author
 */
import { relationalStore } from "@kit.ArkData";
import { DatabaseService } from "./DatabaseService";
import { HistoryModel } from "../model/HistoryModel";

export class HistoryService {

  static async getHistory(): Promise<HistoryModel[]> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates("draw_history");
    predicates.orderByDesc("created_at");
    const resultSet: relationalStore.ResultSet = await store.query(predicates);
    const historyList: HistoryModel[] = [];

    while (resultSet.goToNextRow()) {
      const id: number = resultSet.getLong(resultSet.getColumnIndex("id"));
      const fortuneId: number = resultSet.getLong(resultSet.getColumnIndex("fortune_id"));
      const level: string = resultSet.getString(resultSet.getColumnIndex("level"));
      const color: string = resultSet.getString(resultSet.getColumnIndex("color"));
      const text: string = resultSet.getString(resultSet.getColumnIndex("text"));
      const blessing: string = resultSet.getString(resultSet.getColumnIndex("blessing"));
      const note: string = resultSet.getString(resultSet.getColumnIndex("note"));
      const createdAt: string = resultSet.getString(resultSet.getColumnIndex("created_at"));
      const model = new HistoryModel(id, fortuneId, level, color, text, blessing, note || "", createdAt);
      historyList.push(model);
    }
    resultSet.close();
    return historyList;
  }

  static async updateNote(historyId: number, note: string): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const valueBucket: relationalStore.ValuesBucket = {};
    valueBucket["note"] = note;

    const predicates = new relationalStore.RdbPredicates("draw_history");
    predicates.equalTo("id", historyId);
    const rowsAffected: number = await store.update(valueBucket, predicates);
    return rowsAffected > 0;
  }

  static async deleteHistory(historyId: number): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates("draw_history");
    predicates.equalTo("id", historyId);
    const rowsAffected: number = await store.delete(predicates);
    return rowsAffected > 0;
  }
}
