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
  `alias`         VARCHAR(64)  DEFAULT '' COMMENT '别名/俗称',
  `category`      VARCHAR(48)  DEFAULT '' COMMENT '诡异类别（如：民俗类 · 废弃仓库）',
  `survival_rate` VARCHAR(16)  DEFAULT '' COMMENT '已登记生还率（禁忌区展示）',
  `rewards`       VARCHAR(400) DEFAULT '' COMMENT '高额回报条目，用 | 分隔（禁忌区展示）',
  `danger`        INT          NOT NULL DEFAULT 0 COMMENT '危险度 0-100（进度条）',
  `commission_id` BIGINT       DEFAULT NULL COMMENT '关联委托 id（进入副本用）',
  `sort`          INT          NOT NULL DEFAULT 0,
  `status`        TINYINT      NOT NULL DEFAULT 1,
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_gx_realm_zone` (`zone`),
  UNIQUE KEY `uk_gx_realm_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诡异复苏-探索鬼域目录';

-- 兼容老库：幂等补列（探索卡片档案/禁忌区生还率/回报/危险度）
SET @gx_rm_a := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_realm' AND COLUMN_NAME='alias');
SET @gx_rm_sql := IF(@gx_rm_a=0,
  'ALTER TABLE `gx_realm` ADD COLUMN `alias` VARCHAR(64) DEFAULT '''' COMMENT ''别名/俗称''',
  'SELECT 1');
PREPARE gx_rm_stmt FROM @gx_rm_sql; EXECUTE gx_rm_stmt; DEALLOCATE PREPARE gx_rm_stmt;

SET @gx_rm_b := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_realm' AND COLUMN_NAME='category');
SET @gx_rm_sql := IF(@gx_rm_b=0,
  'ALTER TABLE `gx_realm` ADD COLUMN `category` VARCHAR(48) DEFAULT '''' COMMENT ''诡异类别''',
  'SELECT 1');
PREPARE gx_rm_stmt FROM @gx_rm_sql; EXECUTE gx_rm_stmt; DEALLOCATE PREPARE gx_rm_stmt;

SET @gx_rm_c := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_realm' AND COLUMN_NAME='survival_rate');
SET @gx_rm_sql := IF(@gx_rm_c=0,
  'ALTER TABLE `gx_realm` ADD COLUMN `survival_rate` VARCHAR(16) DEFAULT '''' COMMENT ''已登记生还率''',
  'SELECT 1');
PREPARE gx_rm_stmt FROM @gx_rm_sql; EXECUTE gx_rm_stmt; DEALLOCATE PREPARE gx_rm_stmt;

SET @gx_rm_d := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_realm' AND COLUMN_NAME='rewards');
SET @gx_rm_sql := IF(@gx_rm_d=0,
  'ALTER TABLE `gx_realm` ADD COLUMN `rewards` VARCHAR(400) DEFAULT '''' COMMENT ''高额回报条目''',
  'SELECT 1');
PREPARE gx_rm_stmt FROM @gx_rm_sql; EXECUTE gx_rm_stmt; DEALLOCATE PREPARE gx_rm_stmt;

SET @gx_rm_e := (SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='gx_realm' AND COLUMN_NAME='danger');
SET @gx_rm_sql := IF(@gx_rm_e=0,
  'ALTER TABLE `gx_realm` ADD COLUMN `danger` INT NOT NULL DEFAULT 0 COMMENT ''危险度 0-100''',
  'SELECT 1');
PREPARE gx_rm_stmt FROM @gx_rm_sql; EXECUTE gx_rm_stmt; DEALLOCATE PREPARE gx_rm_stmt;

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

-- ---------- 档案总表：诡异图鉴（旧版非原著 GX-001~014 已移除，见下方原著条目） ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'BJ-003','驭诡与侵蚀控制 · 王小明研究笔记','笔记','D','📓','驯服诡异从不是每分钟都安全的事——记录驾驭的成功率与反噬。','笔记：破译规则后得到的只是窗口，真正的驾驭是一次独立的豪赌。基础成功率低得令人绝望，多数尝试都以侵蚀反噬收场。王小明研究出稳定器可暂时压住反噬，鬼当铺的鬼墨能瞒过诡异的"感觉"。但记住——你每动用一次它的力量，它啃食你的速度就更快一分。唯一稳住局面的办法，是同时驾驭属性相对的诡异，让它们互相制衡，凑齐完整的拼图。','驾驭,成功率,反噬,拼图,平衡',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='BJ-003');


