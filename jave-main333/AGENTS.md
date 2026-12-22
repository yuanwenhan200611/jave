# AGENTS.md — 项目上下文备忘（给 AI / 下次重置后自己看）

> 本文件存在的唯一目的：**电脑每次重启会被重置，下次开机要能直接照做，不要重新推理。**
> 只读这一份 + 双击 `start.bat` 即可，不要再去翻源码猜结构。

## 一句话定位
全栈「登录页」示例项目，前端 Vue3+Vite，后端 Spring Boot。
根目录：`C:\Users\Administrator\Desktop\jave-main\jave-main`
（注意：文件夹名 `jave-main` 是 `java-main` 的笔误，不用改，记住就行。）

## 目录结构
```
jave-main/
├── start.bat            # 一键启动（GBK 编码，相对路径）
├── pause.bat            # 一键停止（GBK 编码）
├── AGENTS.md            # 本文件
├── README.md            # 给人看的运行说明
├── login-vue/           # 前端：Vue3 + Vite6
│   ├── package.json     # 仅 vue / @vitejs/plugin-vue / vite / vite-plugin-singlefile
│   ├── package-lock.json
│   ├── vite.config.js   # host: true(0.0.0.0):5173，/api 代理到 http://127.0.0.1:8081
│   └── src/...
└── springBootTest/      # 后端：Spring Boot 3.4.5 (Java 17 target)
    ├── mvnw / mvnw.cmd  # Maven Wrapper（本机没有全局 mvn，必须用这个）
    ├── pom.xml
    ├── .mvn/maven.config # 已加 -T 1C 并行构建，加速
    └── src/main/resources/
        ├── application.properties      # spring.profiles.active=dev
        ├── application-dev.properties  # server.port=8081
        └── ...（MySQL 数据源配置在 application.properties）
```

## 关键事实（必记）
- **前端端口 5173**，**后端端口 8081**。**已不再写死局域网 IP**（2026-12-22 改）：`vite.config.js` 用 `host: true`（监听 0.0.0.0）+ 代理 `/api` → `http://127.0.0.1:8081`；`application.properties` 用 `server.address=0.0.0.0`；`start.bat` 自动打开 `http://localhost:5173`。本机直接 localhost 访问，局域网其他设备用本机当前 IP:5173 访问，换网络/换 IP 都不用再改配置。
  → 历史坑：旧版写死 `192.168.68.32`，机器 IP 变成 192.168.64.190 后 Vite 报 `EADDRNOTAVAIL` 起不来、start.bat 等 5173 超时、浏览器不打开项目页。**别再写死任何 IP。**
- **前端未引入 vue-router**：`App.vue` 用 `view` 状态机切换 `'login' | 'register' | 'adminLogin' | 'admin' | 'home' | 'secret' | 'skill' | 'rank' | 'forum'`，登录成功后进首页，顶部导航（共享组件 `src/components/SectNav.vue`）在宗门各页面间切换。
  现有视图：home / secret / skill / cultivation / quest / market / rank / forum / profile（SECT_VIEWS 同步维护）。
  → 新增页面时继续用 `view` 状态机，或届时再引入 vue-router（需 `npm i vue-router`）。
- **后台管理系统（2026-11-27 新增）**：首页起任意宗门页顶部导航右侧有「后台管理」按钮 → 独立后台登录页（**只有登录，没有注册**）→ 洞府数据管理台。
  - 前端：`src/components/AdminLoginForm.vue`（独立登录卡，演示执事 `admin / 123456`）、`AdminPage.vue`（列表/搜索/分页/新增/编辑/删除/概览）、`src/api/admin.js`（token 存 `localStorage.jiyou_admin_token`，请求头 `X-Admin-Token`）。App.vue 用 `provide('openAdmin')` 把入口传给 SectNav，避免九个页面层层转发事件；`adminLogin/admin` 视图不走 BrandPanel 和登录卡片。
  - 后端：`controller/AdminController.java` + `service/AdminService.java` + `entity/AdminUser.java` + `mapper/AdminUserMapper.java` + `util/AdminSessionUtil.java`（内存 token，2 小时有效，401 表示会话失效）。数据主体就是首页修行速览/洞府页用的 `user_profile`：账号、道号、头像、境界、修为、堂口、道语；境界/堂口校验沿用 `RealmTier` 与六堂口径，删档案不删前台账号（下次进洞府会自动重建默认档案）。
  - SQL：`ensure_db.sql` 第 14 节幂等建 `admin_user` 并种入 admin；`login_db.sql` 全量重建脚本同步建表。start.bat 不用改。
  - 管理接口：`POST /api/admin/login`、`POST /api/admin/logout`、`GET /api/admin/session`、`GET/POST /api/admin/profiles`、`PUT/DELETE /api/admin/profiles/{username}`。除 login 外都查 `X-Admin-Token`。
