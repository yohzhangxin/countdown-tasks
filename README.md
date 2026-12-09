# 刻度倒计时 · HarmonyOS 应用

一款基于 HarmonyOS Stage 模型 + ArkTS 开发的倒计时任务应用。可以为任意事情创建倒计时任务，并在任务内添加多个子项，逐项勾选完成，实时查看进度。

---

## 功能特性

- **倒计时任务列表**：按剩余时间自动排序，进行中在前、已结束在后；列表中实时刷新倒计时。
- **新建任务**：支持 6 档快捷时长（15 分钟 / 1 小时 / 1 天 / 3 天 / 7 天 / 30 天），也支持指定日期与时间的精确倒计时；可选 6 种主题色。
- **任务详情大倒计时**：天 / 时 / 分 / 秒四格独立展示，每秒刷新。
- **罗小黑主题插画**：每个任务按主题色自动匹配一只罗小黑风格小猫插画（仰望星空、甜甜入睡、快乐喝奶、玩毛线球、雨中撑伞、抱鱼大笑共 6 款），展示在任务卡片与详情页，创建/编辑时可预览主题形象。
- **悬浮背景设置**：可拖动的悬浮球，默认半隐藏在屏幕边缘；点击展开菜单，可切换 8 种软件背景色、8 种任务卡片背景色，以及 7 种平铺图案（无图案、网格、波浪、方块、菱形、圆点、斜线）。任务卡片底色同时作用于倒计时首页卡片和日程表任务条目，全应用即时生效并持久化保存。
- **任务子项管理**：在任务内添加、勾选完成、删除子项；自动统计完成数量与百分比进度。
- **专注计时**：任务详情内进入独立专注页，可选倒计时或正计时、8 档快捷时长（默认 25 分钟）或自定义分钟数；结束/到点时把**实际专注时长**记录到任务，**精确到秒**（手动结束按真实结束时刻计算，不受定时器刷新间隔影响），倒计时模式自动记录，正计时模式手动结束。日程表任务条目下会显示精确到秒的累计专注时长。
- **四象限分类**：新建/编辑任务时可指定「重要紧急 / 重要不紧急 / 紧急不重要 / 不重要不紧急」，旧任务自动归入「重要不紧急」。
- **日程表 Tab**：底部切换到日程表，顶部为周日历（上一周 / 下一周 / 回到本周，日期带任务小圆点），选中日期后下方按四象限展示当天任务；该页只读，不能新建任务，点击任务可进详情。
- **视图 Tab**：月 / 周 / 日三种粒度查看计划。月视图展示当月 6 周日历并在日期格内直接列出任务色块；周视图展示周日历和每天的任务色块；日视图按日期前后翻页列出当日计划。选中日期后在下方按四象限展示完整任务列表。四象限固定使用红 / 蓝 / 橙 / 灰四种颜色填充背景（色块、分区底色、描边与标识条一致），与日程表、悬浮菜单配色保持统一；该页同样只读。
- **任务编辑与删除**：可修改名称、备注、目标时间、主题色和四象限分类；删除任务时二次确认，子项一并删除。
- **本地持久化**：基于 `@ohos.data.preferences` 存储，应用重启后数据不丢失。

---

## 目录结构

```
CountdownTasks/
├── AppScope/
│   ├── app.json5                        # 应用全局配置（包名、版本、图标）
│   └── resources/base/                  # 应用名称与图标资源
├── entry/
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/EntryAbility.ets   # 应用入口 Ability
│   │   │   ├── common/Constants.ets            # 常量、主题色、快捷时长
│   │   │   ├── data/TaskModel.ets              # 任务/子项模型与不可变构造
│   │   │   ├── data/TaskStore.ets              # preferences 持久化封装
│   │   │   ├── data/ThemeStore.ets             # 背景色全局状态与持久化
│   │   │   ├── utils/TimeUtil.ets              # 倒计时拆分与格式化
│   │   │   ├── components/AddTaskDialog.ets    # 新建/编辑任务弹窗
│   │   │   ├── components/FloatingBall.ets     # 可拖动悬浮框与调色菜单
│   │   │   ├── components/ScheduleView.ets     # 日程表：周日历 + 四象限
│   │   │   ├── components/PlanView.ets         # 视图页：月 / 周 / 日 + 四象限配色
│   │   │   └── pages/
│   │   │       ├── Index.ets                   # 底部 Tab：倒计时 / 日程表 / 视图
│   │   │       ├── TaskDetail.ets              # 详情页：倒计时 + 子项 + 专注入口
│   │   │       └── FocusTimer.ets              # 专注计时页：设置 / 执行 / 结果
│   │   └── resources/base/                     # 路由、字符串、颜色、lxh_1~6 插画与 pattern_* 图案
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   └── oh-package.json5
├── build-profile.json5
├── hvigorfile.ts
├── oh-package.json5
├── preview/
│   ├── index.html                       # 浏览器交互原型（可直接打开）
│   ├── images/lxh_1~6.png               # 原型使用的透明主题插画
│   └── images/patterns/*.png            # 原型使用的平铺背景图案
└── tools/
    ├── generate_icon.py                 # 应用图标生成脚本
    ├── remove_bg.py                     # 插画智能抠图脚本
    └── generate_patterns.py             # 背景图案生成脚本
```