-- ---------- 档案总表：原著/同人事件诡异（2026-12-22 新增 16 条，与委托/探索事件对应） ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-015','鬼绳','诡异','C','🪢','以草绳为媒介，套住脖颈便勒杀，复苏后漫天绳索索命。','规则：听见绳索拖地声立刻远离，绳圈垂到头顶前滚出三米；被草绳勒住时不可挣扎，屏息装死等它松开。弱点：黄金不受鬼力侵扰，金箔裹绳可封。出处：《神秘复苏》王岳体内鬼绳。','鬼绳,草绳,勒杀,黄金',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-015');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-016','鬼手','诡异','C','✋','飞机上掐人脖颈的无形之手，关押后可被拼接到其他鬼身上。','规则：脖颈发紧先低头护喉；听见耳边低低数数立刻离座；鬼手只在阴影里摸人，灯亮时不换座。出处：《神秘复苏》飞机鬼掐人事件。','鬼手,掐人,航班,拼图',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-016');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-017','人偶娃娃','诡异','C','🎎','301 室衣柜里的人偶，触碰触媒即被盯上，锁进柜子也会换位置。','规则：不碰它的头发与衣物；把它锁进柜子后无论听见什么都别再开门；柜里传出童谣立刻离开。破解：找到并彻底破坏人偶本体。出处：《神秘复苏》九栋 301 室人偶娃娃事件。','人偶,童谣,301,媒介',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-017');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-018','鬼镜','诡异','B','🪞','民国驭鬼者关押厉鬼的容器，镜中可留影，复活需有人接应并放出镜中一只鬼。','规则：镜中倒影先动立刻背身；镜中人数与现实不符不可再看第二眼；绝不可把手贴上镜面。出处：《神秘复苏》鬼镜、镜中鬼。','鬼镜,镜中鬼,容器,复活',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-018');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-019','报纸鬼','诡异','B','📰','染血旧报纸成精，拓印人脸、篡改记忆，一直在寻找一张「脸」。','规则：不读报上寻人启事；不在报纸空白处签名；报纸自己翻页时扣住版面立刻离开。出处：《神秘复苏》染血旧报纸、报纸鬼。','报纸,拓脸,改忆,寻人启事',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-019');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-020','人头气球','诡异','A','🎈','中山市上空成片的红气球，系住厉鬼吊离地面压制，也会把带灵异气息的人一起带走。','规则：别抬头直视气球下的东西；被盯上时收敛灵异气息装作普通人；细线缠腕不可拉扯，屏息等它松开。出处：《神秘复苏》中山市人头气球事件、红色气球。','红气球,人头气球,压制,中山市',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-020');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-021','哭坟鬼','诡异','A','🕯️','孝衣白帽、白布遮脸，跪伏坟头哭泣；哭声即必死规律，距离优先且可叠加。','规则：听见哭声立刻背离声源离开；绝不能落泪；远离哭得最响的人。它没有鬼域，恐怖程度不弱于敲门鬼。出处：《神秘复苏》第 426 章哭坟鬼上车。','哭坟鬼,哭声,叠加,遮脸布',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-021');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-022','鬼衣','诡异','B','🥻','旧寿衣成精，穿上刀枪不入、水火不侵，却持续杀死宿主直至复苏成新的鬼衣。','规则：绝不可试穿；一旦穿上别硬扯，先解开左襟第三颗衣扣；听见有人夸「合身」立刻离开。出处：《神秘复苏》鬼衣/寿衣设定。','寿衣,鬼衣,绝对防御,尸化',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-022');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-023','鬼敲门录音','诡异','C','🎧','七秒敲门声的音频版诅咒：听过即被标记，第三夜敲门鬼找上门。','规则：不外放、不戴耳机听超过一秒；听过的人当晚必须开灯、有人作伴；删净源文件前不要转发。出处：《神秘复苏》鬼敲门诅咒可通过录音传播。','敲门声,录音,诅咒传播,标记',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-023');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-024','鬼婴','诡异','C','🍼','会「长大」的灵异：一看见、二触碰、三听到、四呼吸阴霾，最终蜕变为饿死鬼。','规则：不与它对视；不让它碰到皮肤；听见啼哭别循声去找，退到有光处。趁它尚未「听见」前封锁。出处：《神秘复苏》鬼婴/饿死鬼成长四阶段。','鬼婴,四阶段,看见,触碰',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-024');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-025','鬼橱','诡异','B','🗝️','民国古董木橱，先替它做两件事，再满足你一个愿望——得一切，亦失一切。','规则：不对鬼橱说自己想要什么；它开出的条件先看清代价；愿望实现后立刻离开，别再提第二个。出处：《神秘复苏》鬼橱、两个条件换一个要求。','鬼橱,愿望,交易,两个条件',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-025');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-026','柴刀鬼','诡异','A','🪓','凯撒大酒店过道里的守门人，听见劈柴声便意味着他闻到了生人气。','规则：听见劈柴声别回头，先退进亮绿灯的房间；别在过道奔跑；别碰燃烧的绿色炉火。出处：《神秘复苏》凯撒大酒店灵异事件。','凯撒大酒店,柴刀鬼,炉火,十三号房',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-026');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-027','鬼钢琴','诡异','A','🎵','凯撒大酒店音乐厅无人自弹的黑色钢琴，曲成八音盒诅咒：曲不停不死，曲终必死。','规则：曲终前必须找到下一只八音盒；演奏中途别靠近钢琴、别碰琴键；曲中响起掌声立刻捂耳离开。出处：《神秘复苏》八音盒诅咒、鬼钢琴。','钢琴,八音盒,诅咒,凯撒大酒店',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-027');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-028','干尸新娘','诡异','S','🏮','荒岭鬼宅里凤冠霞帔的干尸新娘，招魂唤名、无视鬼域，红灯笼是它挑新郎的眼睛。','规则：不应宅内唤名；红灯笼灭后不踏进正堂；不掀盖头、不碰喜床红烛。出处：《神秘复苏》荒岭鬼宅干尸新娘（鬼新娘）。','鬼新娘,干尸新娘,招魂,红灯笼',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-028');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-029','幽灵船','诡异','S','🗺️','海雾中浮现的无灯旧船，船长寻觅接舵之人，航海图只在浮现前五分钟显现坐标。','规则：不接船长递来的船舵；雾笛响时远离船舷、别往雾里看；五分钟内按坐标撤离，过时勿再登船。出处：《神秘复苏》幽灵船事件。','幽灵船,船长,航海图,雾笛',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-029');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GX-030','鬼喊人','诡异','B','🪞','从不露面，只在身后用最熟悉的声音喊你名字，一回头便再也回不来。','规则：听见身后喊名绝不回头、不应声、不停步；要确认身后动静，先用镜子照，且必须站在有路灯的地方。出处：《神秘复苏》鬼喊人（身后喊名，回头必死）。','鬼喊人,喊名,回头,镜子',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GX-030');
-- ---------- 档案总表：诡物（原著灵异物品） ----------
DELETE FROM `gx_codex` WHERE `owner` IS NULL AND `code` IN ('GW-001','GW-002');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GW-001','鬼橱','诡物','B','🗝️','民国传下的古董木橱，替它办成两件事，就能换一个愿望。','能力：以两个条件换一个要求，所求之物必会应验。代价：得一切亦失一切，愿望总会以另一种方式索回代价；不可再提第二个愿望。封存：置于无人的旧宅西厢，不向它开口。','鬼橱,愿望,交易,代价',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GW-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GW-002','鬼镜','诡物','A','🪞','民国驭鬼者留下的镜面容器，可关押厉鬼、留存倒影。','能力：把厉鬼封在镜中；镜中留影可与现实呼应。代价：镜中倒影会先于本体动作，复活需有人接应并放出镜中一只鬼；绝不可把手贴上镜面。','鬼镜,容器,关押,倒影',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GW-002');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'GW-003','人皮灯笼','诡物','S','🏮','用未知材质糊成的灯笼，照亮的地方会"看见"本不存在的东西。','能力：显形高阶诡异。代价：持有者会逐渐分不清自己与灯笼的"皮肤"。S 级封存，需意识锚点稳定。','灯笼,显形,高危',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='GW-003');