- **宗门四堂（2026-11-09 已上线）**：
  - 功法阁 `SkillPage.vue`：复用 /api/home/search 按功法分类检索，分堂 tab = 功法的二级分类；
  - 秘境 `SecretPage.vue`：「随机探秘」走 POST /api/secret/roam（天机引路费 200 贡献值，每次必收；旧的免费 /api/sect/explore 已下线）；
    随机探秘奖励走寒酸口径（45% 空手而归），秘境永不产出贡献值；指定秘境破界门票每次照收，无「已开辟免费重游」；
  - 宗门榜 `RankPage.vue`（2026-11-25 完善）：GET /api/sect/rank?username=&sortBy=power|contribution&tier=elder|disciple|all
    + GET /api/sect/halls?username=&tier=（sect_member 表 NPC + **当前登录玩家实时折算**，战力/贡献双榜 ×
    **长老榜/弟子榜双辈分榜**、前三领奖台、「我的名次」（本榜内）+ 距上一名差距、**身份筛选 chips**、
    境界层级 + 小层次图例、道号/境界/层次/身份/堂口搜索、刷新按钮）。默认进长老榜；玩家境界不够时显示「去弟子榜」引导。
    → 玩家**不写 sect_member 表**（避免污染种子数据）：SectService.buildMeEntry 复用 ProfileService.getProfile 取数，
    战力 = 修为×10 + 已习功法数×2000 + 已完成任务数×1000 + 10000 底薪，贡献 = 洞府口径的累计贡献值；
    VO 为 `vo/RankEntryVO`（多带 me/cultivation/username/tier/tierLabel/elder/stage/realmFull 字段）。改数值只动 SectService 顶部 4 个常量。
    **排序口径（2026-11-25 定稿）**：长老榜/全宗榜按 sortBy=power|contribution 切换；**弟子榜固定按修为排位**，
    用 `RealmTier.realmWeight(realmFull)` 降序（大境界×100+层次序号），战力仅并列时作次参考——
    SectService.rankBoard 里 disciple 分支提前 return，前端弟子榜隐藏战力/贡献切换、显示「📿 修为榜」，
    领奖台主数值与「距上一名」文案在弟子榜改显修为境界。改排序只动 SectService 这一分支 + RankPage 的 boardValue/gapText。
    **身份称号口径**：魔尊只是称号不是修为——宗主血无常 `title=魔尊 / realm=渡劫 / stage=九劫`（不再是 realm=魔尊）；
    弟子身份与修为严格一一对应：炼气=记名弟子、筑基=外门弟子、金丹=内门弟子、元婴·化神=真传弟子（圣子/圣女为化神巅峰值）。
    两份 sql 的 INSERT + 阶段回填 CASE + 3.2 幂等 UPDATE 三处必须同步，老库靠 3.2 纠正。
    **标签去重（2026-11-25）**：榜单/档案只显示身份 title（魔尊/太上长老/内门弟子/外门弟子…），
    不再显示辈分标签（弟子境/真传境/长老境/至尊境）——RankPage 已删 tier-tag 与 tier-legend 图例、
    ProfilePage 已删 tier-tag 与境界下拉里的 tierLabel；后端 tier/tierLabel 字段保留（VO/其它页可能用），只是前端不展示。
    身份细分照旧（不强制并成内门/外门两档），魔尊即宗主、长老榜人人带「长老」、弟子用内门/外门弟子身份区分。
    **战力口径（2026-11-25）**：同一大境界内小层次越高战力越高、跨境界整体递增（战力是纯展示种子值，改它只影响长老榜/全宗榜的战力榜排序，不动修为体系）。
    两份 sql 的 INSERT + 3.1 阶段回填 CASE + 3.3 幂等 UPDATE 三处同步纠正 8 处倒挂：阿蛮金丹中期31万、谢无咎化神后期89万、
    铁面判/鬼手翁炼虚圆满185/182万（须>大成墨鸦180万）、赤炎老祖合体后期395万、玉面罗刹合体巅峰415万、白骨真人渡劫七劫850万、
    千面魔君层次由非法的「大乘圆满」改「大乘后期」（大乘只有初/中/后/巅峰）。改战力三处都要动，老库靠 3.3 纠正。
  - **境界分层统一口径（2026-11-25）**：后端 `util/RealmTier.java`、前端 `src/utils/realm.js` 两份同源定义。
    十大境界不变：炼气/筑基/金丹=弟子境，元婴/化神=真传境，炼虚/合体/大乘/渡劫=长老境，魔尊=至尊境。
    分榜规则：**炼虚及以上进长老榜**（长老境+至尊境），化神及以下进弟子榜。
    **每个大境界再分小层次（STAGES）**：炼气一层~九层；筑基/金丹/元婴/化神/合体/大乘 初期/中期/后期/巅峰；
    炼虚 小成/大成/圆满/巅峰；渡劫 一劫/三劫/五劫/七劫/九劫；魔尊 一重/三重/五重/七重/九重。
    修为门槛 REALM_THRESHOLD 也在 RealmTier（CultivationService 已改为引用），`stageOf(realm,cultivation)`
    按境界区间折算层次，`fullRealm()` 拼完整境界（如「炼虚小成」）。sect_member 加 `stage` 列（幂等加列见两个 sql）。
    CultivationService.REALMS、QuestService.REALM_ORDER、ProfileService.REALMS、洞府境界下拉都已改为引用统一定义，
    **不要再各处硬写境界数组**。改境界顺序/分层/层次只动这两份工具文件，且必须前后端同步。
    → 展示完整境界的页面（RankPage/ProfilePage/HomePage/CultivationPage/ForumPage）统一用
    `fullRealm(realm, stageOf(realm, cultivation))`，玩家没有独立 stage 字段，一律按修为现算；
    **注意 fullRealm 第二参数是层次字符串不是修为数**，曾因传成 cultivation 导致只显示大境界，已修。
  - **宗门人物种子（2026-11-25 扩充至 78 人）**：`sql/seed_sect.sql` + `sql/ensure_db.sql` 同步维护（判重插入，可反复执行）。
    长老榜 39：宗主/副宗主各1、太上长老5、内门长老10、外门长老15、执法/内务/丹殿长老/堂主/长老/首席弟子若干；
    弟子榜 39：圣子1、圣女1、真传弟子12、内门弟子11、外门弟子8、记名弟子6（+ admin 玩家实时折算入榜 → 40）。
    （2026-11-25 身份/修为对齐后：苏九黎/谢无咎→真传、雷小斧/苏小媚/阿蛮→内门，合计不变）
    加新人只改这两份 sql 的 INSERT UNION ALL 列（含 stage），改完手动 `mysql < sql/seed_sect.sql` 施用到库。
    前端身份筛选 GRADE_ORDER/GRADE_ICON 在 RankPage.vue，新身份记得补进去（否则图标回落为「·」）。
  - 血辩台 `ForumPage.vue`（原论道，2026-11-18 魔宗化改造）：GET /api/forum/posts（username 可选，返回 incensedIds/counteredIds）
    + POST /api/forum/posts（开坛讲道：20 灵石设坛，修为 +60~150，60s 调息）
    + POST /api/forum/posts/{id}/incense（香火供奉：10 灵石，自己 +15~40 修为，帖主 +5 贡献分成）
    + POST /api/forum/posts/{id}/counter（驳道：押 50 修为，45% 胜 +120~300 / 败 -50）。
    论道即修炼：消耗/修为统一走 CultivationService.settle 落 cultivation_log（兼作调息判定）；
    帖主分成落 forum_income（魔功殿/洞府余额口径均已计入）；动作防重靠 forum_like 表 UNIQUE(post_id,username,action)。
  → 对应建表与种子在 sql/seed_sect.sql（ensure_db.sql 已并入，start.bat 自愈无忧）。新 Mapper 必须加 @Mapper 注解，否则启动报 bean not found。
- **魔功殿·增修为（2026-11-18 已上线）** `CultivationPage.vue`：五种魔宗法门修炼增修为（魔窟苦修/吞噬血丹/血祭秘法/夺舍夺元/吞天魔功，
  各有冷却与反噬概率），接口 GET /api/cultivation/info + POST /api/cultivation/practice（CultivationService/CultivationController）。
  修为存 `user_profile.cultivation`（ensure_db.sql 第 11 节幂等加列），跨门槛自动晋升境界（只升不降）；
  流水存 `cultivation_log`（兼作冷却判定）。
  经济闭环：任务阁赚灵石/贡献 → 魔功殿花灵石/贡献换修为；洞府 contributionAvailable 已扣魔功殿消耗。
  法门概率/收益/冷却全部硬编码在 CultivationService 的 METHODS/rollOutcome/rollDelta，要调数值只改这一个文件。
