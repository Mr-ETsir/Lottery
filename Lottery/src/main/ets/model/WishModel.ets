/**
 * @file 愿望数据模型
 * @author
 */
@ObservedV2
export class WishModel {
  @Trace id: number = 0;
  @Trace content: string = "";
  @Trace status: string = "active";
  @Trace createdAt: string = "";

  constructor(id: number, content: string, status: string, createdAt: string) {
    this.id = id;
    this.content = content;
    this.status = status;
    this.createdAt = createdAt;
  }

  static fromRow(row: Record<string, number | string>): WishModel {
    const id: number = row["id"] as number;
    const content: string = row["content"] as string;
    const status: string = row["status"] as string;
    const createdAt: string = row["created_at"] as string;
    const model = new WishModel(id, content, status, createdAt);
    return model;
  }

  toValuesBucket(): Record<string, number | string> {
    const bucket: Record<string, number | string> = {};
    bucket["content"] = this.content;
    bucket["status"] = this.status;
    return bucket;
  }
}