---

## 编译运行

1. 安装 **DevEco Studio 4.1 Release 或更高版本**，并完成 HarmonyOS SDK（API 10 及以上）安装。
2. 打开 DevEco Studio，选择 `File > Open`，选中本目录 `CountdownTasks`。
3. 等待工程同步（Sync）完成；若提示 SDK 版本，可在 `File > Project Structure > Project` 中调整 `compatibleSdkVersion`。
4. 连接真机或启动模拟器，在 `File > Project Structure > Signing Configs` 中勾选 **Automatically generate signature** 完成自动签名。
5. 点击工具栏 `Run` 按钮安装运行。

> 工程使用 `compatibleSdkVersion: "10"`（Stage 模型）。如使用 HarmonyOS NEXT / API 12+ 的 DevEco Studio，IDE 会提示升级兼容版本，按提示确认即可，代码无需改动。

---

## 快速预览

直接用浏览器打开 `preview/index.html`，可以看到与原生应用一致的高保真交互原型：底部三个 Tab 可切换倒计时、日程表与视图；可新建任务（含四象限分类）、编辑、勾选子项、删除，倒计时实时走动；日程表支持按周切换、选日期查看四象限任务；视图页可在月 / 周 / 日之间切换，日历中直接显示任务色块，选中日期后查看四象限详情；任务详情可进入专注计时页体验完整流程。数据保存在浏览器 localStorage 中，侧栏底部提供「重置为示例数据」。

---

## 核心实现说明

- **倒计时驱动**：页面持有一个 `setInterval` 每秒更新 `@State now`，所有剩余时间由 `targetTime - now` 实时计算，避免误差累积。
- **状态刷新**：ArkUI 对 `@State` 对象的深层属性变更不敏感，因此子项增删改都通过 `TaskFactory.cloneWithSubTasks()` 重建任务对象后整体替换，确保列表与进度条正确刷新。
- **数据排序**：首页 `sortedTasks()` 将任务分为进行中与已结束两组，分别按结束时间正序 / 倒序排列后合并。
- **存储格式**：任务列表序列化为 JSON 字符串，通过 `preferences.put()` + `flush()` 落盘。
- **主题插画**：6 张罗小黑风格小猫插画经边缘泛洪抠图转为透明 PNG，按主题色索引动态匹配；原生工程用 `$r('app.media.lxh_N')` 引用，原型用相对路径引用。
- **悬浮框**：`PanGesture` 实现拖动，松手吸附到屏幕左右边缘保持半隐藏；位移小于阈值判定为点击并展开菜单。背景色、任务卡片背景色与图案索引写入 `AppStorage` 实现跨页面实时同步，同时通过 `preferences` 持久化；页面根节点用 `@StorageLink` 绑定，通过 `backgroundColor` + `backgroundImage(..., ImageRepeat.XY)` 实现颜色与图案叠加。任务卡片底色由 `Index` 与 `ScheduleView` 的 `@StorageLink('taskCardBackgroundColor')` 读取，日程表条目另加 1vp 浅色描边以与象限底色区分。图案为 64px 透明平铺 PNG，可自由扩展。
- **日程表与视图**：`Index` 根节点用 `Tabs` 承载三个 Tab 内容。日程表页通过 `ScheduleView` 按目标时间戳匹配选中日期，用 `TimeUtil.weekDays()` 生成周一为首日的周视图；视图页 `PlanView` 用 `TimeUtil.monthDays()` 生成当月 6 周 42 天，`shiftMonth()` / `shiftMonthDay()` 处理跨月翻页与「31 日 → 28 日」边界。月 / 周日历在日期格内按 `quadrant` 渲染任务色块，选中日期后在下方按四象限展示完整列表；日视图支持逐日翻页。四象限颜色统一取自 `QUADRANT_COLORS`（红 / 蓝 / 橙 / 灰），以实色标签和色块、半透明分区底色与描边复用，保证与日程表、表单配色一致。旧任务经 `normalizeQuadrant()` 兜底；两页都只读取任务数据，不提供新建入口。
- **专注计时**：独立页面 `FocusTimer` 用 `setInterval` 每 200ms 更新已用时，倒计时到点自动结束、正计时手动结束；结束时按 `Date.now() - startTs` 重新计算真实经过时间（与上次 tick 取较大值，倒计时模式不超过目标时长），再取 `Math.round(ms/1000)*1000` 按秒取整，通过 `TaskFactory.cloneWithFocus()` 追加 `FocusRecord`，随任务列表一起持久化。`focusTotal()` 汇总累计时长，`formatFocus()` 输出「X小时X分X秒」文案，日程表与详情页实时展示。

---

## 包名

`com.workbuddy.countdowntasks`