- **坊市·交易市场（2026-11-23 已上线）** `MarketPage.vue`：魔宗风格买卖页（灵石经济第三极）。
  - GET /api/market/list?username=&category= → 灵石余额 + 在售货品 + 分类角标 + 储物空间可寄售藏品（含估价）
  - POST /api/market/buy { username, itemId } → 扣灵石；法宝/残篇/神通入储物空间，功法免贡收录（user_skill, cost=0），丹药当场服用（cultivation_log, method_key=market）
  - POST /api/market/sell { username, rewardId } → 坊市牙人按品阶估价回购，得灵石；卖出后 secret_reward.status=1，从储物空间消失
  - POST /api/market/list-item { username, rewardId, price } → 玩家私摊：自由标价（牙人估价 0.5~3 倍，估价为确定性公式，前端展示与后端校验一致），挂单时 secret_reward.status=2（寄售中，不在储物空间）
  - POST /api/market/cancel { username, itemId } → 撤单，藏品状态回 0；已成交不可撤
  - 私摊成交：其他弟子买走时双向结算（买家 -price、卖家 +price、各记一条 market_order）；自家摊位不可自买自卖
  - 游方散修：每次 GET /list 有 18% 概率挑走一件「价格 ≤ 估价×1.5」的玩家私摊，单人也有成交机会
  - GET /api/market/orders?username= → 交易手札（market_order，buy/sell 流水）
  - 摊位货品存 `market_item`（NPC 摊主：噬魂老魔/白骨夫人/鬼手药王/玄阴子… + 玩家私摊 seller_type=user / reward_id 关联藏品），在售 NPC 货 < 20 件时 MarketService.restock() 自动随机补货；
    品阶权重 黄50/玄30/地15/天5，价格按品阶×类型系数；药名/价格/概率全硬编码在 MarketService。
  - **货品目录与说明（2026-12-02 二轮扩充）**：`MarketService` 里的 `GOODS_POOL` / `MATERIALS` 是唯一货品目录——
    法宝 16、残篇 9、神通 16、丹药 46、功法 16、妖兽材料 44，每件货品的 `description` 都写清功效 / 用法 / 入手去向，
    前端货架不再截断说明。随机上架权重：材料 7、丹药 5、法宝 3、功法 2、神通 2、残篇 1（20 席循环），`MIN_STOCK=20`。
    加新货只改这两个池子（`FORGE_PRODUCTS` / `MATERIAL_EDIBLE` / `FORGE_ONLY_REASON` 都由 MATERIALS 自动生成），
    别在 SQL 种子里堆货——`start.bat` 执行的 `sql/ensure_db.sql` 每次启动都会清掉旧 NPC 在售货架，
    下次访问由 `restock()` 按新目录补满；玩家私摊不动。
  - **妖兽材料（2026-12-02 新增）**：`itemType=material` / `secret_reward.reward_type=material`。
    买下后入储物空间（自动服用的是 `pill`，材料不会当场用掉），可在坊市「寄售货栈」或洞府「储物空间」上二选一：
    `POST /api/market/use-material { username, rewardId, action }`，`action=consume` 熔为修为（`cultivationService.settle`,
    methodKey=market，收益约为同阶丹药八成），`action=forge` 消耗材料炼成同品阶法器（`secret_reward`，可再卖/挂私摊）。
    两种操作都把原 `secret_reward.status` 置 1，不可重复；品阶按 rarity 折算（common/黄、uncommon/玄、rare/地、epic+legendary/天）。
    **材料分两类（2026-12-02 二轮）**：`m()` 建「可服用 + 可炼宝」（28 种），`mf()` 建「只可炼宝」（16 种，写清不可入口的缘由，
    如玄铁犀甲/毒蝎尾针/雷鹏羽/幻蝶翅粉）。`MATERIAL_EDIBLE` 是唯一判定口径：`itemCard` / `sellableCards` 输出 `edible`，
    坊市卡片与洞府「储物空间」据此隐藏「服用」按钮；后端 `useMaterial(consume)` 也按它拒绝（`FORGE_ONLY_REASON` 给出提示）。
    货架说明里「服用：」与「只可炼宝」是文案标记——`SecretService.storageCards` 靠 detail 判断 edible，改文案别删这两个关键词。
    材料名 → 炼宝产物名的映射在 `MATERIALS` 的 `product` 字段，`FORGE_PRODUCTS` 自动生成，改材料名要同步改产物。
    可交易类型常量 `TRADEABLE_TYPES`（含 material）统一管估价回购 / 私摊 / 寄售列表，新增类型记得加进去。
  - 灵石账本：买卖都记 `forum_income`（source=market，买为负、卖为正），因此 CultivationService.stonesBalance 与洞府余额口径自动一致，不需要改动。
- **后端强依赖 MySQL**：`jdbc:mysql://localhost:3306/login_db`，用户 `root`，密码 `123456`。
  → **本机已安装 MySQL 8 且开机自启**（客户端在 `C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe`）。
  `login_db` 与 `user` 表通过 `sql/login_db.sql` 建好（完整版，含 DROP，手动重建用）。
  **`start.bat` 启动时会自动执行 `sql/ensure_db.sql`**（幂等：CREATE ... IF NOT EXISTS +
  演示账号仅在缺失时插入），所以**环境重置后库被清空也能一键自愈，不用再手动跑 SQL**。
  → 演示账号 admin / test，密码均为 123456（MD5=e10adc3949ba59abbe56e057f20f883e）。
- **MySQL 数据目录已迁到 D:（防重置丢数据）**：原 `datadir` 在 `C:\ProgramData\MySQL\...\Data`（C 盘会被重置清掉 → 之前 login_db 老是丢）。
  **2026-11-09 已重新把 datadir 改到 `D:\MySQLData`**（`my.ini` 第 97 行 `datadir=D:/MySQLData`，备份 `my.ini.bak` 在同目录），
  ACL 已授权 `NT SERVICE\MySQL80` / SYSTEM / Administrators / Everyone。
  ⚠️ 历史教训：2026-11 前的一次重置把之前的 D:\MySQLData 迁移连同 my.ini 一起弄丢了，login_db 被清空、
  前端 `login-vue/src/assets/home-bg.jpg`（未提交 git 的本地文件）也丢了，均已修复。
  → 防丢失已做两件事：① 背景图已提交进 git（commit 83e1451）；② datadir 重新指向 D 盘（本次已验证 @@datadir=D:\MySQLData）。
  若某次重置把 my.ini 也还原成 C:（极端情况），`start.bat` 的 `ensure_db.sql` 仍会自动重建 login_db（仅演示账号），
  应用照常可用，只是自注册账号需重新建——属兜底，正常不会触发。
- **工具链**（本机已具备）：Node v22、npm 10、Java Zulu 21（跑 Java17 target 没问题）、Maven 走 Wrapper。
- **每次重启会删 `node_modules` 和 `target`**，但 `~/.m2`（Maven 仓库）和 npm 缓存**不会被删**。
  → 所以 `npm ci` 和 `mvnw` 基本是缓存命中，不会满世界重新下载（除非整台机器被重装镜像）。
