-- ============================================================
-- 诡异复苏 · 业务库（幂等脚本，可反复执行，不破坏用户数据）
-- 前缀 gx_ = 诡异 / 收容局业务表
-- 由 start.bat 启动时自动执行（utf8mb4）
-- ============================================================

-- 选库（start.bat 里本脚本在 ensure_db.sql 之后执行，此处再兜底一次）
CREATE DATABASE IF NOT EXISTS `login_db`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE `login_db`;

-- ------------------------------------------------------------
-- 1. 档案总表：诡异图鉴 / 诡物 / 案件卷宗 / 线索笔记（搜索页 + 档案页共用）
--    category: 诡异 / 诡物 / 案件 / 笔记
--    risk_level: D / C / B / A / S
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_codex` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  `code`        VARCHAR(32)  NOT NULL                COMMENT '档案代号，如 GX-013',
  `title`       VARCHAR(100) NOT NULL                COMMENT '名称/标题',
  `category`    VARCHAR(16)  NOT NULL DEFAULT '诡异' COMMENT '分类：诡异/诡物/案件/笔记',
  `risk_level`  VARCHAR(4)   NOT NULL DEFAULT 'D'    COMMENT '危险等级 D/C/B/A/S',
  `icon`        VARCHAR(16)  DEFAULT '👁️'            COMMENT '图标(emoji)',
  `summary`     VARCHAR(300) DEFAULT ''              COMMENT '一句话简介',
  `content`     TEXT                                 COMMENT '详细内容/杀人规则/背景',
  `tags`        VARCHAR(200) DEFAULT ''              COMMENT '标签，逗号分隔',
  `starred`     TINYINT      NOT NULL DEFAULT 0      COMMENT '是否重点 0/1',
  `archived`    TINYINT      NOT NULL DEFAULT 0      COMMENT '是否归档 0/1',
  `owner`       VARCHAR(50)  DEFAULT NULL            COMMENT '归属用户（个人笔记），NULL=全局',
  `view_count`  BIGINT       NOT NULL DEFAULT 0      COMMENT '浏览量',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_gx_codex_code` (`code`),
  KEY `idx_gx_codex_cat` (`category`),
  KEY `idx_gx_codex_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-档案总表';

-- ------------------------------------------------------------
-- 2. 委托任务（任务页可接取列表）
--    status: 1 可接 / 0 下架
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_commission` (
  `id`           BIGINT       NOT NULL AUTO_INCREMENT,
  `title`        VARCHAR(120) NOT NULL COMMENT '委托名称',
  `location`     VARCHAR(120) NOT NULL COMMENT '事发地点',
  `risk_level`   VARCHAR(4)   NOT NULL DEFAULT 'D' COMMENT '危险等级 D/C/B/A/S',
  `briefing`     VARCHAR(500) DEFAULT '' COMMENT '简短简报',
  `erosion_risk` VARCHAR(60)  DEFAULT '低' COMMENT '预估侵蚀风险：极低/低/中/高/极高',
  `risk_notes`   VARCHAR(500) DEFAULT '' COMMENT '风险备注',
  `reward_coins` INT          NOT NULL DEFAULT 100 COMMENT '完成后报酬诡币',
  `dossier`      TEXT                   COMMENT '查看卷宗-详细背景',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '1 可接 / 0 下架',
  `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_com_risk` (`risk_level`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-委托任务';

-- ------------------------------------------------------------
-- 3. 我的委托记录（任务页历史，标注结局）
--    outcome: 进行中 / 收容成功 / 撤离 / 沦陷
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_user_commission` (
  `id`            BIGINT      NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(50) NOT NULL,
  `commission_id` BIGINT      NOT NULL,
  `title`         VARCHAR(120) NOT NULL,
  `location`      VARCHAR(120) DEFAULT '',
  `risk_level`    VARCHAR(4)   DEFAULT 'D',
  `outcome`       VARCHAR(16)  NOT NULL DEFAULT '进行中' COMMENT '结局：进行中/收容成功/撤离/沦陷',
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finish_time`   DATETIME     DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gx_uc_user` (`username`),
  UNIQUE KEY `uk_gx_uc_active` (`username`, `commission_id`, `outcome`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-我的委托记录';

-- ------------------------------------------------------------
-- 4. 持有诡物（诡物页：驾驭中/封存/仓库）
--    state: 驾驭 / 封存 / 仓库
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_relic` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT,
  `username`    VARCHAR(50)  NOT NULL,
  `name`        VARCHAR(100) NOT NULL COMMENT '诡物名称',
  `ability`     VARCHAR(200) DEFAULT '' COMMENT '能力',
  `erosion_rate` VARCHAR(40) DEFAULT '低' COMMENT '侵蚀增速：极低/低/中/高/极高',
  `balance`     VARCHAR(40)  DEFAULT '稳定' COMMENT '灵异平衡状态：稳定/波动/临界/失控',
  `rules`       TEXT                   COMMENT '诡物规则详情（使用代价）',
  `icon`        VARCHAR(16)  DEFAULT '🕯️',
  `state`       VARCHAR(16)  NOT NULL DEFAULT '仓库' COMMENT '驾驭/封存/仓库',
  `conflict`    TINYINT      NOT NULL DEFAULT 0 COMMENT '是否与其他驾驭诡物冲突 0/1',
  `element`     VARCHAR(16)  NOT NULL DEFAULT '' COMMENT '灵异属性：影/时/火/血/雾/梦 (用于多诡制衡)',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_relic_user` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-持有诡物';

-- 兼容老库：幂等补列 element（MySQL 不支持 ADD COLUMN IF NOT EXISTS，用动态 SQL 判断）
SET @gx_exist := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_relic' AND COLUMN_NAME='element');
SET @gx_sql := IF(@gx_exist=0,
  'ALTER TABLE `gx_relic` ADD COLUMN `element` VARCHAR(16) NOT NULL DEFAULT '''' COMMENT ''灵异属性''',
  'SELECT 1');
PREPARE gx_stmt FROM @gx_sql; EXECUTE gx_stmt; DEALLOCATE PREPARE gx_stmt;

-- 幂等补充已有诡物的属性
UPDATE `gx_relic` SET `element`='影' WHERE `name`='噬影烛台' AND (`element`='' OR `element` IS NULL);
UPDATE `gx_relic` SET `element`='时' WHERE `name`='倒走的怀表' AND (`element`='' OR `element` IS NULL);
UPDATE `gx_relic` SET `element`='血' WHERE `name`='人皮灯笼' AND (`element`='' OR `element` IS NULL);

-- ------------------------------------------------------------
-- 5. 物资目录（据点页商店货品，全局种子）
--    category: 压制药剂 / 封印胶带 / 信号屏蔽器 / 意识锚点耗材
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_supply` (
  `id`       BIGINT       NOT NULL AUTO_INCREMENT,
  `name`     VARCHAR(100) NOT NULL,
  `category` VARCHAR(24)  NOT NULL,
  `price`    INT          NOT NULL DEFAULT 10 COMMENT '单价(诡币)',
  `effect`   VARCHAR(200) DEFAULT '' COMMENT '效果说明',
  `icon`     VARCHAR(16)  DEFAULT '💊',
  `stock`    INT          NOT NULL DEFAULT 99,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_gx_supply_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-物资目录';

-- ------------------------------------------------------------
-- 6. 我的仓库物资（据点页）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_inventory` (
  `id`        BIGINT      NOT NULL AUTO_INCREMENT,
  `username`  VARCHAR(50) NOT NULL,
  `supply_id` BIGINT      NOT NULL,
  `name`      VARCHAR(100) NOT NULL,
  `category`  VARCHAR(24)  NOT NULL,
  `icon`      VARCHAR(16)  DEFAULT '💊',
  `quantity`  INT          NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_gx_inv` (`username`, `supply_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-我的仓库物资';

-- ------------------------------------------------------------
-- 7. 据点布置（据点页：预警装置 / 隔离屏障）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_facility` (
  `id`          BIGINT      NOT NULL AUTO_INCREMENT,
  `username`    VARCHAR(50) NOT NULL,
  `name`        VARCHAR(100) NOT NULL,
  `icon`        VARCHAR(16)  DEFAULT '📡',
  `effect`      VARCHAR(200) DEFAULT '' COMMENT '效果',
  `reduce_value` INT         NOT NULL DEFAULT 5 COMMENT '降低污染风险百分点',
  `installed`   TINYINT      NOT NULL DEFAULT 0 COMMENT '是否已安装 0/1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_gx_fac` (`username`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-据点布置';

-- ------------------------------------------------------------
-- 8. 个人状态（状态页：侵蚀/身体/锚点/备注/设置/货币）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_status` (
  `username`    VARCHAR(50)  NOT NULL,
  `erosion`     INT          NOT NULL DEFAULT 12 COMMENT '侵蚀进度 0-100',
  `body_state`  VARCHAR(40)  NOT NULL DEFAULT '清醒' COMMENT '身体状态',
  `anchors`     INT          NOT NULL DEFAULT 3 COMMENT '意识锚点剩余',
  `coins`       INT          NOT NULL DEFAULT 500 COMMENT '诡币余额',
  `note`        VARCHAR(500) DEFAULT '' COMMENT '个人备注',
  `sound`       TINYINT      NOT NULL DEFAULT 1 COMMENT '设置-音效 0/1',
  `distortion`  TINYINT      NOT NULL DEFAULT 1 COMMENT '设置-画面失真 0/1',
  `last_rest_time` DATETIME  DEFAULT NULL COMMENT '上次有效据点休息时间',
  `world_level` INT          NOT NULL DEFAULT 1 COMMENT '全域污染等级：收容失败永久提高，世界难度递增',
  `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-个人状态';

-- 兼容老库：幂等补列 world_level
SET @gx_exist2 := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_status' AND COLUMN_NAME='world_level');
SET @gx_sql2 := IF(@gx_exist2=0,
  'ALTER TABLE `gx_status` ADD COLUMN `world_level` INT NOT NULL DEFAULT 1 COMMENT ''全域污染等级''',
  'SELECT 1');
PREPARE gx_stmt2 FROM @gx_sql2; EXECUTE gx_stmt2; DEALLOCATE PREPARE gx_stmt2;

-- 兼容老库：幂等补列 last_rest_time
SET @gx_exist_rest := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_status' AND COLUMN_NAME='last_rest_time');
SET @gx_sql_rest := IF(@gx_exist_rest=0,
  'ALTER TABLE `gx_status` ADD COLUMN `last_rest_time` DATETIME DEFAULT NULL COMMENT ''上次有效据点休息时间''',
  'SELECT 1');
PREPARE gx_stmt_rest FROM @gx_sql_rest; EXECUTE gx_stmt_rest; DEALLOCATE PREPARE gx_stmt_rest;

-- ------------------------------------------------------------
-- 9. 个人历程 / 行动统计 / 鬼化危机记录（状态页）
--    type: 历程 / 行动 / 危机
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_record` (
  `id`          BIGINT      NOT NULL AUTO_INCREMENT,
  `username`    VARCHAR(50) NOT NULL,
  `type`        VARCHAR(16) NOT NULL DEFAULT '历程' COMMENT '历程/行动/危机',
  `title`       VARCHAR(120) NOT NULL,
  `detail`      VARCHAR(500) DEFAULT '',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_rec_user_type` (`username`, `type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-个人记录';

-- ------------------------------------------------------------
-- 10. 搜索历史（搜索页，可清除）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_search_history` (
  `id`           BIGINT      NOT NULL AUTO_INCREMENT,
  `username`     VARCHAR(50) NOT NULL,
  `keyword`      VARCHAR(100) NOT NULL,
  `category`     VARCHAR(16)  DEFAULT '',
  `result_count` INT          NOT NULL DEFAULT 0,
  `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_sh_user` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-搜索历史';

-- ------------------------------------------------------------
-- 11. 副本实例（进入鬼域的一次探索）
--     status: 进行中 / 安全撤离 / 收容成功 / 收容失败 / 全域沦陷
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_instance` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(50)  NOT NULL,
  `commission_id` BIGINT       NOT NULL,
  `title`         VARCHAR(120) NOT NULL COMMENT '鬼域名称',
  `location`      VARCHAR(120) DEFAULT '' COMMENT '事发地点',
  `risk_level`    VARCHAR(4)   DEFAULT 'D',
  `domain_key`    VARCHAR(40)  NOT NULL DEFAULT 'generic' COMMENT '场景模板 key',
  `status`        VARCHAR(16)  NOT NULL DEFAULT '进行中',
  `scene_state`   TEXT         COMMENT '场景探索状态 JSON（节点/线索/推理进度）',
  `true_rule`     VARCHAR(200) DEFAULT '' COMMENT '本局真实杀人规则（结算后揭示）',
  `domain_level`  INT          NOT NULL DEFAULT 1 COMMENT '鬼域扩张等级 1-5',
  `timer`         INT          NOT NULL DEFAULT 0 COMMENT '已消耗时间/行动回合',
  `erosion_gain`  INT          NOT NULL DEFAULT 0 COMMENT '本局侵蚀增量',
  `outcome_note`  VARCHAR(300) DEFAULT '' COMMENT '结局说明',
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finish_time`   DATETIME     DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gx_ins_user` (`username`),
  KEY `idx_gx_ins_status` (`username`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-副本实例';

-- ------------------------------------------------------------
-- 12. 副本线索（玩家在副本中收集的纸条/录音/痕迹）
--     kind: 纸条 / 录音 / 痕迹 / 物件
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_clue` (
  `id`          BIGINT       NOT NULL AUTO_INCREMENT,
  `username`    VARCHAR(50)  NOT NULL,
  `instance_id` BIGINT       NOT NULL,
  `code`        VARCHAR(40)  NOT NULL COMMENT '场景内线索编号',
  `kind`        VARCHAR(16)  NOT NULL DEFAULT '纸条' COMMENT '线索类型',
  `title`       VARCHAR(120) DEFAULT '',
  `content`     TEXT,
  `key_clue`    TINYINT      NOT NULL DEFAULT 0 COMMENT '是否指向真实规则的关键线索',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_clue_ins` (`instance_id`),
  UNIQUE KEY `uk_gx_clue` (`instance_id`, `code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-副本线索';


-- ============================================================
-- 种子数据（判重插入，可反复执行）
-- ============================================================

-- ---------- 档案总表：诡异图鉴 ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-001','午夜电梯','诡异','B','🛗','只在凌晨 3:33 停靠负一层的电梯。','规则：登上电梯后，若提示音响起三次，请勿回头。若你在镜中看见多出的人影，按住开门键直到它离开。负一层不存在任何楼层标识，切勿走出。','电梯,镜像,凌晨',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-002','红衣站台','诡异','A','🚉','末班车总是多停一站，站台上站满不说话的红衣人。','规则：不要与红衣人对视。若有人问你"几点了"，把手表的指针拨慢三分钟再回答。听到广播念你的名字时，立即蹲下数到十。','站台,末班车,红衣',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-002');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-003','走廊尽头的门','诡异','C','🚪','每层楼的走廊尽头都会多出一扇门，编号是房间号的两倍。','规则：不要尝试打开与自己房间号对应的那扇门。若门自己开了，说明里面"东西"已经出来了，立刻远离并报告收容局。','走廊,门,编号',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-003');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-004','回声教室','诡异','D','🏫','空教室里传来齐声朗读，但桌椅上空无一人。','规则：进入后不看讲台。若朗读声叫到你的名字，用手指堵住耳朵，直到声音消失。切勿回应。','教室,回声,朗读',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-004');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-005','井底来客','诡异','S','🕳️','枯井深处传来叫他名字的声音，井水却在一个月内上涨了十米。','规则：绝不可向井内张望超过三秒。任何应答都会被视为"邀约"。收容等级 S，非 S 级调查员禁止接近。','井,邀约,高危',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-005');

-- ---------- 档案总表：诡物（图鉴里的诡物介绍，与自身持有诡物区分） ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GW-001','噬影烛台','诡物','B','🕯️','点燃后能吞噬阴影里的东西，但火焰会记住你的体温。','能力：短时驱散低阶诡异。代价：每使用一次，体温下降 0.2℃，连续使用会导致"冷感症"。封存时须置于密闭金属盒。','烛台,驱散,代价',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GW-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GW-002','倒走的怀表','诡物','A','⏱️','指针倒走，能回溯三分钟内的记忆，但会抹去一段真实经历作为交换。','能力：回溯时间窗口 3 分钟。代价：随机遗忘一段个人记忆。禁止连续使用两次以上。','怀表,回溯,记忆',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GW-002');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GW-003','人皮灯笼','诡物','S','🏮','用未知材质糊成的灯笼，照亮的地方会"看见"本不存在的东西。','能力：显形高阶诡异。代价：持有者会逐渐分不清自己与灯笼的"皮肤"。S 级封存，需意识锚点稳定。','灯笼,显形,高危',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GW-003');

-- ---------- 档案总表：案件卷宗 ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'AJ-001','第七中学失踪案','案件','A','📁','三个月内七名学生失踪，监控显示他们自己走进了不存在的第八间教室。','背景：首次报警来自学生家长。现场遗留七双整齐摆放的鞋。初步判定与"回声教室"关联。结论：区域封锁，诡异等级 A。','失踪,学校,封锁',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='AJ-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'AJ-002','长明公寓 404','案件','B','🏚️','租客反映 404 房的灯从未熄灭，搬走的人都说"它还在看着我"。','背景：物业拒绝进入 404。三次调查均记录到同一句低语"你回来啦"。判定：低位侵蚀型诡异附着，已在封印中。','公寓,附着,封印',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='AJ-002');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'AJ-003','地铁 13 号线','案件','S','🚇','整条线路在无乘客时段自行运行，站台监控拍到车厢里坐满"人"。','背景：调度中心无法联系司机。沿线六个站同时报告。收容局已列为最高优先级，禁止一切民间接近。','地铁,群体,最高优先级',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='AJ-003');

-- ---------- 档案总表：线索笔记（全局示范笔记） ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'BJ-001','关于"规则"的共性','笔记','D','📝','所有高危诡异都遵守某种可被识别的规则，破译规则是活下来的关键。','笔记：规则通常隐藏在重复性行为里——固定的时间、固定的动作、固定的禁忌。记录越多，破译越快。下次进入副本要带好速记本。','规则,破译,经验',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='BJ-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'BJ-002','侵蚀初期自查清单','笔记','D','📝','如何判断自己是否已被侵蚀：照镜子时先看影子。','笔记：① 影子是否比身体先动；② 对疼痛的反应是否延迟；③ 是否开始听见不存在的呼吸声。出现两项以上，立即返回据点压制。','侵蚀,自查,影子',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='BJ-002');

-- ---------- 委托任务 ----------
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '深夜写字楼 · 异常回声','城西金融大厦 17 层','D','保洁称夜间空楼层传来打字声，需确认是否存在低位诡异。','低','避开 23:00 后的电梯，随身带封印胶带。',80,'写字楼监控显示，17 层在凌晨亮灯但无人打卡。三层楼梯间发现一地打印纸，每张都写着同一句话："他还在打字"。初步判定为执念型低位诡异，建议双人侦查。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='深夜写字楼 · 异常回声');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '午夜电梯 · 负一层调查','老城区锦绣公寓','B','调查 3:33 停靠负一层的电梯，寻找失踪住户线索。','中','切勿在镜中回头；携带噬影烛台。',220,'该公寓电梯加装监控后， footage 显示在 3:33 电梯门在无人的情况下打开，随后 closed。两名住户在进入电梯后再未出现。与档案 GX-001 强关联。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='午夜电梯 · 负一层调查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '红衣站台 · 末班车','南郊废弃火车站','A','在末班车时段观察红衣人规律，评估封锁必要性。','高','禁止对视；备好信号屏蔽器。',480,'末班车时刻表上没有这趟车，但每月农历十五必定出现。曾有一名调查员应答了红衣人的问话，三日后在自家镜中发现自己的倒影穿着红衣。档案 GX-002。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='红衣站台 · 末班车');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '枯井低语 · 高危收容','北郊荒村古井','S','井底持续传来呼唤声，需 S 级调查员执行封印。','极高','需 3 枚以上意识锚点；至少两人同行。',1200,'水位异常上涨，声波分析显示呼唤声与失踪者声纹高度吻合。此前一支三人小队进入后仅一人撤离，精神状态不稳定，反复念叨"下面很暖和"。档案 GX-005，最高优先级。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='枯井低语 · 高危收容');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '回声教室 · 笔录收集','第七中学旧教学楼','C','夜间进入空教室，记录诡异朗读的规则细节。','中','听到名字勿回应；堵耳计数。',150,'教学楼三层东侧教室，每晚 21:00 准时响起齐读声。录音设备拾取到的内容为一本不存在的教材。与案件 AJ-001 关联，需补充规则笔记。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='回声教室 · 笔录收集');

-- ---------- 物资目录 ----------
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '基础压制药剂','压制药剂',30,'服用后压制侵蚀进度 5 点，短暂清醒。','💊'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='基础压制药剂');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '强效压制药剂','压制药剂',80,'压制侵蚀进度 12 点，持续效果更长。','💉'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='强效压制药剂');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '封印胶带','封印胶带',45,'临时封印低阶诡物与异常物品。','🩹'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='封印胶带');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '信号屏蔽器','信号屏蔽器',120,'屏蔽诡异的声波与感应指引，副本必备。','📡'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='信号屏蔽器');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '意识锚点耗材','意识锚点耗材',200,'稳定精神，可补充 1 枚意识锚点。','⚓'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='意识锚点耗材');


-- ============================================================
-- 初始化演示玩家（admin / test）的私有数据（幂等）
-- ============================================================

-- 状态
INSERT INTO `gx_status` (`username`,`erosion`,`body_state`,`anchors`,`coins`,`note`)
SELECT 'admin',18,'轻度侵蚀',3,880,'记住：规则比勇气更重要。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_status` WHERE `username`='admin');
INSERT INTO `gx_status` (`username`,`erosion`,`body_state`,`anchors`,`coins`,`note`)
SELECT 'test',9,'清醒',3,500,'新来的调查员，先从低级副本做起。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_status` WHERE `username`='test');

-- 持有诡物
INSERT INTO `gx_relic` (`username`,`name`,`ability`,`erosion_rate`,`balance`,`rules`,`icon`,`state`)
SELECT 'admin','噬影烛台','驱散低阶诡异','低','稳定','每用一次体温下降 0.2℃，不可连续使用超过两次。','🕯️','驾驭'
WHERE NOT EXISTS (SELECT 1 FROM `gx_relic` WHERE `username`='admin' AND `name`='噬影烛台');
INSERT INTO `gx_relic` (`username`,`name`,`ability`,`erosion_rate`,`balance`,`rules`,`icon`,`state`)
SELECT 'admin','倒走的怀表','回溯三分钟记忆','高','波动','随机遗忘一段真实记忆，禁止连续使用。','⏱️','仓库'
WHERE NOT EXISTS (SELECT 1 FROM `gx_relic` WHERE `username`='admin' AND `name`='倒走的怀表');
INSERT INTO `gx_relic` (`username`,`name`,`ability`,`erosion_rate`,`balance`,`rules`,`icon`,`state`)
SELECT 'admin','人皮灯笼','显形高阶诡异','极高','临界','持有者会逐渐混淆自我与灯笼，需锚点稳定。','🏮','封存'
WHERE NOT EXISTS (SELECT 1 FROM `gx_relic` WHERE `username`='admin' AND `name`='人皮灯笼');
INSERT INTO `gx_relic` (`username`,`name`,`ability`,`erosion_rate`,`balance`,`rules`,`icon`,`state`)
SELECT 'test','噬影烛台','驱散低阶诡异','低','稳定','每用一次体温下降 0.2℃，不可连续使用超过两次。','🕯️','驾驭'
WHERE NOT EXISTS (SELECT 1 FROM `gx_relic` WHERE `username`='test' AND `name`='噬影烛台');

-- 据点布置
INSERT INTO `gx_facility` (`username`,`name`,`icon`,`effect`,`reduce_value`,`installed`)
SELECT 'admin','预警装置','📡','诡异接近时自动警报，争取撤离时间',8,1
WHERE NOT EXISTS (SELECT 1 FROM `gx_facility` WHERE `username`='admin' AND `name`='预警装置');
INSERT INTO `gx_facility` (`username`,`name`,`icon`,`effect`,`reduce_value`,`installed`)
SELECT 'admin','隔离屏障','🛡️','物理隔绝低阶诡异，降低污染',12,1
WHERE NOT EXISTS (SELECT 1 FROM `gx_facility` WHERE `username`='admin' AND `name`='隔离屏障');
INSERT INTO `gx_facility` (`username`,`name`,`icon`,`effect`,`reduce_value`,`installed`)
SELECT 'test','预警装置','📡','诡异接近时自动警报，争取撤离时间',8,1
WHERE NOT EXISTS (SELECT 1 FROM `gx_facility` WHERE `username`='test' AND `name`='预警装置');
INSERT INTO `gx_facility` (`username`,`name`,`icon`,`effect`,`reduce_value`,`installed`)
SELECT 'test','隔离屏障','🛡️','物理隔绝低阶诡异，降低污染',12,0
WHERE NOT EXISTS (SELECT 1 FROM `gx_facility` WHERE `username`='test' AND `name`='隔离屏障');

-- 仓库物资
INSERT INTO `gx_inventory` (`username`,`supply_id`,`name`,`category`,`icon`,`quantity`)
SELECT 'admin',(SELECT `id` FROM `gx_supply` WHERE `name`='基础压制药剂'),'基础压制药剂','压制药剂','💊',3
WHERE NOT EXISTS (SELECT 1 FROM `gx_inventory` WHERE `username`='admin' AND `name`='基础压制药剂');
INSERT INTO `gx_inventory` (`username`,`supply_id`,`name`,`category`,`icon`,`quantity`)
SELECT 'admin',(SELECT `id` FROM `gx_supply` WHERE `name`='封印胶带'),'封印胶带','封印胶带','🩹',2
WHERE NOT EXISTS (SELECT 1 FROM `gx_inventory` WHERE `username`='admin' AND `name`='封印胶带');

-- 个人记录（历程 / 行动 / 危机）
INSERT INTO `gx_record` (`username`,`type`,`title`,`detail`)
SELECT 'admin','历程','加入收容局','正式成为三级调查员，第一次领取委托。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_record` WHERE `username`='admin' AND `title`='加入收容局');
INSERT INTO `gx_record` (`username`,`type`,`title`,`detail`)
SELECT 'admin','历程','破译午夜电梯规则','成功识别镜像禁忌，全员撤离。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_record` WHERE `username`='admin' AND `title`='破译午夜电梯规则');
INSERT INTO `gx_record` (`username`,`type`,`title`,`detail`)
SELECT 'admin','危机','第一次鬼化预警','侵蚀度一度冲到 47%，靠两枚锚点稳住。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_record` WHERE `username`='admin' AND `title`='第一次鬼化预警');

-- 一条示范委托记录（历史）
INSERT INTO `gx_user_commission` (`username`,`commission_id`,`title`,`location`,`risk_level`,`outcome`)
SELECT 'admin',(SELECT `id` FROM `gx_commission` WHERE `title`='深夜写字楼 · 异常回声'),'深夜写字楼 · 异常回声','城西金融大厦 17 层','D','收容成功'
WHERE NOT EXISTS (SELECT 1 FROM `gx_user_commission` WHERE `username`='admin' AND `title`='深夜写字楼 · 异常回声' AND `outcome`='收容成功');