-- ---------- 档案总表：案件卷宗（原著事件卷宗） ----------
DELETE FROM `gx_codex` WHERE `owner` IS NULL AND `code` IN ('AJ-001','AJ-002','AJ-003');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'AJ-001','大昌市第七中学 · 鬼敲门事件','案件','A','📁','一段七秒的敲门录音在城内疯传，听过的人第三夜都听见自家门被敲响。','背景：最早出现在大昌市第七中学的晚自习，随后经网络与录音扩散。敲门声共七下，听完即被标记，第三夜鬼敲门必至。规律：堵住耳朵可隔绝音频版诅咒，但真正被缠上的人逃不掉。处置：回收并销毁全部录音源文件，封锁传播链。关联诡异：敲门鬼。','大昌市,第七中学,鬼敲门,录音,敲门鬼',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='AJ-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'AJ-002','鬼邮局 · 送信事件','案件','A','📮','废弃邮局深夜亮灯，邮差按名单送信，收信人三日内必死。','背景：大昌市老城区一处停用多年的邮局，夜里仍有人穿着旧式邮服投递信件。信上写着收信人的名字与死期，无法拒收、无法退回。规律：不要拆信、不要签收、不要替别人代收；名单每夜更新。处置：追查邮局入口与送信路线，阻断投递。关联诡异：鬼邮局、邮差。','鬼邮局,邮差,送信,名单,死期',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='AJ-002');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'AJ-003','大昌市 · 鬼湖事件','案件','S','🌊','城郊废弃水库一夜成“湖”，水面下浮着不属于任何人的尸体，打捞者无一生还。','背景：鬼湖形成后水面不断扩大，湖中灵异可把靠近者拖入水底；潜水与打捞均告失败。规律：无风起浪、水面倒映出不该有的建筑时立即远离；不要触碰湖中漂来的东西。处置：以 S 级标准封锁湖区，禁止任何民间靠近。关联诡异：鬼湖、湖中水鬼。','鬼湖,水库,封锁,水鬼,最高优先级',1
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='AJ-003');

-- ---------- 档案总表：线索笔记（全局示范笔记） ----------
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'BJ-001','关于"规则"的共性','笔记','D','📝','所有高危诡异都遵守某种可被识别的规则，破译规则是活下来的关键。','笔记：规则通常隐藏在重复性行为里——固定的时间、固定的动作、固定的禁忌。记录越多，破译越快。下次进入副本要带好速记本。','规则,破译,经验',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='BJ-001');
INSERT INTO `gx_codex` (`code`,`title`,`category`,`risk_level`,`icon`,`summary`,`content`,`tags`,`starred`)
SELECT 'BJ-002','侵蚀初期自查清单','笔记','D','📝','如何判断自己是否已被侵蚀：照镜子时先看影子。','笔记：① 影子是否比身体先动；② 对疼痛的反应是否延迟；③ 是否开始听见不存在的呼吸声。出现两项以上，立即返回据点压制。','侵蚀,自查,影子',0
WHERE NOT EXISTS (SELECT 1 FROM `gx_codex` WHERE `code`='BJ-002');