- 脚本一律用**相对路径** + `%~dp0`，放哪都能跑；`.bat` 必须是 **GBK 编码**（中文注释/控制台中文）。
- **`.mvn/wrapper/maven-wrapper.jar` 曾丢失导致 mvnw 报 classworlds ClassNotFound**，2026-10-16 已从
  Maven Central 重新下载放回。若再报同样错误，先检查这个 jar 是否还在。

## 怎么做（标准启动流程）
1. 双击 `start.bat`（或命令行 `start.bat`）。
2. 它会：检查 node/java → 尝试启动 MySQL 服务（没有就跳过）→ 新窗口 `npm ci`+`npm run dev` 起前端 → 另一个新窗口 `mvnw spring-boot:run`（先离线 `-o`，失败回退在线）起后端 → 等待 5173 端口就绪后**自动打开默认浏览器**到登录页 http://localhost:5173。
3. 关项目：双击 `pause.bat`，按端口 8081/5173 杀进程。

## 已做的“提速”优化
- `springBootTest/.mvn/maven.config` 写入 `-T 1C`：Maven 并行构建，明显快。
- 前端用 `npm ci --prefer-offline --no-audit --no-fund --progress=false`：锁定版本 + 走缓存，比 `npm install` 快且确定。
- 前端与后端各开独立窗口、**并行**拉起；拉起后自动等前端端口就绪并打开浏览器（「点一下就进网页」）。
- 后端 `spring-boot:run -DskipTests`：跳过测试，省时间。
- 离线优先（`-o`），缓存齐全时最快；缓存缺失自动回退在线。

## 还缺什么 / 建议（下次可补）
1. ~~MySQL 运行时~~ 已解决：本机装了 MySQL 8，`login_db` 已初始化。
2. 没有「整仓库」级别的 README，已补一个根 `README.md`。
3. 若希望后端彻底不依赖外网：确保 `.m2/repository` 在重置后仍在；若会被清，首次启动会慢（下依赖），属正常。

## 失败排查速查
- 前端起不来：看 5173 窗口日志；多半是 `npm ci` 网络问题 → 联网后重试。
- 后端起不来且报 JDBC/连接失败：**几乎一定是 MySQL 没开或没建库**，先装/起 MySQL 并执行 `sql/init.sql`。
- 报 `mvn` 不是命令：正常，本就该用 `mvnw.cmd`，别去装全局 mvn。
- 中文乱码：确认 `.bat` 是 GBK；控制台默认 936 即可。

## 已知坑（已修，别再改回）
- **`user` 是 MySQL 保留字**：实体 `User.java` 的 `@TableName` 必须用反引号写成 `` @TableName("`user`") ``，否则 MP 生成的 `INSERT/SELECT ... FROM user` 不带引号会语法错误 → 注册/登录 500。**不要改回 `"user"`。**
- 已加 `common/GlobalExceptionHandler.java`：后端任何未捕获异常都会以 `Result.error(500, 真实信息)` 返回，前端会**直接显示真实报错**而非笼统「服务器错误」，便于定位。
- **Git Bash 里跑 `mvnw`（sh 脚本）会报 classworlds ClassNotFound**——这是 Git Bash 路径转换的坑，与项目无关。
  用户实际走 `start.bat` → cmd → `mvnw.cmd`，已验证可用（2026-10-16）。**排查时别用 Git Bash 跑 mvnw 下结论。**
- **WorkBuddy 沙箱环境会注入 `SERVER__PORT` 环境变量**，Spring Boot 宽松绑定会把它当 `server.port`，
  覆盖 application-dev.properties 的 8081 → 后端起在随机端口或启动失败。真实用户机器无此变量，不受影响；
  仅在本沙箱内手动起后端时需要 `export SERVER__PORT=8081`。
- **前端 UI 已改为「天命大反派·修仙」暗色魔修主题**（2026-10-16，2026-11-27 宗门改名「寂幽门」）：
  主题变量集中在 `login-vue/src/styles/global.css` 的 `:root`（新增 `--violet/--violet-soft` 幽紫点缀），
  文案散布在 BrandPanel/LoginForm/RegisterForm/SectNav 与各页脚。要换回浅色 SaaS 风就改那几个文件，别只改一处。
- **宗门显示名「寂幽门」（2026-11-27 改）**：原「逆天魔宗」已从 index.html 标题、BrandPanel、SectNav
  和全部页脚清除；登录/注册页同步改成幽寂调性（水印/印章「寂」、logo 换门形、「幽门夜启 / 寂影独行」）。
  登录页功能补充全在 `LoginForm.vue` + `App.vue`：
  「刻入魂印」= 只把道号写进 `localStorage.jiyou_remembered_username`（不存密码、不自动登录），
  另有动态校验提示、服务端错误行内提示、提交 spinner、
  「秘咒失传」说明面板（后端没有重置接口，只能告知演示账号/联系执事）。
  ⚠️ 2026-11-27 用户要求：把「即刻入宗」下面那行试炼账号一键填入已删掉，`fillDemo` 与 `.demo-hint` 样式也一并移除，
  别再加回来；演示账号信息只留在「秘咒失传」面板里。改这些别去翻后端，`remember` 参数后端目前仍不消费。
  视觉氛围（2026-11-27 加强）：BrandPanel 有幽火浮尘（`.brand-motes`）、印章呼吸光环（`.seal-halo`）、
  内描边和竖排门匾小字；LoginForm/RegisterForm 标题下有渐变细线，表单侧有淡墨「幽」字；
  App.vue 登录卡片顶边有缓慢扫过的幽光。所有动效都带 `prefers-reduced-motion` 降级。

---

## 【2026-12-14 重大改造】已切换为《诡异复苏》收容局主题（6 大主页）

> 原「寂幽门/天魔门」修仙宗门模板已整体改造为小说《诡异复苏》风格的**诡秘收容局调查终端**。
> 登录认证体系（user 表 /api/login /api/register）**保持不变**，演示账号仍是 admin / test，密码 123456。
> 旧的宗门页面组件（HomePage/SecretPage/SkillPage/CultivationPage/QuestPage/MarketPage/RankPage/ForumPage/ProfilePage）
> 已不再被 App.vue 引用，成为死代码（保留未删，别误以为是主流程）。

