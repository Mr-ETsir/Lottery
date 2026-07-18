/**
 * @file 数据库服务 - 初始化RDB, 建表, 插入默认签文
 * @author
 */
import { relationalStore } from "@kit.ArkData";
import { common } from "@kit.AbilityKit";

const DB_NAME: string = "TempleFortune.db";
const DB_VERSION: number = 1;

const CREATE_FORTUNES_TABLE: string = `
  CREATE TABLE IF NOT EXISTS fortunes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    level TEXT NOT NULL,
    color TEXT NOT NULL,
    text TEXT NOT NULL,
    blessing TEXT NOT NULL,
    weight INTEGER DEFAULT 0
  )
`;

const CREATE_WISHES_TABLE: string = `
  CREATE TABLE IF NOT EXISTS wishes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    content TEXT NOT NULL,
    status TEXT DEFAULT 'active',
    created_at TEXT DEFAULT (datetime('now','localtime'))
  )
`;

const CREATE_HISTORY_TABLE: string = `
  CREATE TABLE IF NOT EXISTS draw_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    fortune_id INTEGER NOT NULL,
    level TEXT NOT NULL,
    color TEXT NOT NULL,
    text TEXT NOT NULL,
    blessing TEXT NOT NULL,
    note TEXT DEFAULT NULL,
    created_at TEXT DEFAULT (datetime('now','localtime'))
  )
`;

const SEED_FORTUNES: string[] = [
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('上上签','#C59B3C','鸿运当头，万事亨通。\n事业腾达，财源广进，诸事皆宜。','大吉大利',10)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('上上签','#C59B3C','吉星高照，紫气东来。\n学业有成，贵人相助，前途无量。','前程似锦',10)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('上上签','#C59B3C','天赐良缘，龙凤呈祥。\n家和业兴，福寿双全，如意吉祥。','福寿双全',10)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('上吉签','#D4A017','运势亨通，机遇频现。\n勤勉务实，必有收获，不可懈怠。','勤则有成',25)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('上吉签','#D4A017','云开见日，渐入佳境。\n持之以恒，功到自然成。','功到自成',25)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('上吉签','#D4A017','春风得意，乘势而上。\n把握当下，未来可期。','未来可期',25)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('中吉签','#5B8C5A','平稳顺遂，小有收获。\n脚踏实地，步步为营，终有所成。','稳中有进',30)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('中吉签','#5B8C5A','虽有波折，不足为虑。\n保持平常心，自有转机。','自有转机',30)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('中吉签','#5B8C5A','循序渐进，水到渠成。\n不必急躁，时运自会眷顾。','水到渠成',30)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('中平签','#8B7D72','运势平平，无大喜无大忧。\n守成为上，静待时机。','守成为上',25)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('中平签','#8B7D72','得失参半，福祸相依。\n谨言慎行，可保平安。','谨言慎行',25)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('中平签','#8B7D72','波澜不惊，一切如常。\n安分守己，顺其自然。','顺其自然',25)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('下下签','#999999','时运不济，诸事不宜。\n宜静不宜动，韬光养晦，静待时机。','静待时机',10)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('下下签','#999999','前路崎岖，多有阻碍。\n勿急勿躁，守得云开见月明。','守得云开',10)",
  "INSERT INTO fortunes (level, color, text, blessing, weight) VALUES ('下下签','#999999','运势低迷，慎防口舌。\n凡事三思，退一步海阔天空。','三思而行',10)"
];

export class DatabaseService {
  private static rdbStore: relationalStore.RdbStore | null = null;
  private static appContext: common.UIAbilityContext | null = null;

  static getRdbStore(): relationalStore.RdbStore | null {
    return DatabaseService.rdbStore;
  }

  static getContext(): common.UIAbilityContext | null {
    return DatabaseService.appContext;
  }

  static async init(context: common.UIAbilityContext): Promise<void> {
    DatabaseService.appContext = context;

    if (DatabaseService.rdbStore !== null) {
      return;
    }

    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    const store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
    DatabaseService.rdbStore = store;

    await DatabaseService.createTables(store);
    await DatabaseService.seedFortunes(store);
  }

  private static async createTables(store: relationalStore.RdbStore): Promise<void> {
    await store.executeSql(CREATE_FORTUNES_TABLE);
    await store.executeSql(CREATE_WISHES_TABLE);
    await store.executeSql(CREATE_HISTORY_TABLE);
  }

  private static async seedFortunes(store: relationalStore.RdbStore): Promise<void> {
    const predicates = new relationalStore.RdbPredicates("fortunes");
    const resultSet: relationalStore.ResultSet = await store.query(predicates);
    const count: number = resultSet.rowCount;
    resultSet.close();

    if (count === 0) {
      for (let i = 0; i < SEED_FORTUNES.length; i++) {
        await store.executeSql(SEED_FORTUNES[i]);
      }
    }
  }
}