-- ---------- 委托任务（2026-12-22 全部改为《神秘复苏》原著/同人事件） ----------
-- 先清掉旧版非原著事件种子（按旧标题删，删完即无匹配，可反复执行；不动玩家自行产生的数据）
DELETE FROM `gx_commission` WHERE `title` IN (
  '深夜写字楼 · 异常回声','午夜电梯 · 负一层调查','红衣站台 · 末班车','枯井低语 · 高危收容',
  '回声教室 · 笔录收集','走廊尽头 · 多出的门','地铁十三号线 · 空车','长明公寓 · 404 不灭灯',
  '深夜电台 · 点歌人','殡仪馆 · 第七具'
);
-- 清理指向已删除委托的孤儿记录（演示记录），避免历史里出现不存在的委托
DELETE FROM `gx_user_commission` WHERE `commission_id` NOT IN (SELECT `id` FROM `gx_commission`);

-- ▼ 委托页事件（8 条，不关联任何鬼域：只出现在「委托」页，不会进探索页）
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '城东网吧 · 敲门录音','大昌市城东 · 逐日网吧','C','一段七秒的敲门录音在网吧与小区群里疯传，听过的人都在第三天夜里听见自家门被敲响，需溯源回收。','中','不要把录音外放，不要戴耳机听超过一秒；已听过的人当晚别独处。',190,'录音只有七秒：咚、咚、咚三声，画面一片漆黑。传播的人只当是搞笑音频，却不知道这正是鬼敲门诅咒的扩散方式——听到敲门声即被标记，第三天夜里它会准时找上门。音频版诅咒只能覆盖低级目标，堵住耳朵就能隔绝，删干净所有源文件是眼下唯一的办法。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='城东网吧 · 敲门录音');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '大昌市妇幼保健院 · 夜半婴啼','大昌市 · 妇幼保健院旧产房','C','旧产房夜半传出婴儿啼哭，有人看见青黑色婴孩贴着地面爬行，需确认鬼婴处在哪个成长阶段。','中','别与它对视；别让它的皮肤碰到你；听见哭声别循声去找。',180,'鬼婴是一种会「长大」的灵异：第一阶段只能被看见；第二阶段开始触碰；第三阶段声音就能索命；第四阶段吐纳阴霾、吞噬其他厉鬼。它来自一名死去的负责人体内。趁着它还没「听见」，封锁旧产房，还来得及。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='大昌市妇幼保健院 · 夜半婴啼');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '民国古宅 · 鬼橱交易','大昌市 · 城中村拆迁区民国古宅','B','拆迁工地挖出一栋民国古宅，西厢的古董木橱能实现愿望，先后三名拾荒者暴富后横死，需查封。','高','别对着木橱许愿；若已经许愿，别回头再提第二个条件。',300,'鬼橱立在西厢第二间，漆皮剥落，橱门总关不严。它会先让你替它做两件事，做完便满足你一个愿望——可它给的每样东西，都会从别处扣走。当年有人在典当行吃过它的亏，反手逼着老板高价收下一枚金戒指。得一切，亦失一切。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='民国古宅 · 鬼橱交易');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '老城区夜路 · 鬼喊人','大昌市老城区 · 背街小巷','B','夜班工人下班途中接连失踪，幸存者说身后有人喊自己小名，一回头就昏了过去，需查清鬼喊人规律。','高','听见身后喊名字，别回头、别应声、别停下。',280,'鬼喊人从不露面，只在身后用最熟悉的声音喊你的名字——可能是母亲的、同事的，甚至是你自己的。只要回头，就再也回不来了。幸存者说，它喊的第二声会变成你心里最放不下的那个人。应对方法只有一个：不回头一直走，走到灯亮的地方，或者借镜子看清身后。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='老城区夜路 · 鬼喊人');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '凯撒大酒店 · 十三号房','大京市 · 凯撒大酒店','A','停业酒店十三号房与三十一号房长期挂维修，住客能听见劈柴声，需入内查明旧铁炉与柴刀鬼的来历。','极高','别碰发绿的炉火；听见劈柴声，先退进亮绿灯的房间。',480,'凯撒大酒店表面停业多年，内里却像一座关押厉鬼的炉膛。十三号房的旧铁炉烧着不发烫的绿火，能灼烧、压制体内的灵异；过道里游荡着扛柴刀的守门人，听见劈柴声就说明他闻到了生人气。有人留下的字条只写着三十一号房，而鬼橱给出的却是十三号——两个房间都在同一座酒店里。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='凯撒大酒店 · 十三号房');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '凯撒大酒店 · 停不下的八音盒','大京市 · 凯撒大酒店二层音乐厅','A','二层音乐厅半夜自己响起钢琴曲，听过的人被一段停不下来的曲子缠上，需找到琴声与八音盒的关联。','极高','别让音乐停下；曲子结束前必须找到下一只八音盒。',500,'音乐厅中央摆着一架无人弹奏的黑色钢琴，琴键自己沉浮。这段曲子被刻进八音盒后成了要命的诅咒：音乐不停，人就死不了；可曲子总有放完的时候，音乐一停，听的人必死无疑。有人亲手把八音盒交出去时只说了一句：能撑几天，看它心情。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='凯撒大酒店 · 停不下的八音盒');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '荒岭鬼宅 · 干尸新娘','小春市 · 荒岭鬼宅','S','荒岭深处一座木宅终年挂着两盏红灯笼，投宿的男子全被留下成亲，需核验鬼新娘的招魂规律。','极高','别应宅内唤名；红灯笼灭后别进正堂；别掀新娘盖头。',1100,'木宅正厅点着红烛，凤冠霞帔的新娘端坐在喜床上，盖头下却是一具干尸。它会招魂——叫你的名字、唤你的祖辈，把人硬拖进这场办不完的婚事里；招魂时甚至无视鬼域，还能召来别的厉鬼作陪嫁。门楣上那两盏红灯笼，就是它挑新郎的眼睛。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='荒岭鬼宅 · 干尸新娘');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '东海 · 幽灵船','东海 · 无风海域','S','海雾最浓时浮出一艘无灯旧船，航海图只在浮现前五分钟显现坐标，船长在等一个接舵的人。','极高','别接船长的舵；听见雾笛声远离船舷；过时不要再登船。',1200,'幽灵船没有灯，船身斑驳，甲板上堆着不属于这个年代的旧物。它只在海雾最浓时浮现，航海图提前五分钟才会显出坐标。船长在船上等了很久，只想找个人替他把舵。曾经有一辆灵异公交与它迎面对撞——那一撞，让半辆公交的司机彻底死机。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='东海 · 幽灵船');

