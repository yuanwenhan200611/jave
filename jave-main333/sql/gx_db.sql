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

-- ------------------------------------------------------------
-- 13. 已驾驭诡异（驭诡页：驾驭中/封存）
--     与 gx_relic(诡物) 区分：诡异是"活"的鬼，驾驭风险极高，
--     可通过相对属性凑齐拼图、使用力量会持续加速侵蚀。
--     state: 驾驭中 / 封存
--     erosion_rate: 极低/低/中/高/极高（随力量使用次数升级）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_tamed` (
  `id`           BIGINT      NOT NULL AUTO_INCREMENT,
  `username`     VARCHAR(50) NOT NULL COMMENT '调查员',
  `ghost_key`    VARCHAR(40) NOT NULL DEFAULT '' COMMENT '来源鬼域 key',
  `name`         VARCHAR(100) NOT NULL COMMENT '诡异名',
  `element`      VARCHAR(16) NOT NULL DEFAULT '' COMMENT '属性：火/影/时/梦/血/雾',
  `risk_level`   VARCHAR(4)  DEFAULT 'D' COMMENT '危险等级',
  `ability`      VARCHAR(300) DEFAULT '' COMMENT '主动能力',
  `passive`      VARCHAR(300) DEFAULT '' COMMENT '被动特性',
  `taboo`        VARCHAR(300) DEFAULT '' COMMENT '使用禁忌/代价',
  `icon`         VARCHAR(16) DEFAULT '👁',
  `state`        VARCHAR(16) NOT NULL DEFAULT '驾驭中' COMMENT '驾驭中/封存',
  `use_count`    INT         NOT NULL DEFAULT 0 COMMENT '力量使用次数',
  `power_level`  INT         NOT NULL DEFAULT 1 COMMENT '力量熟练度',
  `erosion_rate` VARCHAR(10) NOT NULL DEFAULT '极低' COMMENT '侵蚀增速：极低/低/中/高/极高',
  `create_time`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_tamed_user` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-已驾驭诡异';

-- ------------------------------------------------------------
-- 13. 探索鬼域目录（探索页：三分区）
--     zone: explore 可探索 / pawn 中立特殊(鬼当铺) / taboo 禁忌高危
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_realm` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `code`          VARCHAR(40)  NOT NULL COMMENT '鬼域代号',
  `name`          VARCHAR(120) NOT NULL COMMENT '鬼域名称',
  `zone`          VARCHAR(16)  NOT NULL DEFAULT 'explore' COMMENT '分区：explore/pawn/taboo',
  `risk_level`    VARCHAR(4)   NOT NULL DEFAULT 'D' COMMENT '危险等级 D/C/B/A/S',
  `icon`          VARCHAR(16)  DEFAULT '👁',
  `location`      VARCHAR(120) DEFAULT '' COMMENT '坐标/地点',
  `ghost_desc`    VARCHAR(200) DEFAULT '' COMMENT '游荡诡异描述',
  `ghost_count`   VARCHAR(40)  DEFAULT '' COMMENT '诡异规模',
  `intro`         VARCHAR(500) DEFAULT '' COMMENT '鬼域简介',
  `rule_hint`     VARCHAR(300) DEFAULT '' COMMENT '杀人规则提示',
  `contract_hint` VARCHAR(300) DEFAULT '' COMMENT '契约收服说明',
  `reward_desc`   VARCHAR(300) DEFAULT '' COMMENT '回报说明',
  `commission_id` BIGINT       DEFAULT NULL COMMENT '关联委托 id（进入副本用）',
  `sort`          INT          NOT NULL DEFAULT 0,
  `status`        TINYINT      NOT NULL DEFAULT 1,
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_realm_zone` (`zone`),
  UNIQUE KEY `uk_gx_realm_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-探索鬼域目录';

-- ------------------------------------------------------------
-- 14. 鬼当铺·所求清单（提出所求之物 → 匹配对等难度的任务）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_pawn_wish` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `code`          VARCHAR(40)  NOT NULL COMMENT '所求代号',
  `name`          VARCHAR(120) NOT NULL COMMENT '所求之物名称',
  `category`      VARCHAR(16)  NOT NULL DEFAULT '线索' COMMENT '线索/契机/灵异物品',
  `value_level`   VARCHAR(10)  NOT NULL DEFAULT '中' COMMENT '价值：低/中/高/极高',
  `icon`          VARCHAR(16)  DEFAULT '🕯️',
  `description`   VARCHAR(400) DEFAULT '' COMMENT '所求描述',
  `task_title`    VARCHAR(180) DEFAULT '' COMMENT '对等任务名',
  `task_desc`     VARCHAR(500) DEFAULT '' COMMENT '任务内容（须完成）',
  `task_risk`     VARCHAR(4)   DEFAULT 'C' COMMENT '对等任务难度 D/C/B/A/S',
  `coin_cost`     INT          NOT NULL DEFAULT 0 COMMENT '交易索取的诡币',
  `erosion_cost`  INT          NOT NULL DEFAULT 0 COMMENT '完成交易的侵蚀代价',
  `default_erosion` INT        NOT NULL DEFAULT 0 COMMENT '违约反噬侵蚀',
  `reward`        VARCHAR(300) DEFAULT '' COMMENT '交易所得',
  `sort`          INT          NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_gx_wish_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-鬼当铺所求清单';

