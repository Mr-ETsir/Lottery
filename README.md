# 庙签 — 鸿蒙原生抽签许愿应用

一款模拟传统寺庙抽签祈福的鸿蒙（HarmonyOS）原生应用。摇一摇手机即可抽签，融合古典寺庙美学与新国潮设计风格。

## 功能模块

- **抽签** — 摇一摇/手动抽签，四段式动画序列，五等十五签，加权随机
- **许愿墙** — 愿望增删改查，还愿标记，批量管理
- **个人中心** — 头像/昵称/签名编辑，签筒自定义管理，抽签历史+感悟笔记

## 技术栈

| 类别 | 技术 |
|------|------|
| 语言 | ArkTS |
| UI框架 | ArkUI（声明式） |
| 状态管理 | V2（@ComponentV2 / @Local / @Param） |
| 数据库 | SQLite（relationalStore） |
| 架构 | MVVM |
| 传感器 | 加速度传感器 + 振动马达 |
| 最低API | HarmonyOS API 10 |

## 项目结构

```
Lottery/src/main/ets/
├── lotteryability/     # 应用入口
├── pages/              # 页面组件（View）
│   ├── MainPage.ets          # 主容器（Tab导航+隐私弹窗）
│   ├── FortuneDrawContent.ets # 抽签页
│   ├── WishContent.ets       # 许愿墙页
│   ├── MineContent.ets       # 个人中心页
│   └── Index.ets             # 备用入口
├── viewmodel/          # 业务逻辑层
├── model/              # 数据模型层
└── service/            # 数据访问+传感器服务
```

## 构建运行

1. 使用 DevEco Studio 打开项目
2. 连接鸿蒙设备或启动模拟器
3. 点击运行或执行 `hvigorw assembleHap`

## 许可

纯本地离线应用，无需网络权限，不收集任何用户数据。