-- ▼ 可探索鬼域的探查委托（8 条，由下方 gx_realm 的 commission_id 关联；不进委托页）
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '西郊仓库事件【鬼绳】· 探查','大昌市西郊 · 废弃纺织仓库','C','废弃仓库夜夜传出绳索拖地声，梁上垂着打转的绳圈，疑为鬼绳作祟，需查清源头并封存。','中','听见绳索拖地声勿抬头；绳圈垂到头顶前滚出三米。',160,'仓库深处的绳垛夜里自己动了。鬼绳以草绳为媒介，套住谁的脖子就勒死谁，复苏后漫天绳索索命。黄金不受鬼力侵扰，用金箔裹住草绳便能将它封存带走。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='西郊仓库事件【鬼绳】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '航班鬼掐人事件【鬼手】· 探查','大昌市飞往大京市的夜航航班','C','夜航客舱有乘客被看不见的手掐住脖颈窒息，需登机查明源头并关押。','中','脖颈发紧先低头护喉；听见耳边低低数数立刻离座。',170,'巡航之后客舱灯暗下来，有乘客突然像被看不见的手掐住脖子，指缝间全是青紫指印。鬼手依附在座椅与阴影里，专挑松懈的乘客下手。有人在这一航班上将它关押，后来还把这只手与别的东西拼在了一起。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='航班鬼掐人事件【鬼手】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '九栋 301 室事件【人偶娃娃】· 探查','老城区九栋居民楼 301 室','C','301 室住户接连失踪，屋内一具人偶娃娃被反复锁进柜子却总换位置，需核实触媒与摧毁之法。','中','勿碰人偶的头发与衣物；锁进柜子后别再开门。',150,'301 室空置多年，有人误触了人偶娃娃的触媒，从此被它盯上。它会顺着门缝、衣柜、床底一点点靠近；夜里还会在柜子里唱童谣。唯有彻底破坏人偶本体，才能摆脱它。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='九栋 301 室事件【人偶娃娃】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '民国旧宅事件【鬼镜】· 探查','城南 · 民国旧宅地下收藏室','B','旧宅地窖立着一面民国大镜，镜中人影会自己行动，此前对镜留影者再未出来，需调查这具容器。','高','镜中倒影先动立刻背身；不要对着镜子数人。',300,'这面镜子并不只是灵异物品——它是民国时期驭鬼者用来关押厉鬼的容器。镜中封存着数道影子，它们记得自己死时的模样。想借镜复生，必须有人在外接应，代价是放出镜中的一只鬼。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='民国旧宅事件【鬼镜】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '大京市酒店事件【报纸鬼】· 探查','大京市 · 旧酒店 8 层档案室','B','酒店住客陆续忘记自己的姓名与亲属，只反复念叨一张不存在的报纸，需查清染血旧报纸来源。','高','勿读寻人启事；勿在报纸空白处签下名字。',320,'一份染血的旧报纸叠在档案室铁柜里，报头日期无法辨认。被它拓过脸的人，记忆会像铅字一样被重排。报纸鬼一直在找一张脸——千万别让自己的脸出现在版面上，更别在空白处签下名字。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='大京市酒店事件【报纸鬼】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '中山市事件【人头气球】· 探查','中山市 · 老城区夜空','A','中山市夜空飘起成片红气球，气球下吊着人形轮廓，有驭鬼者抬头后当场被带走，需查明规律。','极高','别抬头直视气球下的东西；细线缠上手腕别扯。',450,'红气球不是凶器，恰恰相反：它把厉鬼系住、吊离地面，飞得越高压得越稳。可它不认人——只要身上带着灵异气息，一经确认就会被当成厉鬼一起吊走。中山市上空已飘着上百只，没人知道它们要把什么带去哪里。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='中山市事件【人头气球】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '小春市荒岭事件【哭坟鬼】· 探查','小春市 · 荒岭坟场','A','荒岭坟场夜里传来成片哭声，靠近者跟着落泪而亡，需查清坟丘位置与哭声规律。','极高','听见哭声立刻背离声源走；别哭、别停留。',480,'荒岭坟场中央有一座新坟，孝衣白帽、白布遮脸的身影跪在坟前。哭声一起，周围人便跟着落泪，落泪者当场毙命。它没有鬼域，但哭声优先级极高，会先杀离它最近的活人，且人越多、空间越小，哭声叠得越快。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='小春市荒岭事件【哭坟鬼】· 探查');
INSERT INTO `gx_commission` (`title`,`location`,`risk_level`,`briefing`,`erosion_risk`,`risk_notes`,`reward_coins`,`dossier`)
SELECT '老城区寿衣铺事件【鬼衣】· 探查','老城区 · 福寿寿衣铺','B','寿衣铺橱窗里那套旧寿衣夜里会自己换位置，试穿者刀枪不入，数日后却成了铺里的新模特，需查封。','高','切莫试穿；已经穿上的别硬扒，先解左襟第三颗扣。',310,'老板说这套寿衣是老主顾生前定下的，没来得及取。穿上的人刀枪不入、水火不侵，可它每时每刻都在把活人往里「收」：先是怕冷，后是关节僵硬，最后脸色像纸扎。等它彻底收紧，宿主就成了新的鬼衣。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_commission` WHERE `title`='老城区寿衣铺事件【鬼衣】· 探查');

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
SELECT 'admin','历程','完成首次鬼域收容','依照规则封存了鬼绳，全员撤离。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_record` WHERE `username`='admin' AND `title`='完成首次鬼域收容');
INSERT INTO `gx_record` (`username`,`type`,`title`,`detail`)
SELECT 'admin','危机','第一次鬼化预警','侵蚀度一度冲到 47%，靠两枚锚点稳住。'
WHERE NOT EXISTS (SELECT 1 FROM `gx_record` WHERE `username`='admin' AND `title`='第一次鬼化预警');