### 前端（login-vue/src）
- **App.vue**：view 状态机改为 6 大主页 `search | mission | relic | archive | base | status`，登录后默认进 `search`；SECT_VIEWS 同步为这 6 个 key。
- **6 个新页面组件**：`SearchPage.vue`(检索) / `MissionPage.vue`(委托) / `RelicPage.vue`(诡物) / `ArchivePage.vue`(档案) / `BasePage.vue`(据点) / `StatePage.vue`(状态)。全部 import SectNav.vue。
- **SectNav.vue**：导航改为 6 项 + 品牌名「诡异复苏」；头像点击进 status；保留 provide('openAdmin') 后台入口。
- **api/gx.js**：6 大模块接口封装，统一 /api/gx/**。
- **主题**：`styles/global.css`（幽青/血红冷色调变量）、`styles/gx.css`（6 页共享卡片/徽章/按钮/弹层样式，main.js 引入）、BrandPanel/LoginForm/RegisterForm/AdminLoginForm/AdminPage 文案改为收容局调性。
- **背景**：App.vue 用 `filter: hue-rotate(150deg)` 把 bg-main.jpg 调成冷青色。
- 状态页「画面失真」设置会给 body 挂 `.fx-distortion`（global.css 里的 gx-glitch 动画）。

### 后端（springBootTest）
- 新代码：`entity/Gx*.java`(10 个) + `mapper/Gx*Mapper.java`(10 个，@Mapper) + `service/GxService.java`(业务中枢) + `controller/GxController.java`(/api/gx/**)。
- GxService 有 `ensureStatus()`：新用户首次访问任意页会自动建 gx_status 默认档案（无需手动初始化）。
- 玩法闭环：接委托→得诡币+侵蚀；完成写结局(收容成功/撤离/沦陷)；购买扣诡币入仓；休息/药剂降侵蚀(不根除，最低 3)；驾驭高增速诡物增侵蚀；侵蚀进度实时折算 bodyState。

### 数据库（sql/gx_db.sql）—— start.bat 已自动执行
- 10 张 `gx_` 表：codex(档案) / commission(委托) / user_commission(委托记录) / relic(诡物) / supply(物资目录) / inventory(仓库) / facility(设施) / status(状态) / record(个人记录) / search_history(搜索历史)。
- **脚本自带 CREATE DATABASE + USE login_db**（别删，否则 No database selected）。
- 幂等（CREATE IF NOT EXISTS + INSERT ... WHERE NOT EXISTS），种子：13 档案 / 5 委托 / 5 物资 / 4 诡物 等。
- 前端代理 /api→127.0.0.1:8081，与旧模块一致。

### 验证记录（2026-12-14）
- 后端 `mvnw.cmd -o -q -DskipTests compile` 通过；6 模块全部 GET/POST 接口实测 200，业务校验生效。
- 前端 `npm run build` 通过（45 modules）。MySQL 执行 gx_db.sql 无报错、数据齐全。


## 【2026-12-14 视觉重做】当前主题 = 驭诡局内部系统 / 官方档案风

> 上一节的《诡异复苏》6 大主页功能不变；本节是**纯前端视觉二次改造**。
> 基调：低饱和暗调 / 极简冷峻 / 官方档案风，冷静压抑，与鬼域惊悚形成反差。
> 全部无衬线、细线、少图标、慢而克制的动效、无辉光大圆角、无恐怖贴图。

### 关键实现（改主题时务必遵守）
- `styles/global.css`：统一色彩变量（深灰底 #17191c / 冷白字 #d6dce0 / 暗红警示 #8f3540 /
  冷蓝 #5b8496 / 纸褐档案 #26241f / 等级色 D浅绿-C黄-B橙-A深红-S暗血红，全低饱和）。
  body 已是系统无衬线字体。**不要再引入楷体/衬线做全局字体**（仅手写笔记例外）。
- **失真效果机制**：只有 `body.fx-distortion` + `body[data-erosion="high"]` 同时成立才触发，
  9s 缓慢 blur/边缘扭曲（不闪不抖）；低侵蚀完全静止。由 App.vue 的 `provide('syncErosion', (level, enabled)=>{})`
  统一驱动，StatePage 加载/保存设置时调用；level 阈值：>=70=high, >=45=mid, 否则 low。
  App.vue 另有 refreshErosion()：watch 进入任一 SECT_VIEWS 时拉 gxStatus 全局同步侵蚀档位与失真开关，
  使接取/完成委托拉高侵蚀后切页即生效（不只在状态页）。登录/后台视图 watch 会移除 fx-distortion 与
  data-erosion。含 prefers-reduced-motion 降级。
- `styles/gx.css`：共享组件细线/3px 圆角/半透明底板/无光晕；`.gx-fold` 为通用折叠区。
- 各页模板已去 emoji 图标改用文字；`.gx-handwriting`（楷体）仅用于个人线索笔记。
- App.vue 已**删除全屏背景图** `<img src=bg-main.jpg>`，改纯深灰 `.app-bg`（旧图成闲置资源，别误以为还在用）。

### 验证记录
- `npm run build` 通过（44 modules）；浏览器逐页截图确认 7 页渲染正确；
  低侵蚀(18%)实测 data-erosion=low 且未挂 fx-distortion（页面不抖动）。

---

## 【2026-12-18 新增】驾驭诡异系统（驭诡）

> 在既有鬼域破译规则的基础上，新增一条**高风险高回报**路线：破译后可"尝试驾驭"该鬼域的本源诡异。
> 系统 = 驾驭判定 + 驭鬼辅助道具 + 动用力量加速侵蚀 + 相对属性拼图平衡 + 驭诡页。

### 数据与目录
- 新表 `gx_tamed`（sql/gx_db.sql 第 13 节）：ghost_key/name/element/risk_level/ability/passive/taboo/icon/state/use_count/power_level/erosion_rate。
- 新实体 `entity/GxTamed.java` + `mapper/GxTamedMapper.java`（@Mapper）。
- 新目录 `domain/GxTameCatalog.java`：每个鬼域 key 一只可驾驭诡异（含 element/risk/ability/passive/taboo/icon/baseRate）。
  **加新诡异：改这里 + 对应模板 key**；未知 key 回退 generic。属性覆盖 火/影/时/梦/血/雾。
- `gx_supply` 新增分类「驭鬼辅助」：`王小明·精神稳定器`(260)+18%、`鬼当铺·镇魂鬼墨`(340)+25% 并削减失败反噬。
  判定靠 name 含「稳定器」/「鬼墨」，改名须同步 `GxService.tameGhost` 与 `DomainPage.assistBonusOf`。
- `gx_codex` 新增 GX-011~014 诡异档案 + BJ-003 王小明研究笔记。

### 核心逻辑（service/GxService.java）
- `tameGhost(username, domainKey, assistIds)`：成功率 = baseRate + 道具(18/25) + 拼图数*5 - 侵蚀惩罚(≥70:-12,≥45:-6)，**封顶 90**（永远可能失败）。
  成功：写 gx_tamed（state=驾驭中, erosion_rate=极低），并立即侵蚀 +riskWeight/3；失败：反噬 erosion + riskWeight（可被道具减免）。
  **同时驾驭上限 MAX_ACTIVE_TAMED=6**（凑齐三对拼图需 6 只，满则须先封存）；同一只诡异不可重复驾驭。
  riskWeight：D10/C14/B18/A24/S30。
- `exertGhost`（动用力量）：use_count+1、power_level=1+uc/3、**侵蚀增速升档**（极低→低→中→高→极高，永不可逆）、立即侵蚀=2+tamedErosionOfRate。
- `sealGhost` 封存/唤醒；`puzzleOf` 拼图（3 对：火↔影/时↔梦/血↔雾）；`tamedList` 驭诡页数据。
- `balanceOf` 已把 **驾驭中** 的诡异并入统一制衡/侵蚀增速（与诡物同口径），并加拼图加成 restrainTotal=restrain+puzzleDone；
  返回新增 tamedCount/puzzleDone（老字段保留）。
- 副本 `GxDomainService.tame()`（需 deduced 且未 tamed）：成功 outcome=「驾驭成功」+ 半额诡币；失败 outcome=「驾驭失败」；写 state.tamed 并在 compactState 暴露。
  view() 在已破译未驾驭时返回 `tameInfo`（name/element/risk/ability/taboo/baseRate）与 `assists`（仓库驭鬼辅助）。

### 接口 / 前端
- GxController：GET `/api/gx/tamed`、GET `/api/gx/tamed/puzzle`、POST `/api/gx/tamed/seal`、POST `/api/gx/tamed/exert`。
- GxDomainController：POST `/api/gx/domain/tame`（assistIds[]）；api/gx.js 同步封装。
- 新页 `components/TamePage.vue`（导航「驭诡」）：灵异拼图面板 + 驾驭中卡片（动用力量/封存）+ 封存区 + 辅助道具说明 + 动用力量二次确认。
- App.vue 加 view 'tame' 到 SECT_VIEWS；SectNav 加「驭诡」；DomainPage 加「尝试驾驭」按钮+驾驭弹层（勾选道具/成功率预览/失败警告）；结局印章支持 驾驭成功/驾驭失败。
- BasePage 商店分类加「驭鬼辅助」，仓库里该分类显示「驾驭时使用」（不在据点直接使用，副本驾驭时消耗）。

### 验证记录
- 后端 `mvnw compile`、前端 `npm run build`（50 modules）通过；运行中后端 devtools 自动热重启加载。
- 端到端：带 2 道具驾驭成功（34+18+25=77%）、道具扣 0、得 40 诡币；无道具账号走失败路径（结局「驾驭失败」，侵蚀 +14）；exert 后增速 极低→低；火+影拼图点亮 1/3、平衡转稳定；6 只满员后驾驭被拒。
- 注册接口需要验证码：测试账号直接 `INSERT login_db.user`（密码 MD5 e10adc3949ba59abbe56e057f20f883e）；测试后清理干净。

## 【2026-12-18 新增】探索鬼域页面（explore）
用户要求：分三部分——①可探索鬼域（低阶诡异、破规则契约收服、风险低）②中立特殊鬼域·鬼当铺（提出所求→对等价值任务→生死交易、无善意）③禁忌高危鬼域（高风险高回报）。世界观遵循《神秘复苏》：诡异无法消灭，交易只有生死博弈。

### 数据库（sql/gx_db.sql，start.bat 自动施用，均幂等）
- 新表 `gx_realm`（探索鬼域目录）：code/name/zone(explore|pawn|taboo)/risk_level/icon/location/ghost_desc/ghost_count/intro/rule_hint/contract_hint/reward_desc/commission_id/sort/status。种子 10 条：explore 5（R-01~05 关联低阶委托）、pawn 1（R-06 鬼当铺，commission_id=NULL）、taboo 4（R-07~10 关联 S/A 委托）。
- 新表 `gx_pawn_wish`（鬼当铺所求清单）：code/name/category(线索|契机|灵异物品)/value_level(低|中|高|极高)/icon/description/task_title/task_desc/task_risk/coin_cost/erosion_cost/default_erosion/reward/sort。种子 4 条 W-01~04，**价值越高→任务难度越高、定金/侵蚀/违约代价越大**。
- 新表 `gx_pawn_trade`（交易记录）：username/wish_code/wish_name/category/value_level/icon/task_*/coin_cost/erosion_cost/default_erosion/reward/status(待履约|已完成|已违约)/create_time/finish_time。演示：admin 一笔 W-02 待履约单。