-- ------------------------------------------------------------
-- 15. 鬼当铺交易记录（玩家提出所求后生成的任务单）
--     status: 待履约 / 已完成 / 已违约
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `gx_pawn_trade` (
  `id`            BIGINT       NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(50)  NOT NULL,
  `wish_code`     VARCHAR(40)  NOT NULL,
  `wish_name`     VARCHAR(120) NOT NULL,
  `category`      VARCHAR(16)  DEFAULT '线索',
  `value_level`   VARCHAR(10)  DEFAULT '中',
  `icon`          VARCHAR(16)  DEFAULT '🕯️',
  `task_title`    VARCHAR(180) DEFAULT '',
  `task_desc`     VARCHAR(500) DEFAULT '',
  `task_risk`     VARCHAR(4)   DEFAULT 'C',
  `coin_cost`     INT          NOT NULL DEFAULT 0,
  `erosion_cost`  INT          NOT NULL DEFAULT 0,
  `default_erosion` INT        NOT NULL DEFAULT 0,
  `reward`        VARCHAR(300) DEFAULT '',
  `status`        VARCHAR(16)  NOT NULL DEFAULT '待履约' COMMENT '待履约/已完成/已违约',
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finish_time`   DATETIME     DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gx_pt_user` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-鬼当铺交易记录';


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
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-006','深夜电台','诡异','A','📻','停播多年的频率在凌晨自动开机，接起没有号码的来电。','规则：主持人念到名字就关掉收音机；问你点什么歌一律挂断；听见自己的声音从喇叭里传出，捂耳离开。点播的歌都唱给当日失踪者。','电台,点歌,来电',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-006');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-007','走廊尽头的门','诡异','C','🚪','每层楼走廊尽头都多出一扇门，门牌是房号的两倍。','规则：门牌号翻倍者不得开启；门若自己开了立刻远离报告；听见有人喊门牌号别应也别回头。图纸上该位置本是承重墙。','走廊,门牌,多出的门',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-007');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-008','空车乘员','诡异','S','🚇','13 号线在无乘客时段自行运行，车厢里坐满低头的人。','规则：有人问时间别答也别对视；满车无人抬头就下一站下车；报出不存在的站名时闭眼数到十。与案件 AJ-003 关联。','地铁,空车,末班',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-008');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-009','窥灯者','诡异','B','💡','长明公寓 404 的灯从未熄灭，搬走的人都说被注视。','规则：门自己开缝别往里看；灯灭时闭眼数到二十等灯亮；听见屋内喊名字别应答。','公寓,灯光,窥视',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-009');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-010','守夜人','诡异','B','🕯️','殡仪馆冷藏柜第七具每晚自行回来，第六格永远空着。','规则：不开第六格；听见敲击别回应别停步；看见多出的第七具别看脸，转身报告。','殡仪,冷藏,清点',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-010');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-011','镜中梳妆者','诡异','A','🪞','旧宅梳妆镜里的人会比本体多梳一下，且从不回头。','规则：镜中人抬手时不可跟着抬手；它梳到第二十一下必须闭眼；听见背后梳理声勿回头。能力（驾驭后）：镜面折影，可短暂替身挡下一次致命侵蚀。制衡属性：时。','镜,梳妆,替身,时',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-011');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-012','雨夜撑伞人','诡异','B','☂️','雨夜路口站着一位撑黑伞的人，伞下没有脚。','规则：它对视超过三秒就会跟到家；接受它的伞等于邀约；雨停前勿回头。能力（驾驭后）：聚雨成幕，遮蔽感应类诡异的锁定。制衡属性：影。','雨,黑伞,遮蔽,影',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-012');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-013','午夜代驾','诡异','A','🚗','空车自己停靠，车门写着"只送不回"。','规则：上车后不得看后视镜；司机问去哪要报真实地址；中途听见乘客报站勿应。能力（驾驭后）：夜行规避，短时间内规避高危区域的规则判定。制衡属性：梦。','午夜,代驾,规避,梦',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-013');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-014','病房点名者','诡异','S','🏥','凌晨护士站点名，被念到名字的病人第二天床位就空了。','规则：听见点名立刻捂住名牌；勿应答床号；点名顺序倒着数可逃过一劫。能力（驾驭后）：夺名换命，危急时以假名抵御一次致命规则。制衡属性：血。','病房,点名,夺名,血',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-014');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'BJ-003','驭诡与侵蚀控制 · 王小明研究笔记','笔记','D','📓','驯服诡异从不是每分钟都安全的事——记录驾驭的成功率与反噬。','笔记：破译规则后得到的只是窗口，真正的驾驭是一次独立的豪赌。基础成功率低得令人绝望，多数尝试都以侵蚀反噬收场。王小明研究出稳定器可暂时压住反噬，鬼当铺的鬼墨能瞒过诡异的"感觉"。但记住——你每动用一次它的力量，它啃食你的速度就更快一分。唯一稳住局面的办法，是同时驾驭属性相对的诡异，让它们互相制衡，凑齐完整的拼图。','驾驭,成功率,反噬,拼图,平衡',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='BJ-003');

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
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '走廊尽头 · 多出的门','城北旧居民楼 4 层','C','每层走廊尽头都多出一扇门，门牌号是房号的两倍，需核实规则。','中','勿开陌生门；门牌号翻倍者一律回避。',180,'多名住户报称四层走廊尽头凭空多出一扇暖光小门，门牌恰为自己房号的两倍。物业图纸上该位置是承重墙。前一名调查员开门后失踪，只在楼梯间留下鞋。与档案 GX-003 强关联。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='走廊尽头 · 多出的门');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '地铁十三号线 · 空车','地铁 13 号线末班时段','S','无乘客时段列车自行运行，车厢坐满低头的人，需登车调查。','极高','禁止对视与应答；至少备两枚意识锚点。',1100,'调度中心无法联系司机，13 号线在无乘客时段自行发车。站台监控拍到车厢里坐满低头乘客，却没有一人购票进站。列车会报出时刻表上不存在的新站名。收容局列为最高优先级，与案件 AJ-003 关联。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='地铁十三号线 · 空车');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '长明公寓 · 404 不灭灯','城东长明公寓 404','B','404 的灯从未熄灭，搬走者皆称被注视，需确认附着源头。','中','灯灭时闭眼；勿应屋内呼唤。',260,'物业拒绝进入 404，称该户灯从三年前搬入起就没灭过。多名租客搬走时都说「它还在看着我」。电工三次检修记录到灯灭，每次睁眼的人次日都未下楼。判定为低位窥视型附着，已在封印中。与案件 AJ-002 关联。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='长明公寓 · 404 不灭灯');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '深夜电台 · 点歌人','市广播电台旧直播室','A','深夜频率接到无号码来电，点播的歌是唱给活人的，需溯源。','高','勿报名姓；勿应答点歌。',520,'旧直播室在停播多年后于凌晨自动开机。值班录音里有一个没有号码的来电，点播的歌曲恰好都是当日失踪者的最爱。台长手谕写着：念到名字就关收音机，问点什么歌就挂断。与档案 GX-006 关联。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='深夜电台 · 点歌人');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '殡仪馆 · 第七具','市殡仪馆冷藏间','B','冷藏柜第七具每晚自行回来，第六格永远空着，需清点封存。','中','勿开第六格；勿看第七具的脸。',240,'交接簿上每日清点均为六具，但夜班守夜人称每晚多出一具，且都长着熟人的脸。第六格冷藏柜常年空置却传来敲击声。守夜人留下字条：别敲回去，别停步，别看脸。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='殡仪馆 · 第七具');
-- 禁忌区 10 个具名鬼的探查委托
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '第七高中事件【敲门鬼】· 探查','第七高中','S','高中接连出事，走廊传出诡异敲门声，进入校园探查源头。','极高','听见敲门声即被标记，身上长尸斑持续走向死亡。',1200,'校内监控拍到空走廊里有人形轮廓停在门前，随后敲门声响起。凡听到者，第三天开始皮肤出现尸斑，医学无法解释。本源级诡异，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='第七高中事件【敲门鬼】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '弘法寺地下事件【鬼眼】· 探查','弘法寺地下','S','寺庙下方封闭地下鬼域，前人进入无一生还，探查这只灵异。','极高','十层鬼域，制造幻觉、冻结目标、操控空间，探查压制极强。',1200,'弘法寺下方发现一处不存在的地宫入口，踏入者眼前会展开层层幻境。据说鬼眼共有十层鬼域，越往下越难自拔。本源级诡异，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='弘法寺地下事件【鬼眼】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '富仁商场事件【无头鬼影】· 探查','富仁商场 & 黄岗村','S','商场持续有人消失，影子里藏杀机，追踪无头鬼影。','极高','潜藏影子偷袭，能吞噬别的灵异、夺取对方能力。',1200,'商场监控显示，失踪者最后都是独自走进自己的影子。此灵异后来在黄岗村扎根，能吞噬其他灵异壮大自身。本源级，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='富仁商场事件【无头鬼影】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '黄岗村事件【鬼差】· 探查','黄岗村','S','村落灵堂棺椁滋生灵异，整村成为其活动范围，进入即落入循环。','极高','单独行动者更易被袭，吞噬灵异碎片变强、压制其他诡异。',1200,'黄岗村灵堂的棺椁自己合上又打开，进村的人反复经历同一天。鬼差游荡村中，专挑落单者。本源级，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='黄岗村事件【鬼差】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '旧民国邮局事件【鬼邮局】· 探查','旧民国邮局','S','中立大型灵异区域，信使徘徊，可接任务换线索与灵异物品，代价沉重。','极高','六点熄灯后全部规则解锁；靠信件、地址运行，交易伴随巨大风险。',1000,'旧民国邮局常年亮着灯，信使送来没有寄件人的信。这里可以交易线索与灵异物品，但每一笔都需以任务相换，代价沉重。诡异无法消灭，只遵循自身规则。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='旧民国邮局事件【鬼邮局】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '桃源古宅事件【鬼画】· 探查','桃源古宅','S','民国古宅挂一幅古画，画内自成世界，进去的人再没走出来。','极高','将人和灵异拉入画中世界，制造傀儡，不断吞噬扩张鬼域。',1200,'桃源古宅正厅挂着一幅古画，画中庭院有人走动。靠近者会被拉入画中，成为画里的傀儡。本源级，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='桃源古宅事件【鬼画】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '黑水湖事件【鬼湖】· 探查','黑水湖','S','黑水湖常年平静，湖底埋棺椁，靠近湖边者无故失踪。','极高','湖水隔离、封存灵异，拉扯靠近者沉底，持续侵蚀闯入者。',1200,'黑水湖水面从不结冰也不起浪，湖底却沉着数具棺椁。靠近者会被无形的手拖入水中。湖水能封存灵异。本源级，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='黑水湖事件【鬼湖】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '大昌市阴霾事件【饿死鬼】· 探查','大昌市','S','整座城市被黑色阴霾覆盖，阴霾中的灵异不断成长，危机四起。','极高','标记目标、依靠声音追杀，成型后笼罩全城吞噬其他灵异壮大。',1200,'大昌市上空阴霾不散，夜里能听见饥饿的吞咽声。饿死鬼靠声音追杀，完全成型后将笼罩全城。本源级，无法消灭。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='大昌市阴霾事件【饿死鬼】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '灵异班车事件【鬼公交】· 探查','灵异班车','A+','无固定站点的公交，穿梭现实与鬼域之间，搭上不知被送往何处。','极高','上车须守车上规矩，违规触发死亡规律；本身是移动灵异通道。',1000,'一辆没有线路牌的公交，只在午夜出现，站点不在任何地图上。上车者须遵守车内规矩，违规者再没下车。它是移动的灵异通道。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='灵异班车事件【鬼公交】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`) SELECT '陈家庄事件【半面尸】· 探查','陈家庄','S','陈家庄灵异源头，半面尸游荡其间，照面者无一幸免。','极高','命中者全部能力与灵异威力削减一半，所驭厉鬼化虚假幻象无法释放真实力量。',1200,'陈家庄的半面尸只在人回头时现身。凡被它攻击命中，能力、灵异威力削减一半，驾驭的厉鬼会变成仅存外形的虚假幻象，无法释放任何真实灵异力量。诡异无法消灭，只遵循自身规则。' WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='陈家庄事件【半面尸】· 探查');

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
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '王小明·精神稳定器','驭鬼辅助',260,'王小明研究品：驾驭时提升成功率、压制反噬侵蚀。','🧠'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='王小明·精神稳定器');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`)
SELECT '鬼当铺·镇魂鬼墨','驭鬼辅助',340,'鬼当铺流通物：书写镇魂符，驾驭时稳定诡异、抵消侵蚀反噬。','🖋️'
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='鬼当铺·镇魂鬼墨');
-- 鬼当铺专属物资：契约契机/研究手稿/失踪者线索，仅履约发放。
-- stock=0 且 price 极高：据点货架不可购买（canBuy 要求 stock>0），只能靠鬼当铺履约取得。
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`,`stock`)
SELECT '驭鬼契机','驭鬼辅助',99999,'鬼当铺契合之物：驾驭时一次性大幅提升成功率、压制反噬。','🗝️',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='驭鬼契机');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`,`stock`)
SELECT '王小明·研究手稿','永久增益',99999,'王小明核心手稿：永久压制侵蚀增速，每回合侵蚀增长大幅降低。','🧠',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='王小明·研究手稿');
INSERT INTO `gx_supply` (`name`,`category`,`price`,`effect`,`icon`,`stock`)
SELECT '失踪者线索','线索',99999,'鬼当铺交换所得：记载失踪者最后出现的时间与地点。','🔎',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_supply` WHERE `name`='失踪者线索');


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

-- 已驾驭诡异（演示：admin 驾驭了一只"残焰·打字者"，属性火，已使用 2 次侵蚀升至低）
INSERT INTO `gx_tamed` (`username`,`ghost_key`,`name`,`element`,`risk_level`,`ability`,`passive`,`taboo`,`icon`,`state`,`use_count`,`power_level`,`erosion_rate`)
SELECT 'admin','office','打字者','火','C','【主动】驱使残焰短暂照亮阴影、驱散低阶诡异。','残焰会记住体温，使用者逐渐畏寒。','每动用一次力量，侵蚀增速上升一档；连续使用会加速鬼化。','🔥','驾驭中',2,2,'低'
WHERE NOT EXISTS (SELECT 1 FROM `gx_tamed` WHERE `username`='admin' AND `name`='打字者');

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
-- 驭鬼辅助道具（演示：供驾驭诡异时消耗）
INSERT INTO `gx_inventory` (`username`,`supply_id`,`name`,`category`,`icon`,`quantity`)
SELECT 'admin',(SELECT `id` FROM `gx_supply` WHERE `name`='王小明·精神稳定器'),'王小明·精神稳定器','驭鬼辅助','🧠',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_inventory` WHERE `username`='admin' AND `name`='王小明·精神稳定器');
INSERT INTO `gx_inventory` (`username`,`supply_id`,`name`,`category`,`icon`,`quantity`)
SELECT 'admin',(SELECT `id` FROM `gx_supply` WHERE `name`='鬼当铺·镇魂鬼墨'),'鬼当铺·镇魂鬼墨','驭鬼辅助','🖋️',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_inventory` WHERE `username`='admin' AND `name`='鬼当铺·镇魂鬼墨');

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

-- ============================================================
-- 探索鬼域目录（三分区）
-- ============================================================
-- ---------- 可探索鬼域：低阶诡异、破解规则契约收服、风险较低 ----------
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-01','第七中学事件【朗读者】','explore','D','🏫','第七中学旧教学楼三层','空教室里的齐读声与不存在的教材','游荡低阶诡异 ×3','入夜后桌椅空无一人，朗读声却准时响起。低阶执念型诡异聚集，适合新人练习破译。','听到名字勿回应，堵耳计数至声停。','破译规则后可尝试契约收服，低阶诡异成功率较高。','诡币 · 规则笔记 · 低阶契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='回声教室 · 笔录收集'),10
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-01');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-02','金融大厦事件【打字者】','explore','D','⌨️','城西金融大厦 17 层','深夜空楼层持续的打字声','游荡低阶诡异 ×2','监控显示凌晨亮灯却无人打卡，楼梯间散落写着同一句话的打印纸。','避开 23:00 后的电梯，随身带封印胶带。','执念型残焰诡异，契约后可驱使微光驱散阴影。','诡币 · 残焰诡异契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='深夜写字楼 · 异常回声'),20
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-02');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-03','旧居民楼事件【门后客】','explore','C','🚪','城北旧居民楼 4 层','走廊尽头凭空多出的暖光小门','游荡中阶诡异 ×2','每层走廊尽头多出一扇门，门牌是房号的两倍，图纸上却是承重墙。','勿开陌生门；门牌号翻倍者一律回避。','门后客可契约收服，属性影，善穿门移形。','诡币 · 影属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='走廊尽头 · 多出的门'),30
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-03');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-04','长明公寓事件【窥灯者】','explore','B','💡','城东长明公寓 404','从不熄灭的灯与注视感','游荡中阶诡异 ×1','灯从三年前就没灭过，搬走者都说「它还在看着我」。','灯灭时闭眼；勿应屋内呼唤。','窥灯者可契约，属性火，凝视可压制低阶诡异。','诡币 · 火属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='长明公寓 · 404 不灭灯'),40
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-04');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-05','殡仪馆事件【守夜人】','explore','B','🕯️','市殡仪馆冷藏间','每晚自行回来的第七具','游荡中阶诡异 ×1','交接簿每日六具，夜班却称每晚多出一具，长着熟人的脸。','勿开第六格；勿看第七具的脸。','守夜人可契约，属性雾，可作替身挡一次侵蚀。','诡币 · 雾属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='殡仪馆 · 第七具'),50
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-05');

-- 统一命名兜底：已有库执行时同步更新探索区名称
UPDATE `gx_realm` SET `name`='第七中学事件【朗读者】' WHERE `code`='R-01';
UPDATE `gx_realm` SET `name`='金融大厦事件【打字者】' WHERE `code`='R-02';
UPDATE `gx_realm` SET `name`='旧居民楼事件【门后客】' WHERE `code`='R-03';
UPDATE `gx_realm` SET `name`='长明公寓事件【窥灯者】' WHERE `code`='R-04';
UPDATE `gx_realm` SET `name`='殡仪馆事件【守夜人】' WHERE `code`='R-05';

-- ---------- 中立特殊鬼域：鬼当铺（唯一不进入副本的鬼域，支持交易） ----------
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-06','鬼当铺','pawn','特','🏮','两界之间的长明巷','柜台后的东西没有脸','不见底的货架','诡异无法消灭，交易只有生死博弈，不存在善意。你提出线索、契机或灵异物品，它便开出对等价值的任务——价值越高，代价越重。','提出所求须以任务相换；交易一旦达成，生死自负。','鬼当铺不收容、不契约，只做等价交换。镇魂鬼墨等流通物可在此换取。','所求之物 · 对等任务 · 生死自负',NULL,10
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-06');

-- ---------- 禁忌高危鬼域：具名厉鬼（事件【鬼名】），不建议进入、风险极高、高额回报 ----------
-- 替换旧的无名禁忌区条目，保证种子库只保留下列具名鬼域
DELETE FROM `gx_realm` WHERE `zone`='taboo' AND `code` IN ('R-07','R-08','R-09','R-10','R-11','R-12','R-13','R-14','R-15','R-16');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-07','第七高中事件【敲门鬼】','taboo','S','🚪','第七高中','徘徊在走廊的敲门声','本源诡异 ×1','一所高中被灵异笼罩，校内接连出事，传出诡异敲门声，你进入校园探查源头。','听见敲门声就会被标记，鬼域铺开，身上长出尸斑，持续走向死亡。','本源级诡异，无法彻底消灭；契约成功率极低，失败者将被标记。','极高诡币 · S 级本源契约机会',NULL,10 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-07');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-08','弘法寺地下事件【鬼眼】','taboo','S','👁️','弘法寺地下','蛰伏于地下鬼域的凝视','本源诡异 ×1','寺庙下方存在一处封闭的地下鬼域，里面蛰伏着这只灵异，无数前人进入之后没能离开。','拥有十层鬼域，能够制造幻觉、冻结目标、操控空间，探查和压制能力极强。','十层鬼域层层压制，本源级诡异无法消灭，只遵循自身规则；契约近乎死局。','极高诡币 · S 级本源契约机会',NULL,20 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-08');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-09','富仁商场事件【无头鬼影】','taboo','S','🌑','富仁商场 & 黄岗村','藏在影子里的无头轮廓','本源诡异 ×1','商场持续有人莫名消失，影子里面藏着杀机；后续在黄岗村，这片灵异扎根在村落之中。','潜藏在影子中偷袭，能够吞噬别的灵异，夺取对方的能力。','能吞噬灵异并夺取能力，本源级诡异无法消灭，契约等于与虎谋皮。','极高诡币 · 能力吞噬型本源契约机会',NULL,30 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-09');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-10','黄岗村事件【鬼差】','taboo','S','⚰️','黄岗村','灵堂棺椁滋生的差役','本源诡异 ×1','村落灵堂的棺椁滋生灵异，整座村子成为它的活动范围，进入村子就会落入循环。','单独行动的人更容易遭到袭击，可以吞噬灵异碎片不断变强，压制其他诡异。','会吞噬灵异碎片变强并压制其他诡异，本源级无法消灭；结伴而行或有一线生机。','极高诡币 · S 级本源契约机会',NULL,40 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-10');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-11','旧民国邮局事件【鬼邮局】','taboo','S','📮','旧民国邮局','深夜徘徊的信使','中立大型灵异区域','一处中立的大型灵异区域，常年有信使徘徊，可以接取任务换取线索与灵异物品，但代价沉重。','六点熄灯，熄灯之后全部规则解锁；依靠信件、地址运行，交易伴随着巨大风险。','中立区域，以信件与地址运行；接取任务换取线索与灵异物品，代价沉重、无善意可言。','线索 · 灵异物品 · 沉重代价',NULL,50 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-11');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-12','桃源古宅事件【鬼画】','taboo','S','🖼️','桃源古宅','画中世界的傀儡','本源诡异 ×1','民国古宅之中挂着一幅古画，画内自成世界，很多进去的人再也没有走出来。','将人和灵异拉入画中的世界，制造傀儡，不断吞噬扩张画里的鬼域。','被拉入画中者多沦为傀儡，本源级无法消灭，只遵循画中规则。','极高诡币 · S 级本源契约机会',NULL,60 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-12');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-13','黑水湖事件【鬼湖】','taboo','S','🌊','黑水湖','湖底棺椁与沉水之力','本源诡异 ×1','一片常年平静的黑水湖泊，湖底埋藏棺椁，靠近湖边的人经常无故失踪。','湖水具备隔离、封存灵异的效果，同时会拉扯靠近者沉入水底，持续侵蚀闯入者。','湖水可封存灵异、持续侵蚀闯入者，本源级无法消灭；靠近即危险。','极高诡币 · 封存型本源契约机会',NULL,70 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-13');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-14','大昌市阴霾事件【饿死鬼】','taboo','S','🌫️','大昌市','阴霾中成长的饥饿厉鬼','本源诡异 ×1','整座城市被黑色阴霾覆盖，阴霾之中的灵异不断成长，城内危机四起。','可以标记目标，依靠声音追杀，完全成型之后笼罩全城，吞噬其他灵异壮大自己。','成型后笼罩全城、吞噬灵异，本源级无法消灭；须在其完全成型前动手。','极高诡币 · S 级本源契约机会',NULL,80 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-14');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-15','灵异班车事件【鬼公交】','taboo','A+','🚌','灵异班车','无站点的移动车厢','移动灵异通道','一辆没有固定站点的公交，来回穿梭在现实和各个鬼域之间，搭上它不知道会被送往何处。','上车就要遵守车上的规矩，一旦违规就会触发死亡规律，它本身是移动的灵异通道。','本身是移动的灵异通道，遵守车上规矩才有活路；无法消灭，只遵循车内规则。','高诡币 · 跨鬼域通道通行机会',NULL,90 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-15');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`) SELECT 'R-16','陈家庄事件【半面尸】','taboo','S','🎭','陈家庄','半张腐烂面孔的尸影','本源诡异 ×1','陈家庄一带的灵异源头，半面尸游荡其间，凡与它照面、遭其攻击的人无一幸免。','被它攻击命中，目标全部能力、灵异威力削减一半；并且目标驾驭的所有厉鬼都会变成虚假幻象，仅存外形，无法释放任何真实灵异力量。诡异无法消灭，只遵循自身规则。','本源级诡异无法消灭，只遵循自身规则；一旦被命中，能力与所驭厉鬼皆成虚妄。','极高诡币 · S 级本源契约机会',NULL,100 WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-16');
-- 关联具名鬼到探查委托（供进入副本用）
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='第七高中事件【敲门鬼】· 探查' LIMIT 1) WHERE `code`='R-07';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='弘法寺地下事件【鬼眼】· 探查' LIMIT 1) WHERE `code`='R-08';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='富仁商场事件【无头鬼影】· 探查' LIMIT 1) WHERE `code`='R-09';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='黄岗村事件【鬼差】· 探查' LIMIT 1) WHERE `code`='R-10';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='旧民国邮局事件【鬼邮局】· 探查' LIMIT 1) WHERE `code`='R-11';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='桃源古宅事件【鬼画】· 探查' LIMIT 1) WHERE `code`='R-12';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='黑水湖事件【鬼湖】· 探查' LIMIT 1) WHERE `code`='R-13';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='大昌市阴霾事件【饿死鬼】· 探查' LIMIT 1) WHERE `code`='R-14';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='灵异班车事件【鬼公交】· 探查' LIMIT 1) WHERE `code`='R-15';
UPDATE `gx_realm` SET `commission_id`=(SELECT `id` FROM `gx_commission` WHERE `title`='陈家庄事件【半面尸】· 探查' LIMIT 1) WHERE `code`='R-16';