-- 一条示范委托记录（历史）
INSERT INTO `gx_user_commission` (`username`,`commission_id`,`title`,`location`,`risk_level`,`outcome`)
SELECT 'admin',(SELECT `id` FROM `gx_commission` WHERE `title`='城东网吧 · 敲门录音'),'城东网吧 · 敲门录音','大昌市城东 · 逐日网吧','C','收容成功'
WHERE NOT EXISTS (SELECT 1 FROM `gx_user_commission` WHERE `username`='admin' AND `title`='城东网吧 · 敲门录音' AND `outcome`='收容成功');

-- ============================================================
-- 探索鬼域目录（三分区）
-- ============================================================
-- ---------- 可探索鬼域（2026-12-22 全部改为《神秘复苏》原著/同人事件，共 8 个） ----------
-- 先清掉旧版非原著鬼域（按旧名称删，删完即无匹配，可反复执行）
DELETE FROM `gx_realm` WHERE `code` IN ('R-01','R-02','R-03','R-04','R-05') AND `name` IN (
  '第七中学事件【朗读者】','金融大厦事件【打字者】','旧居民楼事件【门后客】',
  '长明公寓事件【窥灯者】','殡仪馆事件【守夜人】'
);
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-01','西郊仓库事件【鬼绳】','explore','C','🪢','大昌市西郊 · 废弃纺织仓库','夜里拖行的草绳与悬空的绳圈','游荡低阶诡异 ×2','仓库深处的绳垛夜里自己动了，一根打了死结的草绳垂在梁上打转，像在等谁的脖子。','听见绳索拖地声勿抬头；绳圈垂到头顶前滚出三米；被勒住别挣扎。','鬼绳可契约收服，属性血，可驱使草绳缚住目标一瞬。','诡币 · 规则笔记 · 血属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='西郊仓库事件【鬼绳】· 探查' LIMIT 1),10
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-01');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-02','航班事件【鬼手】','explore','C','✋','大昌市飞往大京市的夜航航班','看不见的手与脖颈上的青紫指印','游荡低阶诡异 ×2','巡航后客舱灯暗下，有人捂着脖子尖叫，指缝间全是青紫指印。','脖颈发紧先低头护喉；耳边传来数数声立刻离座；灯亮时别换座。','鬼手可契约，属性影，可隔空掐锁目标咽喉。','诡币 · 规则笔记 · 影属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='航班鬼掐人事件【鬼手】· 探查' LIMIT 1),20
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-02');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-03','九栋 301 室事件【人偶娃娃】','explore','C','🎎','老城区九栋居民楼 301 室','被锁进柜里还会自己换位置的人偶','游荡低阶诡异 ×1','301 室衣柜每晚传出木头碰撞声，打开柜门，人偶娃娃坐在里面，正朝你看。','别碰它的头发与衣物；锁进柜子后别再开门；童谣一响立刻离开。','人偶娃娃可契约，属性梦，能把人拖进它的童谣里。','诡币 · 线索笔记 · 梦属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='九栋 301 室事件【人偶娃娃】· 探查' LIMIT 1),30
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-03');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-04','民国旧宅事件【鬼镜】','explore','B','🪞','城南 · 民国旧宅地下收藏室','镜中自己会动的人影','游荡中阶诡异 ×2','地窖立着一面等身大镜，镜里的房间比现实多一扇门，门后站着人。','倒影先动立刻背身；镜中人多出来别数第二遍；别把手贴上镜面。','镜中鬼可契约，属性梦，能把人拖进镜面另一侧。','诡币 · 旧宅笔记 · 梦属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='民国旧宅事件【鬼镜】· 探查' LIMIT 1),40
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-04');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-05','大京市酒店事件【报纸鬼】','explore','B','📰','大京市 · 旧酒店 8 层档案室','铁柜里自己翻页的染血旧报纸','游荡中阶诡异 ×2','档案室的铁柜半夜传出翻页声，一份旧报纸摊在桌上，铅字正自己重排。','别看寻人启事；别在空白处签名；报纸自己翻页就扣住离开。','报纸鬼可契约，属性影，可短暂篡改目标记忆。','诡币 · 旧报纸残页 · 影属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='大京市酒店事件【报纸鬼】· 探查' LIMIT 1),50
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-05');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-17','中山市事件【人头气球】','explore','A','🎈','中山市 · 老城区夜空','吊着人形轮廓的红气球群','游荡高危诡异 ×3','夜色里成百上千只红气球浮在半空，细线那头连着听不清的呼吸声。','别抬头直视气球下的东西；收起身上的灵异气息装普通人；细线缠腕别扯。','人头气球可契约，属性时，能把目标短暂吊离地面压制。','诡币 · 高额回报 · 时属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='中山市事件【人头气球】· 探查' LIMIT 1),60
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-17');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-18','小春市荒岭事件【哭坟鬼】','explore','A','🕯️','小春市 · 荒岭坟场','孝衣白帽跪伏坟头的身影','游荡高危诡异 ×2','荒岭坟场尽头跪着穿孝衣的身影，白布遮脸，哭声一起整片坟场都跟着回响。','听见哭声立刻背离声源走；别哭别落泪；远离哭得最响的人。','哭坟鬼可契约，属性雾，遮脸布一响便压得目标泪流不止。','诡币 · 高额回报 · 雾属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='小春市荒岭事件【哭坟鬼】· 探查' LIMIT 1),70
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-18');
INSERT INTO `gx_realm` (`code`,`name`,`zone`,`risk_level`,`icon`,`location`,`ghost_desc`,`ghost_count`,`intro`,`rule_hint`,`contract_hint`,`reward_desc`,`commission_id`,`sort`)
SELECT 'R-19','老城区寿衣铺事件【鬼衣】','explore','B','🥻','老城区 · 福寿寿衣铺','橱窗里会自己换位置的玄色旧寿衣','游荡中阶诡异 ×1','寿衣铺橱窗里立着一套玄色旧寿衣，没人穿它，袖口却在夜里动了一下。','别试穿旧寿衣；穿上后别硬扒，先解左襟第三颗扣；听见夸合身立刻走。','鬼衣可契约，属性血，可披身挡下一次致命攻击。','诡币 · 寿衣铺旧账本 · 血属性契约机会',(SELECT `id` FROM `gx_commission` WHERE `title`='老城区寿衣铺事件【鬼衣】· 探查' LIMIT 1),80
WHERE NOT EXISTS (SELECT 1 FROM `gx_realm` WHERE `code`='R-19');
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