### 后端
- 新实体/Mapper：`entity/GxRealm.java`、`GxPawnWish.java`、`GxPawnTrade.java` + 对应 `mapper/Gx*Mapper.java`（@Mapper）。
- 新目录 `domain/GxRealmKeys.java`：`keyForRealm()` 把鬼域映射到副本 domain key（关键词顺序同 GxDomainTemplates.keyForCommission），用于判断"契约收服"状态。
- `GxService` 注入 3 个新 Mapper，新增：`realmsOverview(username)`（按三分区返回 + wishes + trades + ongoingCommissionIds + coins/erosion；attempted/cleared 由委托历史推导，contracted 由已驾驭 tamed 的 ghostKey 推导）；`pawnRequest`（校验诡币定金、同所求不可重复待履约、扣定金、写记录、生成待履约单）；`pawnSettle`（完成=侵蚀+erosion_cost、返还定金×2；违约=侵蚀+default_erosion、定金不退）。复用 addCoin/applyErosion/writeRecord。
- `GxController` 新增接口：GET `/api/gx/realms`；POST `/api/gx/pawn/request`（body username,wishCode）；POST `/api/gx/pawn/settle`（body username,tradeId,complete）。

### 前端
- `api/gx.js` 加 gxRealms/gxPawnRequest/gxPawnSettle。
- 新组件 `components/ExplorePage.vue`：三分区标签切换；可探索/禁忌卡片（规则提示+契约说明+回报+状态徽标+进入按钮）；鬼当铺所求清单→详情弹层（对等任务+代价条款+世界观警告）→我的交易（履约/违约）；禁忌进入二次确认；进入副本复用 inject('enterDomain')，先用 ongoingCommissionIds 判断是否需 gxAcceptCommission 再 gxDomainEnter。
- `App.vue` 加 view 'explore' 与 SECT_VIEWS；`SectNav.vue` 加「探索」入口（置于委托之后）。
- CSS：分区标签/导语/卡片/所求网格/交易列表样式在组件 scoped；额外补 `.gx-risk-特`（鬼当铺风险徽标）于组件内。

### 验证记录
- 后端 `mvnw compile` 通过、前端 `npm run build` 通过（52 modules）；运行中后端 devtools 热重启自动加载。
- SQL 施用幂等无报错：realm=10（5/1/4）、wish=4、trade=1（admin 演示）。
- 端到端（临时账号，已清理）：提出所求生成对等任务（W-01「取墨」D）、重复提出被拒、诡币不足被拒；履约侵蚀+2/返还定金×2/重复结算被拒；违约侵蚀+14/定金不退；进入探索未接取被拦、接取后进副本成功、attempted=true、ongoing 正确。
- 关键约定：新增鬼域=加 `gx_realm` 种子（zone 决定分区，commission_id 关联委托进入副本）；新增所求=加 `gx_pawn_wish` 种子（价值→任务难度/代价正相关）；改状态标记逻辑在 `GxService.realmsOverview`。

