# 庙签移动应用软件 V1.0 — 功能规格设计

## 软件名称

庙签移动应用软件 V1.0

## 软件概述

庙签是一款运行于鸿蒙（HarmonyOS）平台的传统文化娱乐应用，模拟传统寺庙抽签祈福的场景。用户通过摇一摇手机触发抽签动画，随机获得签文，支持许愿管理、签筒自定义、历史回顾等功能。应用采用纯本地化架构，所有数据存储于设备本地数据库，无需网络连接。

## 功能模块

### 模块一：抽签模块

| 功能 | 描述 |
|------|------|
| 摇一摇抽签 | 通过加速度传感器检测手机摇动动作，触发抽签流程 |
| 签筒动画 | 签筒内签条随机晃动、一支签飞出、绽放消失、结果卡片入场的完整动画序列 |
| 手动抽签 | 点击"抽签"按钮手动触发抽签，与摇一摇等效 |
| 签文展示 | 以卡片形式展示签文等级（上上签/上吉签/中吉签/中平签/下下签）、签文正文和祝福语 |
| 权重随机 | 抽签结果按签文权重进行加权随机，权重高的签文出现概率更高 |
| 空签筒检测 | 签筒中无签文时提示错误，阻止抽签动画卡住 |
| 重新抽签 | 展示结果后可点击"再求一签"按钮重置状态并重新抽签 |

### 模块二：许愿墙模块

| 功能 | 描述 |
|------|------|
| 添加愿望 | 通过悬浮添加按钮打开弹窗，输入愿望内容（最长200字），确认后保存 |
| 编辑愿望 | 修改进行中愿望的内容 |
| 删除愿望 | 单个删除愿望（含确认弹窗） |
| 还愿标记 | 将愿望状态从"进行中"改为"已还愿"（含确认弹窗） |
| 状态切换 | Tab切换查看"进行中"和"已还愿"两个列表 |
| 批量删除 | 已还愿列表支持批量勾选和批量删除 |
| 空状态提示 | 列表为空时展示装饰性空白占位和引导文字 |

### 模块三：个人中心模块

| 功能 | 描述 |
|------|------|
| 用户信息 | 展示和编辑昵称、签名 |
| 头像设置 | 支持从系统相册选择照片，或选择六种渐变色头像方案 |
| 签筒管理 | 查看、添加、编辑、删除自定义签文（等级/颜色/权重/签文正文/祝福语） |
| 签筒批量操作 | 签文列表支持批量勾选删除 |
| 抽签历史 | 查看所有抽签历史记录，含签文等级、时间、签文内容 |
| 感悟笔记 | 为每条历史记录添加/编辑个人感悟笔记 |
| 历史批量操作 | 历史列表支持批量勾选删除 |
| BUG反馈 | 展示反馈邮箱地址 |

### 模块四：隐私合规模块

| 功能 | 描述 |
|------|------|
| 隐私政策展示 | 首次启动展示隐私政策与用户协议弹窗 |
| 同意/拒绝 | 同意后初始化数据库并进入应用；拒绝后退出应用 |
| 持久化记录 | 用户同意状态通过Preferences API持久化存储 |
| 传感器权限 | 仅用户同意隐私政策后才初始化加速度传感器 |
| 振动权限 | 抽签成功时提供振动反馈 |

## 数据库表结构

### fortunes 表（签文池）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 签文ID |
| level | TEXT | NOT NULL | 签文等级 |
| color | TEXT | NOT NULL | 等级对应颜色 |
| text | TEXT | NOT NULL | 签文正文 |
| blessing | TEXT | NOT NULL | 祝福语 |
| weight | INTEGER | DEFAULT 0 | 权重值 |

### wishes 表（许愿墙）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 愿望ID |
| content | TEXT | NOT NULL | 愿望内容 |
| status | TEXT | DEFAULT 'active' | 状态（active/fulfilled） |
| created_at | TEXT | DEFAULT datetime('now','localtime') | 创建时间 |

### draw_history 表（抽签历史）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 记录ID |
| fortune_id | INTEGER | NOT NULL | 关联签文ID |
| level | TEXT | NOT NULL | 签文等级 |
| color | TEXT | NOT NULL | 等级颜色 |
| text | TEXT | NOT NULL | 签文正文 |
| blessing | TEXT | NOT NULL | 祝福语 |
| note | TEXT | DEFAULT NULL | 用户感悟笔记 |
| created_at | TEXT | DEFAULT datetime('now','localtime') | 抽签时间 |

## 技术架构

### 架构模式：MVVM

```
pages/              → View（UI组件层）
  Index.ets            入口页
  MainPage.ets         主容器（Tab导航+隐私弹窗）
  FortuneDrawContent.ets  抽签页面
  WishContent.ets      许愿墙页面
  MineContent.ets      个人中心页面
viewmodel/          → ViewModel（业务逻辑层）
  IndexViewModel.ets      抽签业务逻辑
  WishViewModel.ets       许愿业务逻辑
  MineViewModel.ets       个人中心业务逻辑
model/              → Model（数据模型层）
  FortuneModel.ets        签文模型
  HistoryModel.ets        历史记录模型
  WishModel.ets           愿望模型
service/            → Service（数据访问层）
  DatabaseService.ets     数据库初始化与种子数据
  FortuneService.ets      签文CRUD操作
  HistoryService.ets      历史CRUD操作
  WishService.ets         愿望CRUD操作
  SensorService.ets       加速度传感器服务
```

### 数据存储

- 关系型数据库：SQLite（通过 @kit.ArkData 的 relationalStore）
- 键值存储：Preferences API（隐私同意状态、用户偏好）

### 传感器

- 加速度传感器：检测摇一摇动作
- 振动马达：抽签成功时短促振动反馈

### 系统权限

- ohos.permission.ACCELEROMETER：加速度传感器（运行时授权，inuse模式）
- ohos.permission.VIBRATE：振动控制

## 测试账号

| 角色 | 说明 |
|------|------|
| 普通用户 | 无需登录，应用启动即用。首次启动需同意隐私政策。 |