-- ---------- 鬼域档案补充字段（别名/类别/生还率/回报清单/危险度；幂等 UPDATE，新老库都生效） ----------
-- 可探索鬼域
UPDATE `gx_realm` SET `alias`='绳垛索命', `category`='民俗类 · 废弃纺织仓库', `danger`=32 WHERE `code`='R-01';
UPDATE `gx_realm` SET `alias`='机舱里的手', `category`='交通类 · 夜航客机', `danger`=34 WHERE `code`='R-02';
UPDATE `gx_realm` SET `alias`='衣柜娃娃', `category`='民居类 · 老式居民楼', `danger`=30 WHERE `code`='R-03';
UPDATE `gx_realm` SET `alias`='镜中多出的门', `category`='古宅类 · 民国地窖', `danger`=52 WHERE `code`='R-04';
UPDATE `gx_realm` SET `alias`='自己翻页的报纸', `category`='报刊类 · 酒店档案室', `danger`=54 WHERE `code`='R-05';
UPDATE `gx_realm` SET `alias`='红气球', `category`='都市类 · 老城夜空', `danger`=74 WHERE `code`='R-17';
UPDATE `gx_realm` SET `alias`='坟头孝衣', `category`='民俗类 · 荒岭坟场', `danger`=76 WHERE `code`='R-18';
UPDATE `gx_realm` SET `alias`='橱窗里的寿衣', `category`='民俗类 · 寿衣老铺', `danger`=56 WHERE `code`='R-19';
-- 中立区：鬼当铺
UPDATE `gx_realm` SET `alias`='长明巷柜台', `category`='中立类 · 两界之间', `danger`=60 WHERE `code`='R-06';
-- 禁忌高危鬼域（生还率 / 高额回报 / 危险度）
UPDATE `gx_realm` SET `alias`='七秒敲门声', `category`='校园类 · 第七高中', `survival_rate`='0.4%',
  `rewards`='一座被鬼域吞没的旧教学楼坐标|敲门鬼杀人规律的原始记载|S 级本源契约机会（近乎死局）', `danger`=96 WHERE `code`='R-07';
UPDATE `gx_realm` SET `alias`='十层鬼域', `category`='寺庙类 · 弘法寺地下', `survival_rate`='0.2%',
  `rewards`='鬼眼凝视的封存法|十层鬼域的层层构造图|S 级本源契约机会（近乎死局）', `danger`=98 WHERE `code`='R-08';
UPDATE `gx_realm` SET `alias`='影子里的无头人', `category`='都市类 · 富仁商场 / 黄岗村', `survival_rate`='0.3%',
  `rewards`='被吞噬者的能力残片|鬼影潜行规律的原始记载|S 级本源契约机会', `danger`=97 WHERE `code`='R-09';
UPDATE `gx_realm` SET `alias`='灵堂棺椁', `category`='村落类 · 黄岗村', `survival_rate`='0.5%',
  `rewards`='吞噬灵异碎片成长的法门|鬼差巡逻路线图|S 级本源契约机会', `danger`=95 WHERE `code`='R-10';