## 【2026-12-22】探索与委托分离（探索事件不进委托页）
- 规则：`gx_realm.commission_id` 指向的委托是「探索鬼域」进入副本的载体，**不在委托页展示**。
  `GxService.realmLinkedCommissionIds()` 统一取这些 id；`commissions()` / `riskCounts()` 用 `notIn` 排除，`commissionHistory()` 内存过滤后取 50 条。
- 现状：`gx_commission` 共 20 条，其中 15 条（R-01~05、R-07~16）被探索关联；委托页只剩 5 条（id 2/3/4/7/9）。
- 新增委托若要在委托页出现，**不要**被任何 gx_realm.commission_id 引用；新增探索鬼域必须挂 commission_id（探索页据此自动接取+进副本）。

## 【2026-12-22】委托/探索事件原著化扩充（《神秘复苏》）
用户要求：委托事件与探索可探索鬼域各多加事件，且所有事件都取材自《神秘复苏》（《恐怖复苏》，佛前献花著）原著/同人；旧版非原著事件（写字楼、电梯、站台、回声教室、枯井、走廊门、地铁、长明公寓、电台、殡仪馆）全部替换。

### 事件结构（sql/gx_db.sql，幂等，start.bat 自动施用）
- `gx_commission` 共 26 条，三段：
  1) **委托页事件 8 条**（不关联任何 gx_realm，只在委托页出现）：21 城东网吧·敲门录音(C)、22 大昌市妇幼保健院·夜半婴啼(C)、23 民国古宅·鬼橱交易(B)、24 老城区夜路·鬼喊人(B)、25 凯撒大酒店·十三号房(A)、26 凯撒大酒店·停不下的八音盒(A)、27 荒岭鬼宅·干尸新娘(S)、28 东海·幽灵船(S)。
  2) **探索探查委托 8 条**（标题 `…· 探查`，被下方 explore 鬼域引用，委托页自动隐藏）：29 鬼绳、30 鬼手、31 人偶娃娃、32 鬼镜、33 报纸鬼、34 人头气球、35 哭坟鬼、36 鬼衣。
  3) 原有禁忌探查 10 条（id 11~20，敲门鬼/鬼眼/无头鬼影/鬼差/鬼邮局/鬼画/鬼湖/饿死鬼/鬼公交/半面尸）。
- `gx_realm`：explore 8 条（R-01~R-05 西郊仓库/航班/九栋301/民国旧宅/大京市酒店 + R-17~R-19 中山市人头气球/小春市荒岭哭坟鬼/老城区寿衣铺鬼衣，均带 commission_id）；pawn 1（R-06 鬼当铺）；taboo 10（R-07~R-16）。共 19。
- `gx_codex`（全局 owner IS NULL）：GX-015~GX-030 对应 16 只原著诡异；GW-001 鬼橱 / GW-002 鬼镜（原著灵异物品）；AJ-001 大昌市第七中学·鬼敲门事件 / AJ-002 鬼邮局·送信事件 / AJ-003 大昌市·鬼湖事件（原著案件卷宗）；另有 BJ-001~003 笔记。旧的 GX-001~014、旧 AJ/GW 不原著条目已从 SQL 移除并 DELETE 清理。
- 演示数据同步：`gx_record` 改为「完成首次鬼域收容」；`gx_user_commission` 示例改为 `城东网吧 · 敲门录音`（C/收容成功）；鬼当铺 W-01~04 任务文案改为原著地点。

### 后端（16 个新副本 domain key）
- `GxDomainTemplates`：新增 16 个 Domain（均 6 场景 entrance/normal/danger/normal/relic/exit、3 条 rules、每条 rules 下标至少 1 条线索指向（`Clue.ruleIdx` 覆盖 0..2）+ 若干中性 -1、1 个 relic、1 个 trade）与 `keyForCommission` 16 条关键词（放在 10 个具名厉鬼之前、通用兜底之前）：
  `guisheng`鬼绳、`guishou`鬼手、`renou`人偶娃娃、`guijing`镜中鬼、`baozhi`报纸鬼、`qiqiu`人头气球、`kufen`哭坟鬼、`shouyi`鬼衣、`knockrec`敲门录音、`guiying`鬼婴、`guichu`鬼橱、`kaisa`柴刀鬼、`musicbox`鬼钢琴、`xinniang`干尸新娘、`youling`幽灵船船长、`hanren`鬼喊人。
- `GxRealmKeys.keyForRealm` 同步同样 16 条关键词，**顺序必须与 keyForCommission 一致**（两处改一处漏改会导致探索页「契约收服」标记错位）。
- `GxTameCatalog`：新增 16 只对应可驾驭诡异（key 与 domain key 一一对应），共 37 条（36 具名 + generic 兜底）。
- 新增副本模板务必保证 clue 覆盖全部 rules 下标（GxDomainService 随机 trueOrig 取关键线索）。

### 验证记录
- `mvnw.cmd -o "-Dmaven.test.skip=true" compile` BUILD SUCCESS；SQL 连续施用两次幂等无错。
- 接口实测（username=test，测完已还原 test 数据）：`/api/gx/commissions` 返回 8 条委托页事件；`/api/gx/commission/risk-counts` = {C:2,B:2,A:2,S:2}；`/api/gx/realms` explore 8 / pawn 1 / taboo 10，8 个 explore 均带 commissionId。
- 16 个新事件逐个 accept→enter→evacuate：domainKey 全部匹配预期、ghostName 正确、6 场景/3 规则选项、trueOrig 随机正常。
- 完整链路（鬼绳 R-01）：搜证 7 条线索（仅 c3a keyClue=1 指向真规则）→ deduce 正确 → contain「收容成功」→ 得诡物「金箔绳结」入仓库、explore cleared=true。
- 已知小坑：`gx_user_commission` 唯一键 `uk_gx_uc_active` 对 (username, commission_id, outcome) 生效，同一委托重复撤离会撞 `撤离` 记录的唯一键（测试重复进入时出现，属既有约束）。

## 【2026-12-22】探索页按参考页风格改版（探索鬼域 · 灵异档案）
用户参考 `4mrxa82cnxu3t.doubao.link/app/app_17m7cyq8bqr`（「探索鬼域·神秘复苏灵异档案」），要求先按它的视觉风格改探索页。

### 数据层：`gx_realm` 新增 5 列（沿用已有幂等加列套路）
- `sql/gx_db.sql`：`CREATE TABLE gx_realm` 内新增
  `alias VARCHAR(64)` 别名/俗称、`category VARCHAR(48)` 类别（如「民俗类 · 废弃纺织仓库」）、`survival_rate VARCHAR(16)` 已登记生还率、`rewards VARCHAR(400)` 高额回报（`|` 分隔）、`danger INT` 危险度 0-100。