-- ============================================================
-- 鬼当铺·所求清单（提出所求 → 对等任务；价值越高任务越难）
-- ============================================================
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-01','镇魂鬼墨一锭','灵异物品','低','🖋️','书写镇魂符，驾驭时可稳定诡异、抵消反噬。','取墨','前往长明公寓 404 暗格取回一锭鬼墨，全程不得应答屋内呼唤。','D',60,2,8,'鬼当铺·镇魂鬼墨 ×1',10
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-01');
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-02','一条失踪者的线索','线索','中','🔎','指向某位失踪住户最后出现的时间与地点。','问路','在回声教室找到不存在的教材，抄下其中写有名字的那一页。','C',120,4,14,'档案线索：失踪者下落',20
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-02');
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-03','一次契约契机','契机','高','🗝️','大幅提升下一次驾驭诡异的成功率，仅此一次。','替身','独自在走廊尽头的门中待到天亮，不得开启任何一扇门。','A',300,8,24,'驭鬼契机：驾驭成功率 +40%（一次）',30
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-03');
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-04','王小明的研究手稿','灵异物品','极高','🧠','王小明关于灵异制衡与侵蚀压制的核心手稿残页。','井底取物','下到枯井取回沉在井底的手稿，全程不得张望超过三秒、不得应答呼唤。','S',700,14,36,'王小明手稿：永久压制侵蚀增速',40
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-04');

-- 演示：admin 一笔待履约的鬼当铺交易（可在探索页直接体验履约/违约）
INSERT INTO `gx_pawn_trade` (`username`,`wish_code`,`wish_name`,`category`,`value_level`,`icon`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`status`)
SELECT 'admin','W-02','一条失踪者的线索','线索','中','🔎','问路','在回声教室找到不存在的教材，抄下其中写有名字的那一页。','C',120,4,14,'档案线索：失踪者下落','待履约'
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_trade` WHERE `username`='admin' AND `wish_code`='W-02' AND `status`='待履约');
