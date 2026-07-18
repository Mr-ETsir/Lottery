/**
 * @file 签文数据模型
 * @author
 */
@ObservedV2
export class FortuneModel {
  @Trace id: number = 0;
  @Trace level: string = "";
  @Trace color: string = "";
  @Trace text: string = "";
  @Trace blessing: string = "";
  @Trace weight: number = 0;

  constructor(id: number, level: string, color: string, text: string, blessing: string, weight: number) {
    this.id = id;
    this.level = level;
    this.color = color;
    this.text = text;
    this.blessing = blessing;
    this.weight = weight;
  }

  static fromRow(row: Record<string, number | string>): FortuneModel {
    const id: number = row["id"] as number;
    const level: string = row["level"] as string;
    const color: string = row["color"] as string;
    const text: string = row["text"] as string;
    const blessing: string = row["blessing"] as string;
    const weight: number = row["weight"] as number;
    const model = new FortuneModel(id, level, color, text, blessing, weight);
    return model;
  }

  toValuesBucket(): Record<string, number | string> {
    const bucket: Record<string, number | string> = {};
    bucket["level"] = this.level;
    bucket["color"] = this.color;
    bucket["text"] = this.text;
    bucket["blessing"] = this.blessing;
    bucket["weight"] = this.weight;
    return bucket;
  }
}