- 建表后 5 段 `SET @gx_rm_a..e := (SELECT COUNT(*) FROM information_schema.COLUMNS …)` + `PREPARE gx_rm_stmt … EXECUTE … DEALLOCATE` 幂等 ALTER（列已存在则 `SELECT 1`）。
- 文件末尾（R-16 `commission_id` 之后）追加「鬼域档案补充字段」幂等 UPDATE：explore 8 条只设 alias/category/danger（如 R-01 绳垛索命/民俗类 · 废弃纺织仓库/32）；pawn R-06 长明巷柜台/中立类 · 两界之间/60；taboo R-07~R-16 另设 survival_rate（0.1%~3.5%）与 rewards（3 条 `|` 分隔）。
- `GxRealm.java` 加 `alias/category/survivalRate/rewards/danger`（`@Data`）；`GxService.realmToMap()` 追加 `alias / category / survivalRate / rewards / danger`（`commissionId` 原本就有）。改完需 `mvnw.cmd -o "-Dmaven.test.skip=true" compile`。

### 前端：`login-vue/src/components/ExplorePage.vue` 整文件重写（参考页风格）
- 不再沿用 `gx-page`/`global.css` 的冷灰档案风，页面自带 scoped 变量：`--ex-bg:#050505`、`--ex-paper:#e9e4d8`、`--ex-red:#a8171b`、`--ex-red-b:#ff4136`、`--ex-green:#72ffb6`、`--ex-gold:#d6b06a`；字体 `--ex-serif(Noto Serif SC…)`、`--ex-display(ZCOOL XiaoWei)`、`--ex-brush(Ma Shan Zheng→STKaiti/KaiTi 回退)`、`--ex-latin(Cinzel)`（未引外链字体，靠系统回退）。
- 根 `.explore-page` 用 `width:100vw; margin-left:calc(50% - 50vw); overflow-x:clip` 破出 `App.vue` 的 `wrap.is-home` 1280px；**100vw 含纵向滚动条宽度（约 15px）会多出 8px 横向可滚动**，故补 `:global(html:has(.explore-page)), :global(body:has(.explore-page)) { overflow-x: hidden; }`（不污染其他页）。
- 质感层：`.ex-progress`（`scaleX(progress)` 滚动进度，z-index 46）、`.ex-grain`（feTurbulence 噪点 7% overlay + `grainShift`）、`.ex-vignette` 暗角、`.ex-ash` 16 颗飘灰（`ashUp`）；`.ex-mask` 弹层 z-index 60。
- 三分区由 `activeZone` ref 切换（`goZone()` 切换后滚到 `.ex-sec`）：`explore` 可探索鬼域 / `pawn` 鬼当铺 / `taboo` 禁忌高危鬼域；HERO 有三条 IRON LAW、三个 `.portal`（`zones` 常量，`data-acc=grey|green|red`）、诡币/侵蚀钱包直接读 `data.coins` / `data.erosion`。
- 壹 `s-explore`：`giant-num 01` + `sec-head` + `.chips` + `.stats` 四格（`pad()`、`totalGhosts()` 解析 `ghostCount` 的 ×N、`riskRange()`、综合风险）；`.domains` 三列 `.domain` 卡（`GH-01`、`.badge` 由 `gradeCls(riskLevel)` → c/b/a/s/d/t、`h3` 用 `clamp(18px,1.5vw,21px)+text-wrap:balance` 保证 8 个标题 1440 下均单行、`.alias` 用新字段、`.stamp 已收服`）。
- 贰 `s-pawn`：`pawn-lore` + `.pawn-rules`（`principles` 四条）→ `.counter`（角框、`lantern-dot`）两栏：左 `.ptabs`（`wishTabs` 线索/契机/灵异物品）+ `.opt` 卡；右 `.paper`「典当契」（`paper-rows` 十行 `.prow`，`diff-bars` 5 格用 `riskBars()`，`stemLabel()` 丁/丙/乙/甲/绝等，`seal-tier` 印，`btn-sign` → `gxPawnRequest`，`btn-reset` 清空）；下方 `.signed-wrap` 账簿（`signed-row`，待履约可「完成履约/违约」→ `gxPawnSettle`）。`wishTab` 默认「线索」并在 `load()` 里校正到存在的类别。
- 叁 `s-taboo`：红标题 + `.chips (.hot)` + `.warn-strip`（斜纹警示带）+ `.forbids` 单列横卡 `.forbid`（grid 290/1fr/230）：左 `forbid-code/forbid-name(ghostShort 取【】内)/forbid-rating/forbid-event + forbid-alias`（事件名、别名、类别各占一行，避免「｜」行末断行）；中 `forbid-desc` + `.rewards`（`tabooRewards()` 拆 `|`，回退 `rewardDesc`）；右 `surv` + `danger-bars`（10 格 `n <= Math.round(danger/10)`）+ `btn-forbid`（→ `askEnterTaboo` 弹确认）；末尾 `s03-outro` + `seal-feng 封`。
- 弹层：`.ex-mask > .ex-modal.dm` 鬼域档案（`ruleHint/contractHint/rewardDesc/ghostCount`，生还率+危险度）；`.ex-modal.modal-forbid` 禁忌确认（杀人规则/高额回报/警告，`btn-hold` 仍然进入 → `confirmTaboo()`）。
- 业务逻辑全保留：`doEnter` 未接取先 `gxAcceptCommission` → `gxDomainEnter` → `inject('enterDomain')`；`settle()` 调 `gxPawnSettle`。`SectNav` 仍嵌在 `.ex-topnav`，用 `:deep(.navbar/.nav-title/.nav-links li.active/::after)` 调成宣纸色+红下划线。
- 响应式：≤1080 `.forbid` 单列、`forbid-right` 横排；≤960 `.domains` 两列、`.portals` 单列、`.pawn-lore/.counter-body` 单列；≤640 卡片单列、`.stats` 两列、典当契缩小、`btn-sign` 满宽、`.forbid-right` 改为 `justify-content:flex-start`；`prefers-reduced-motion` 关动效。

### 验证方式（本机无 agent-browser，可复用）
- 用系统 Chrome `C:\Program Files (x86)\Google\Chrome\Application\chrome.exe --headless=new --remote-debugging-port=9333 --user-data-dir=<tmp>` + Node22 内置 `WebSocket` 直连 CDP（`/json/list` → `Runtime.evaluate` 填登录表单 `test/123456` 点提交 → 点 `.nav-links li` 文本「探索」→ `Page.captureScreenshot`），**Chrome 必须与脚本在同一次 shell 调用里启动**（工具退出会连带杀掉后台进程）。
- 实测 1440/900/390 三档：控制台无异常；`scrollX` 强制横滚保持 0、`docW == clientW`；8 个探索卡标题均 1 行；鬼当铺空态/典当契/账簿、禁忌横卡、两个弹层、手机端契约与禁忌卡均正常。
- 数据层核对：`GET /api/gx/realms?username=test` 的 `data.explore/pawn/taboo` 均带 `alias/category/danger`，taboo 另带 `survivalRate/rewards`；wishes 4 条（灵异物品 2、线索 1、契机 1），trades 0，coins 500，erosion 9。
- `npm run build` 通过：`dist/index.html 366.61 kB`（singlefile）。