UPDATE `gx_realm` SET `alias`='六点熄灯', `category`='中立类 · 旧民国邮局', `survival_rate`='1.2%',
  `rewards`='寄往任意地址的一封信（仅一次）|一件被退回的「死信」|鬼邮局信使的规矩抄本', `danger`=90 WHERE `code`='R-11';
UPDATE `gx_realm` SET `alias`='画中世界', `category`='古宅类 · 桃源古宅', `survival_rate`='0.1%',
  `rewards`='画中一页（可带走的一小块鬼域）|一门失传的「入画」手段|画中傀儡的名单', `danger`=99 WHERE `code`='R-12';
UPDATE `gx_realm` SET `alias`='沉水棺椁', `category`='水域类 · 黑水湖', `survival_rate`='0.3%',
  `rewards`='湖底沉物（任取一件灵异物品）|「水鬼」杀人规则的原始记载|一封被湖水封存的旧信', `danger`=98 WHERE `code`='R-13';
UPDATE `gx_realm` SET `alias`='黑色阴霾', `category`='城市类 · 大昌市', `survival_rate`='0.2%',
  `rewards`='成形前的阴霾样本|饿死鬼标记与追声规律|S 级本源契约机会（近乎死局）', `danger`=99 WHERE `code`='R-14';
UPDATE `gx_realm` SET `alias`='无站班车', `category`='交通类 · 移动车厢', `survival_rate`='3.5%',
  `rewards`='一次跨鬼域通行资格|鬼公交的乘车守则|半张未到站的旧车票', `danger`=82 WHERE `code`='R-15';
UPDATE `gx_realm` SET `alias`='半张脸', `category`='村落类 · 陈家庄', `survival_rate`='0.4%',
  `rewards`='被削去一半的能力残片|半面尸照面规律|S 级本源契约机会', `danger`=97 WHERE `code`='R-16';

-- ============================================================
-- 鬼当铺·所求清单（提出所求 → 对等任务；价值越高任务越难）
-- ============================================================
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-01','镇魂鬼墨一锭','灵异物品','低','🖋️','书写镇魂符，驾驭时可稳定诡异、抵消反噬。','取墨','前往民国旧宅的鬼镜暗格取回一锭鬼墨，全程不得与镜中倒影对视。','D',60,2,8,'鬼当铺·镇魂鬼墨 ×1',10
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-01');
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-02','一条失踪者的线索','线索','中','🔎','指向某位失踪住户最后出现的时间与地点。','问诗','在九栋 301 室找到那本写满名字的日记，抄下其中写有名字的那一页。','C',120,4,14,'档案线索：失踪者下落',20
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-02');
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-03','一次契约契机','契机','高','🗝️','大幅提升下一次驾驭诡异的成功率，仅此一次。','替身','独自在寿衣铺的试衣间待到天亮，不得试穿任何一件寿衣。','A',300,8,24,'驭鬼契机：驾驭成功率 +40%（一次）',30
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-03');
INSERT INTO `gx_pawn_wish` (`code`,`name`,`category`,`value_level`,`icon`,`description`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`sort`)
SELECT 'W-04','王小明的研究手稿','灵异物品','极高','🧠','王小明关于灵异制衡与侵蚀压制的核心手稿残页。','雾中取物','潜入幽灵船的货舱取回沉在舱底的手稿，全程不得接过船舵、不得应答雾笛。','S',700,14,36,'王小明手稿：永久压制侵蚀增速',40
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_wish` WHERE `code`='W-04');


-- 老库同步：鬼当铺任务文案改为原著地点（按 code 更新，可反复执行）
UPDATE `gx_pawn_wish` SET `task_title`='取墨',`task_desc`='前往民国旧宅的鬼镜暗格取回一锭鬼墨，全程不得与镜中倒影对视。' WHERE `code`='W-01';
UPDATE `gx_pawn_wish` SET `task_title`='问诗',`task_desc`='在九栋 301 室找到那本写满名字的日记，抄下其中写有名字的那一页。' WHERE `code`='W-02';
UPDATE `gx_pawn_wish` SET `task_title`='替身',`task_desc`='独自在寿衣铺的试衣间待到天亮，不得试穿任何一件寿衣。' WHERE `code`='W-03';
UPDATE `gx_pawn_wish` SET `task_title`='雾中取物',`task_desc`='潜入幽灵船的货舱取回沉在舱底的手稿，全程不得接过船舵、不得应答雾笛。' WHERE `code`='W-04';
UPDATE `gx_pawn_trade` SET `task_title`='问诗',`task_desc`='在九栋 301 室找到那本写满名字的日记，抄下其中写有名字的那一页。' WHERE `wish_code`='W-02' AND `status`='待履约' AND `task_title`='问路';

-- 演示：admin 一笔待履约的鬼当铺交易（可在探索页直接体验履约/违约）
INSERT INTO `gx_pawn_trade` (`username`,`wish_code`,`wish_name`,`category`,`value_level`,`icon`,`task_title`,`task_desc`,`task_risk`,`coin_cost`,`erosion_cost`,`default_erosion`,`reward`,`status`)
SELECT 'admin','W-02','一条失踪者的线索','线索','中','🔎','问诗','在九栋 301 室找到那本写满名字的日记，抄下其中写有名字的那一页。','C',120,4,14,'档案线索：失踪者下落','待履约'
WHERE NOT EXISTS (SELECT 1 FROM `gx_pawn_trade` WHERE `username`='admin' AND `wish_code`='W-02' AND `status`='待履约');
