/**
 * @file 签文服务 - 签文CRUD与加权随机抽取
 * @author
 */
import { relationalStore } from "@kit.ArkData";
import { DatabaseService } from "./DatabaseService";
import { FortuneModel } from "../model/FortuneModel";
import { HistoryModel } from "../model/HistoryModel";

export class FortuneService {

  static async getAllFortunes(): Promise<FortuneModel[]> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates("fortunes");
    const resultSet: relationalStore.ResultSet = await store.query(predicates);
    const fortunes: FortuneModel[] = [];

    while (resultSet.goToNextRow()) {
      const id: number = resultSet.getLong(resultSet.getColumnIndex("id"));
      const level: string = resultSet.getString(resultSet.getColumnIndex("level"));
      const color: string = resultSet.getString(resultSet.getColumnIndex("color"));
      const text: string = resultSet.getString(resultSet.getColumnIndex("text"));
      const blessing: string = resultSet.getString(resultSet.getColumnIndex("blessing"));
      const weight: number = resultSet.getLong(resultSet.getColumnIndex("weight"));
      const model = new FortuneModel(id, level, color, text, blessing, weight);
      fortunes.push(model);
    }
    resultSet.close();
    return fortunes;
  }

  static async getFortuneById(fortuneId: number): Promise<FortuneModel | null> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates("fortunes");
    predicates.equalTo("id", fortuneId);
    const resultSet: relationalStore.ResultSet = await store.query(predicates);

    let model: FortuneModel | null = null;
    if (resultSet.goToFirstRow()) {
      const id: number = resultSet.getLong(resultSet.getColumnIndex("id"));
      const level: string = resultSet.getString(resultSet.getColumnIndex("level"));
      const color: string = resultSet.getString(resultSet.getColumnIndex("color"));
      const text: string = resultSet.getString(resultSet.getColumnIndex("text"));
      const blessing: string = resultSet.getString(resultSet.getColumnIndex("blessing"));
      const weight: number = resultSet.getLong(resultSet.getColumnIndex("weight"));
      model = new FortuneModel(id, level, color, text, blessing, weight);
    }
    resultSet.close();
    return model;
  }

  static async addFortune(fortune: FortuneModel): Promise<number> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return -1;
    }

    const valueBucket: relationalStore.ValuesBucket = {};
    valueBucket["level"] = fortune.level;
    valueBucket["color"] = fortune.color;
    valueBucket["text"] = fortune.text;
    valueBucket["blessing"] = fortune.blessing;
    valueBucket["weight"] = fortune.weight;

    const rowId: number = await store.insert("fortunes", valueBucket);
    return rowId;
  }

  static async updateFortune(fortune: FortuneModel): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const valueBucket: relationalStore.ValuesBucket = {};
    valueBucket["level"] = fortune.level;
    valueBucket["color"] = fortune.color;
    valueBucket["text"] = fortune.text;
    valueBucket["blessing"] = fortune.blessing;
    valueBucket["weight"] = fortune.weight;

    const predicates = new relationalStore.RdbPredicates("fortunes");
    predicates.equalTo("id", fortune.id);
    const rowsAffected: number = await store.update(valueBucket, predicates);
    return rowsAffected > 0;
  }

  static async deleteFortune(fortuneId: number): Promise<boolean> {
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store === null) {
      return false;
    }

    const predicates = new relationalStore.RdbPredicates("fortunes");
    predicates.equalTo("id", fortuneId);
    const rowsAffected: number = await store.delete(predicates);
    return rowsAffected > 0;
  }

  /**
   * 加权随机抽取签文，自动记录到抽签历史
   */
  static async drawRandom(): Promise<FortuneModel | null> {
    const allFortunes: FortuneModel[] = await FortuneService.getAllFortunes();
    if (allFortunes.length === 0) {
      return null;
    }

    let totalWeight: number = 0;
    for (let i = 0; i < allFortunes.length; i++) {
      totalWeight += allFortunes[i].weight;
    }

    let rand: number = Math.random() * totalWeight;
    let selected: FortuneModel = allFortunes[0];

    for (let i = 0; i < allFortunes.length; i++) {
      rand -= allFortunes[i].weight;
      if (rand <= 0) {
        selected = allFortunes[i];
        break;
      }
    }

    // 记录抽签历史
    const store: relationalStore.RdbStore | null = DatabaseService.getRdbStore();
    if (store !== null) {
      const historyBucket: relationalStore.ValuesBucket = {};
      historyBucket["fortune_id"] = selected.id;
      historyBucket["level"] = selected.level;
      historyBucket["color"] = selected.color;
      historyBucket["text"] = selected.text;
      historyBucket["blessing"] = selected.blessing;
      await store.insert("draw_history", historyBucket);
    }

    return selected;
  }

  /**
   * 获取签筒中签文总数
   */
  static async getFortuneCount(): Promise<number> {
    const allFortunes: FortuneModel[] = await FortuneService.getAllFortunes();
    return allFortunes.length;
  }
}
