/**
 * @file 抽签历史数据模型
 * @author
 */
@ObservedV2
export class HistoryModel {
  @Trace id: number = 0;
  @Trace fortuneId: number = 0;
  @Trace level: string = "";
  @Trace color: string = "";
  @Trace text: string = "";
  @Trace blessing: string = "";
  @Trace note: string = "";
  @Trace createdAt: string = "";

  constructor(id: number, fortuneId: number, level: string, color: string, text: string,
    blessing: string, note: string, createdAt: string) {
    this.id = id;
    this.fortuneId = fortuneId;
    this.level = level;
    this.color = color;
    this.text = text;
    this.blessing = blessing;
    this.note = note;
    this.createdAt = createdAt;
  }

  static fromRow(row: Record<string, number | string>): HistoryModel {
    const id: number = row["id"] as number;
    const fortuneId: number = row["fortune_id"] as number;
    const level: string = row["level"] as string;
    const color: string = row["color"] as string;
    const text: string = row["text"] as string;
    const blessing: string = row["blessing"] as string;
    const note: string = (row["note"] as string) || "";
    const createdAt: string = row["created_at"] as string;
    const model = new HistoryModel(id, fortuneId, level, color, text, blessing, note, createdAt);
    return model;
  }
}
