/*
 Navicat Premium Dump SQL

 Source Server         : test
 Source Server Type    : MySQL
 Source Server Version : 80039 (8.0.39)
 Source Host           : localhost:3306
 Source Schema         : login_db

 Target Server Type    : MySQL
 Target Server Version : 80039 (8.0.39)
 File Encoding         : 65001

 Date: 18/12/2026 17:00:17
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for admin_user
-- ----------------------------
DROP TABLE IF EXISTS `admin_user`;
CREATE TABLE `admin_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '后台登录账号',
  `password` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '密码，MD5 32 位十六进制存储',
  `display_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '后台显示名',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_admin_username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '后台管理员账号' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of admin_user
-- ----------------------------
INSERT INTO `admin_user` VALUES (1, 'admin', 'e10adc3949ba59abbe56e057f20f883e', '天魔门执事', '2026-12-18 15:37:11', '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for category
-- ----------------------------
DROP TABLE IF EXISTS `category`;
CREATE TABLE `category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类名称',
  `parent_id` bigint NOT NULL DEFAULT 0 COMMENT '父分类 id，0 表示顶级',
  `level` int NOT NULL DEFAULT 1 COMMENT '层级：1 顶级 / 2 二级 / 3 三级...',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序值，越小越靠前',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '图标（emoji）',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '分类描述',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 23 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '首页分级分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of category
-- ----------------------------
INSERT INTO `category` VALUES (1, '功法', 0, 1, 1, '📜', '诸天功法，皆可习练', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (2, '秘境', 0, 1, 2, '🗺️', '无尽秘境，待你开辟', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (3, '丹药', 0, 1, 3, '⚗️', '逆天改命之丹', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (4, '法宝', 0, 1, 4, '🗡️', '神兵利器，掌中乾坤', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (5, '灵兽', 0, 1, 5, '🐉', '万兽臣服，皆入麾下', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (6, '典籍', 0, 1, 6, '📖', '万载传承，尽数收录', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (8, '炼体功法', 1, 2, 1, '💪', '淬体炼骨，根基之道', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (9, '心法口诀', 1, 2, 2, '🧘', '凝聚灵力，运转周天', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (10, '上古秘境', 2, 2, 1, '🗿', '洪荒遗地，机缘无数', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (11, '幻境试炼', 2, 2, 2, '🌫️', '心魔考验，突破之地', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (12, '回春丹', 3, 2, 1, '🌿', '疗伤圣药', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (13, '破境丹', 3, 2, 2, '⚡', '助修士破除瓶颈', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (14, '攻击法宝', 4, 2, 1, '⚔️', '斩敌破阵', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (15, '防御法宝', 4, 2, 2, '🛡️', '护体保命', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (16, '飞行灵兽', 5, 2, 1, '🦅', '翱翔九天', '2026-12-18 15:37:11');
INSERT INTO `category` VALUES (17, '守护灵兽', 5, 2, 2, '🐺', '忠心护主', '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for content_item
-- ----------------------------
DROP TABLE IF EXISTS `content_item`;
CREATE TABLE `content_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '标题',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '简介',
  `category_id` bigint NOT NULL COMMENT '所属分类 id（可为任意层级分类）',
  `grade` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '品阶（天阶/地阶/玄阶/黄阶等）',
  `required_contribution` bigint NOT NULL DEFAULT 0 COMMENT '参悟所需贡献值（仅功法类 > 0）',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '图标（emoji，展示用）',
  `view_count` bigint NOT NULL DEFAULT 0 COMMENT '浏览量',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1 上架 / 0 下架',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_title`(`title` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 249 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '首页内容条目表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of content_item
-- ----------------------------
INSERT INTO `content_item` VALUES (1, '魔宗起居注', '历代宗主手札，藏着宗门最大的秘密', 6, '地阶', 0, '📖', 6100, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (2, '九转玄冥体', '以魔气淬体的无上炼体法，肉身可撼山岳', 8, '地阶', 1500, '💪', 8600, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (3, '化神诀残卷', '残缺的上古化神法门，参悟者寥寥', 9, '玄阶', 600, '📜', 3900, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (4, '吞天魔功', '上古魔宗镇宗功法，吞纳天地灵气化为己用', 9, '天阶', 3000, '📜', 9999, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (5, '幽冥血海秘境', '上古魔神陨落之地，遍地机缘亦遍地杀机', 10, '天阶', 2000, '🗿', 9200, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (6, '心魔幻阵', '闯过者道心通明，闯不过者道基尽毁', 11, '玄阶', 400, '🌫️', 7300, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (7, '九转还魂丹', '传说可令陨落修士重生的禁忌丹药', 12, '天阶', 0, '🌿', 8800, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (8, '破境丹', '卡境界者的福音，一枚可搏一次突破契机', 13, '地阶', 0, '⚡', 6500, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (9, '诛仙魔剑', '饮血万千的魔道至宝，出鞘必见血', 14, '天阶', 0, '⚔️', 9998, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (10, '玄武宝甲', '取上古玄武甲壳炼制，刀枪不入', 15, '地阶', 0, '🛡️', 5400, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (11, '赤炎火凤', '南明离火所化，可载人日行十万八千里', 16, '天阶', 0, '🦅', 7700, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (12, '啸月天狼', '月圆之夜战力翻倍的忠勇灵兽', 17, '玄阶', 0, '🐺', 4800, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (16, '金刚不坏身', '以周身三百六十骨节为炉，日夜锤打，皮肉如金石，刀斧难伤分毫。', 8, '天阶', 0, '🗿', 9120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (17, '血煞炼骨术', '引凶兽精血入骨，骨中生煞，一击可碎山门。然煞气反噬，心如擂鼓。', 8, '地阶', 0, '🩸', 7840, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (18, '春雷淬身诀', '每岁惊蛰引天雷淬体，痛极则生，九淬之后血肉自生雷纹。', 8, '玄阶', 0, '⚡', 6210, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (19, '不周山印', '以身作山，重逾万钧，气机一动便压塌一方天地。', 8, '天阶', 0, '⛰️', 8760, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (20, '玄龟息法', '吞吐迟缓如龟，可闭气三月不死，肉身生鳞，万毒不侵。', 8, '黄阶', 0, '🐢', 4320, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (21, '焚身决', '以真火自焚其身，焚去凡胎浊骨，浴火一遭，胜修十年苦功。', 8, '玄阶', 0, '🔥', 5680, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (22, '冰魄寒体', '久居极北寒渊，以身饲冰，血凝成霜，举手投足皆是万里冰封。', 8, '地阶', 0, '❄️', 7010, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (23, '万木回春体', '借草木生机淬体，断肢可续，重伤自愈，唯惧烈火焚林。', 8, '黄阶', 0, '🌿', 3890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (24, '修罗战体', '以杀养体，每斩一敌肉躯便厚重一分，杀满千敌可徒手撕蛟。', 8, '天阶', 0, '🗡️', 9450, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (25, '紫府真形', '观想紫府神宫，将肉身炼作道场，内蕴一方小世界，坚不可摧。', 8, '地阶', 0, '🔮', 7260, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (26, '龙象大力诀', '每日子时扛石磨骨，积九牛二虎之力于双臂，力可撼岳。', 8, '玄阶', 0, '🐘', 5480, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (27, '枯荣禅体', '一念枯、一念荣，枯时如朽木可受万击，荣时生机暴涨还以重拳。', 8, '地阶', 0, '🍂', 6730, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (31, '太虚周天诀', '一念引气走周天，三百六十窍窍窍皆通，吐纳之间自成天地。', 9, '天阶', 0, '🌀', 9340, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (32, '清心明性经', '魔宗弟子入门第一课，斩杂念、定道心，心魔不生则万法可修。', 9, '黄阶', 0, '🪷', 4120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (33, '紫气东来诀', '寅时面东而坐，纳第一缕紫气入丹田，修至圆满则气血如朝霞。', 9, '地阶', 0, '🌅', 7680, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (34, '九幽噬灵法', '以神魂为钩，吞噬残魂补己身，神识远胜同阶，然夜夜闻哭声。', 9, '天阶', 0, '👁️', 8890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (35, '无相真空咒', '心中无一物，万法皆是空。敌之神通落于身上，如投石入水。', 9, '玄阶', 0, '🕳️', 5970, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (36, '两仪归元诀', '阴阳二气交抱轮转，攻守一体，动若奔雷，静若古井。', 9, '地阶', 0, '☯️', 7420, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (37, '燃灯续命篇', '以自身寿元为薪，点燃一盏心灯，灯不灭则命不绝。', 9, '玄阶', 0, '🕯️', 5630, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (38, '万象归心图', '观想三千世界尽入方寸，神识铺开可察方圆百里草木之动。', 9, '玄阶', 0, '🌌', 6080, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (39, '北冥蓄灵诀', '气海如北冥之渊，蓄灵十倍于常修，久战不竭。', 9, '地阶', 0, '🌊', 7150, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (40, '一念千年诀', '识海自成一界，外界一瞬，识海已参悟千载，闭关破境之神物。', 9, '天阶', 0, '⏳', 9010, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (41, '寒潭静照法', '心如寒潭映月，照见己身诸般妄念，妄念一散，灵台自清。', 9, '玄阶', 0, '🌙', 5340, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (42, '劫火焚心经', '每夜观想劫火焚心，焚去怯懦，此后临阵不惧、赴死不退。', 9, '地阶', 0, '🔥', 6890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (46, '不周山墟', '天柱折处，残峰悬空，山腹藏有上古神魔断骨，机缘与杀机并存。', 10, '天阶', 0, '⛰️', 9560, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (47, '归墟海眼', '万水归流之尽头，海水倒灌天穹，深处可闻先民钟鸣。', 10, '天阶', 0, '🌊', 9280, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (48, '枯骨荒原', '白骨堆积成丘，风过如万人低语，昼夜颠倒，尸傀游荡。', 10, '玄阶', 0, '🦴', 6340, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (49, '昆仑遗宫', '雪线之上的白玉宫阙，门前立无面石像，擅入者皆成石俑。', 10, '地阶', 0, '🏯', 8120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (50, '落星谷', '千年前天外陨星坠此，谷中石皆有星纹，触之可窥一线天机。', 10, '玄阶', 0, '☄️', 5820, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (51, '幽冥鬼市', '子时方现的街市，鬼商贩卖活人不敢要的东西，只收寿元。', 10, '地阶', 0, '🏮', 7630, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (52, '万剑坟场', '上古剑修尽殁于此，残剑插地如林，剑气未散，日夜铮鸣。', 10, '天阶', 0, '⚔️', 9740, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (53, '沉舟海窟', '千艘古船沉于海底，船中货物保存如新，唯无人敢取。', 10, '玄阶', 0, '🚢', 5980, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (54, '雷泽古林', '古木参天皆被雷火焚成焦炭，每逢雨夜雷声复起。', 10, '地阶', 0, '🌩️', 7180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (55, '血月荒祠', '每三十年血月临空，祠堂自开，祭品便是闯入者。', 10, '天阶', 0, '🌕', 8920, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (56, '镜湖倒影界', '湖面映出的世界，与真实世界镜像颠倒，入者易迷失归途。', 10, '玄阶', 0, '🪞', 6150, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (57, '天梯石阶', '九万九千级石阶通往云端，每一级都记着一位陨落者的名字。', 10, '地阶', 0, '🪜', 7840, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (61, '九重问心阶', '一阶一问，九问九答，答不出的问题会化作利刃割开记忆。', 11, '地阶', 0, '🪜', 7560, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (62, '镜中己身', '与另一个自己交手，他知晓你所有招式的破绽——因为他就是你。', 11, '天阶', 0, '🪞', 9030, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (63, '黄粱一梦阵', '入阵即过完一生，醒来不过半炷香，然九成人不愿醒。', 11, '地阶', 0, '💭', 7840, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (64, '七情困锁', '喜、怒、忧、思、悲、恐、惊各成一关，破一关割一情。', 11, '玄阶', 0, '🎭', 6420, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (65, '无相试心台', '台上无物，唯有一面空镜，照出的不是你，而是你想要成为的人。', 11, '天阶', 0, '🔮', 8760, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (66, '血池炼魂场', '魂魄入血池反复煎熬，熬得住则神识凝如实质。', 11, '地阶', 0, '🩸', 7310, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (67, '百鬼夜行图', '画中百鬼齐出，需在画中活过一夜，鸡鸣方能脱身。', 11, '玄阶', 0, '👻', 5980, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (68, '枯井回声境', '向井中呼喊，回应你的声音会说出你此生最不堪的往事。', 11, '黄阶', 0, '🕳️', 4270, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (69, '轮回九世劫', '九世轮回，世世横死，第九世若仍执剑，方见真我。', 11, '天阶', 0, '⏳', 9180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (70, '寒冰绝念关', '心跳一停，幻境自破；心若不静，先冻住的是自己。', 11, '玄阶', 0, '❄️', 6150, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (71, '万念俱灰台', '所有念想被抽走的一瞬，便是破境之机，亦是道消之始。', 11, '地阶', 0, '🌑', 7420, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (76, '大回春丹', '断肢可续、五脏可补，疗伤圣药，一枚值一座小宗门。', 12, '地阶', 0, '💊', 8320, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (77, '小还丹', '散修囊中常备之物，止血生肌，服之立见效。', 12, '黄阶', 0, '🟡', 4890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (78, '复脉养元丹', '重伤垂危者服之，脉象先稳，元气后补，为疗伤争取三日。', 12, '玄阶', 0, '🫀', 6740, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (79, '碧灵清心丸', '解百毒、清心火，走火入魔初起服之，可将魔念压回识海。', 12, '地阶', 0, '🟢', 7480, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (80, '续命金丹', '以百年寿元为丹引，为将死之人续命一年，一年之内不可再服。', 12, '天阶', 0, '⚜️', 8940, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (81, '洗髓还元丹', '洗去体内丹毒与旧伤根，服后如获新生，然过程痛不欲生。', 12, '地阶', 0, '🫧', 7820, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (82, '止血散', '最寻常的疗伤之药，碾碎敷于伤口，血即止住。', 12, '黄阶', 0, '🧂', 4120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (83, '固本培元丹', '体虚气弱者服之，如以温汤灌田，三日之内气力自复。', 12, '玄阶', 0, '🌾', 5960, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (84, '回天造化丹', '只要一息尚存，便可从鬼门关拉回半条命，炼成者寥寥。', 12, '天阶', 0, '✨', 9180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (85, '养血生肌丹', '失血过多者之福音，服后三日便可再战。', 12, '玄阶', 0, '🩸', 6210, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (86, '百草敷元膏', '非丹而是膏，涂于伤处，草木生机自皮肤渗入经脉。', 12, '黄阶', 0, '🌱', 3870, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (91, '冲虚丹', '助筑基后期冲破虚境，服后三日经脉如鼓胀，慎用。', 13, '玄阶', 0, '🌀', 7140, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (92, '化神引', '引动神魂蜕变之丹，服之者十有其三神魂崩散，余者化神。', 13, '天阶', 0, '👁️', 9260, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (93, '凝金丹', '将散乱灵力凝为一颗金丹，金丹既成，寿元再增三百。', 13, '地阶', 0, '🟡', 8140, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (94, '凿壁丹', '如凿壁透光，专为瓶颈如铁壁者所炼，一凿即通。', 13, '玄阶', 0, '🔨', 6320, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (95, '洗尘丹', '洗去修行途中积下的杂浊之气，为下一次破境清场。', 13, '黄阶', 0, '💧', 4380, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (96, '九窍通明丹', '服后九窍俱开，灵气往来无碍，破境成功率增三成。', 13, '地阶', 0, '🕳️', 7680, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (97, '渡劫护心丹', '天劫临头前服下，可护住心脉不被劫雷震碎。', 13, '天阶', 0, '🌩️', 8940, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (98, '破妄丹', '破除心中妄念与自我设限，副作用是三日之内口吐真言。', 13, '玄阶', 0, '🪞', 5870, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (99, '固境丹', '境界初成时服之，可将新生境界夯实，免跌落之虞。', 13, '地阶', 0, '🏔️', 7210, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (100, '引灵丹', '以丹力牵引外灵入体，为筑基之人铺第一级台阶。', 13, '黄阶', 0, '🌬️', 4050, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (101, '魂契丹', '以自身一缕神魂为契，换取一次强行冲关的机会。', 13, '天阶', 0, '🔗', 8760, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (106, '斩月弯刀', '刀光如新月一线，斩出时无声无息，敌人往往先倒后闻声。', 14, '地阶', 0, '🌙', 8360, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (107, '九幽噬魂幡', '幡动则百鬼出，吞噬敌之神魂，为魔宗镇派重器。', 14, '天阶', 0, '🏴', 9120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (108, '裂山锤', '一锤落下山崩地裂，重而不失准，力修最爱。', 14, '玄阶', 0, '🔨', 6240, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (109, '血饮枪', '枪尖饮血则愈利，一场大战之后枪身赤红如烙铁。', 14, '地阶', 0, '🔱', 7530, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (110, '青莲剑', '剑身刻莲纹，出剑气成莲华，清正而不容邪祟。', 14, '天阶', 0, '🪷', 8740, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (111, '夺魂钉', '七枚一套，钉入则锁魂，离体则魂散，防不胜防。', 14, '玄阶', 0, '📌', 6080, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (112, '落雷锥', '掷出引天雷附于锥身，专破护身结界。', 14, '地阶', 0, '⚡', 7280, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (113, '缚龙索', '上古缚龙之索，越是挣扎勒得越紧，捆人亦捆兽。', 14, '地阶', 0, '🪢', 6950, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (114, '焚天扇', '一扇起风、二扇生火、三扇燎野，非大能不可轻挥。', 14, '天阶', 0, '🪭', 8620, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (115, '铁骨鞭', '以妖骨节节串成，抽人不见血，伤在筋骨与神魂。', 14, '玄阶', 0, '🦴', 5470, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (116, '飞蝗针', '一次可散出三百六十枚细针，蚁多咬死象。', 14, '黄阶', 0, '📍', 4260, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (121, '太虚玄光罩', '罩起如琉璃，可挡三次同阶全力一击，三次之后自碎。', 15, '天阶', 0, '🔵', 8940, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (122, '金刚护心镜', '贴于胸前者，可卸三成力于身外，唯惧背后偷袭。', 15, '玄阶', 0, '🪞', 6470, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (123, '九幽尸衣', '以千年尸茧织成，刀剑不穿、火烧不烂，着之者气息如死人。', 15, '地阶', 0, '👘', 7360, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (124, '缠丝软甲', '千根蚕丝缠成，轻若无物，贴身可挡暗器与流矢。', 15, '黄阶', 0, '🕸️', 4590, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (125, '山河盾', '盾上刻山河地理，受击时万里山川共担其力。', 15, '天阶', 0, '🏔️', 9180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (126, '寒玉障壁', '掷出成障，寒气凝壁，破之需三击同处。', 15, '玄阶', 0, '❄️', 6080, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (127, '不动明王钟', '钟起声波成域，域中万法皆缓三分，攻守两用。', 15, '地阶', 0, '🔔', 7590, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (128, '替身符偶', '刻主人生辰的木偶，替主人受一次死击即成齑粉。', 15, '玄阶', 0, '🎎', 6830, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (129, '紫金钵盂', '钵口朝天可罩自身，水火不侵，唯行动迟缓。', 15, '地阶', 0, '🍚', 7040, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (130, '血魂护主牌', '以心头血养之，主人垂危时自动挡下致命一击。', 15, '天阶', 0, '🩸', 8860, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (131, '藤甲护身', '山藤老根编成，箭矢难入，然遇火即焚，需谨慎。', 15, '黄阶', 0, '🌿', 3720, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (136, '玄冰白鹤', '自极北寒渊来，双翼展开可凝云成冰，飞行无声。', 16, '地阶', 0, '🕊️', 7280, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (137, '幽冥蝠王', '夜行如影，散播阴气遮蔽天光，最宜潜行潜入。', 16, '玄阶', 0, '🦇', 6340, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (138, '金翅大鹏', '一翅九万里，振翅可起飓风，非大能者镇不住其性。', 16, '天阶', 0, '🦅', 9660, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (139, '云纹青鸾', '青鸾过处云雾自生，可藏行迹，性情温顺通人意。', 16, '地阶', 0, '🪶', 7690, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (140, '赤鬃焰马', '踏火而行，四蹄过处留一串燃痕，奔行百里不歇。', 16, '玄阶', 0, '🐎', 5870, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (141, '雷翼飞蛟', '生双翼，御雷而行，落雷之处焦土遍野。', 16, '天阶', 0, '🐉', 9210, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (142, '纸鹤灵', '符纸所折，载人不足百斤，然价廉易得，散修最爱。', 16, '黄阶', 0, '📃', 3920, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (143, '紫翼天蝠', '翼生紫纹，飞行时周身紫雾弥漫，可迷敌目。', 16, '玄阶', 0, '🦇', 5610, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (144, '风隼', '身小而疾，御之者如乘风，传讯千里可日还。', 16, '黄阶', 0, '🦅', 4180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (151, '玄甲铁犀', '皮坚如铁，横身一挡可替主人受三击，性慢而忠。', 17, '地阶', 0, '🦏', 7140, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (152, '九尾天狐', '狐尾每增一尾便多一幻术，护主时以幻遮身，以媚惑敌。', 17, '天阶', 0, '🦊', 9370, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (153, '石胎守卫', '以山石封神魂而成，不眠不休守在洞府门口三百载。', 17, '地阶', 0, '🗿', 7460, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (154, '赤眼蛟蜥', '两眼赤红如灯，能吐毒雾成墙，护主时全身鳞甲炸立。', 17, '玄阶', 0, '🦎', 6180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (155, '千年树妖', '根须盘地，可自地底缚敌，护院最是牢靠。', 17, '地阶', 0, '🌳', 6890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (156, '白骨犬', '枯骨所化，不知痛、不畏死，主人一声令下便冲阵。', 17, '黄阶', 0, '🐕', 4260, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (157, '玄龟老祖', '背负玄甲，寿逾万年，护身结界可抵元婴一击。', 17, '天阶', 0, '🐢', 9050, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (158, '墨麒麟', '无角之麟，气息厚重压场，邪祟见之不敢近。', 17, '天阶', 0, '🐐', 8940, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (159, '照影猫', '九命之猫，能窥人心念，主人遇险前必先炸毛。', 17, '黄阶', 0, '🐈', 3970, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (160, '铁背苍猿', '臂能举鼎，护主时挡在最前，挨打愈多怒气愈盛。', 17, '玄阶', 0, '🦍', 5640, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (166, '万法源流考', '考证诸天功法源流，一册在手，可辨天下功法之根脚。', 6, '天阶', 0, '📚', 8860, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (167, '山河地理志', '记载九州灵脉、秘境、灵材产地，行商修士必备。', 6, '玄阶', 0, '🗺️', 6410, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (168, '百炼丹方集', '丹修手抄药方八百余则，多处批注：此方慎用。', 6, '地阶', 0, '⚗️', 7730, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (169, '神兵谱', '录古今法宝名器，附其铸造者之辛酸旧事。', 6, '地阶', 0, '🗡️', 7560, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (170, '上古神魔录', '录神魔之战始末，读之者常于梦中见血。', 6, '天阶', 0, '👁️', 9180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (171, '灵兽驯养经', '自筑基期至化神期的驯兽之法，附灵兽脾性一览。', 6, '玄阶', 0, '🐾', 5980, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (172, '阵道真解', '三百六十阵图详解，破阵者当先识阵。', 6, '地阶', 0, '🕸️', 7090, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (173, '星象推演录', '以星轨推演大劫之期，无人敢信，又无人敢不看。', 6, '玄阶', 0, '🌟', 6230, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (174, '残卷·太初篇', '仅余七页，却引得三派为此血战一场。', 6, '天阶', 0, '📜', 9410, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (175, '草木灵材典', '录天下灵草三千种，附图辨真伪，采药人赖此活命。', 6, '黄阶', 0, '🌱', 4120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (181, '桃都山', '山有大桃木盘曲三千里，上栖金鸡，日出则天下鸡皆鸣。', 10, '地阶', 0, '🍑', 6890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (182, '焚天火域', '地火奔涌不熄，火中藏有火灵，浴火炼器者视之为宝地。', 10, '玄阶', 0, '🌋', 6050, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (183, '九幽黄泉渡', '黄泉之上无舟自渡，渡口舟子只问一句：可悔？', 10, '天阶', 0, '⛵', 9170, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (184, '听雨古城', '城郭犹在，人皆不见，唯雨声终年不歇，雨落处碑文自现。', 10, '黄阶', 0, '🌧️', 4460, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (185, '星陨海沟', '海沟深不见底，陨星沉眠于此，每逢月圆泛出幽光如潮。', 10, '地阶', 0, '🌌', 7210, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (188, '七情幻界', '喜、怒、忧、思、悲、恐、惊轮番加身，能守一情不动者，方出此境。', 11, '地阶', 0, '🎭', 8310, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (189, '镜花水月阵', '所见皆为倒影，所击皆为镜面，破阵之钥从来不在手中。', 11, '玄阶', 0, '🪞', 6120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (190, '千世轮回劫', '一入此境历千世生死，每世皆忘前尘，能于第三世自悟者万中无一。', 11, '天阶', 0, '🕸️', 9380, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (191, '无间杀阵', '四面八方皆杀机，不得停、不得退，唯有向前斩出一条血路。', 11, '地阶', 0, '🗡️', 7890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (192, '问心桥', '桥长九丈，每行一步便问一桩旧事，答错则坠入忘川。', 11, '黄阶', 0, '🌉', 4570, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (193, '芥子须弥境', '入一微尘而见万里山河，出时外界不过一炷香，识海却已苍老。', 11, '地阶', 0, '🔍', 7060, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (194, '无相幻阵', '此阵不设形、不设声，闯入者所见所闻皆是自己最怕之物。', 11, '玄阶', 0, '🕳️', 6430, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (195, '落子天元局', '以自身为棋子入局对弈，对手是阵灵，输一子则少一年寿元。', 11, '天阶', 0, '♟️', 9050, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (196, '无常梦乡', '梦中富贵荣华、妻儿绕膝，醒来方知身已过期三日。', 11, '黄阶', 0, '🌙', 4180, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (197, '千机傀儡廊', '廊中傀儡皆按上古宗师招式出手，过廊可尽习百家之技。', 11, '玄阶', 0, '🎎', 6790, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (198, '倒悬天梯', '天梯倒挂于虚空，上一步便少一寸修为，登顶者修为散尽却道心圆成。', 11, '地阶', 0, '🪜', 7320, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (199, '一梦浮生阁', '于阁中睡一觉，醒来或已顿悟，或已白发。', 11, '玄阶', 0, '🛏️', 5560, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (203, '生骨续脉丹', '断骨可接，经脉可续，服后三日痛如千万蚁行，此后行动如初。', 12, '地阶', 0, '🦴', 7340, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (204, '青囊回春散', '医修随身之物，撒于伤口知痛即止血，不知痛者已是无救。', 12, '黄阶', 0, '🌿', 4980, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (205, '百毒化清丸', '万毒攻心时服之，可将毒素尽数逼入足底，七日不得行路。', 12, '玄阶', 0, '🫧', 6170, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (206, '雪魄凝神丹', '寒渊雪莲炼成，神魂飘摇时含之，识海如落雪般静定。', 12, '地阶', 0, '❄️', 7560, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (207, '龙血生肌膏', '取蛟龙心头血调膏，刀伤剑创一夜可愈，唯留赤纹如龙鳞。', 12, '玄阶', 0, '🩸', 6620, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (208, '回天再造丹', '肉白骨、起沉疴，然服之者须以三成修为相偿。', 12, '天阶', 0, '✨', 9140, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (209, '清心莲子羹', '丹药中难得的温和之物，服之可解药毒、安六神。', 12, '黄阶', 0, '🪷', 3610, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (210, '不灭金身丹', '服后皮肉生金纹，十息之内外伤不侵，唯惧内伤。', 12, '地阶', 0, '🛡️', 7130, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (211, '续命灯芯丸', '以灯芯草裹寿元为丸，重创垂死者可再争一炷香。', 12, '玄阶', 0, '🕯️', 5890, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (212, '鹿茸养元丹', '温养气血，久病体虚者服之，面色自红润如少年。', 12, '黄阶', 0, '🦌', 3860, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (213, '九幽止血散', '魔宗行军常备，血涌如泉者一撒即止，唯药性霸道，用之者夜半怕冷。', 12, '玄阶', 0, '🩹', 5420, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (218, '冲关破境丹', '瓶颈将破未破时服之，一念冲关，成则登堂，败则道基受损。', 13, '地阶', 0, '⚡', 8060, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (219, '洗髓易骨丹', '褪去凡胎浊骨，脱胎换骨一回，痛彻骨髓，此后修行一日千里。', 13, '天阶', 0, '🦴', 8970, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (220, '紫府开窍丹', '神识蒙昧者服之，可强开紫府一窍，从此所见天地清明三分。', 13, '地阶', 0, '🔮', 7280, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (221, '燃血冲霄丹', '燃烧精血换取一时疯涨的灵力，境界可越一级，代价是十年寿数。', 13, '玄阶', 0, '🩸', 6540, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (222, '金丹化纹丹', '金丹将凝者服之，可于丹上烙下一道天纹，威能陡增。', 13, '天阶', 0, '🌕', 8690, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (223, '心魔破障丹', '专克突破时的心魔，服之心如铁石，唯余一念。', 13, '玄阶', 0, '🪨', 5980, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (224, '悟道菩提子', '菩提树下结子，含于舌下入定，顿悟之机比苦修多出七分。', 13, '地阶', 0, '🌳', 7610, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (225, '筑基固本丸', '筑基期弟子常备，可稳固根基，减三成走火入魔之险。', 13, '黄阶', 0, '🪷', 4350, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (226, '淬灵散', '碎灵玉为粉，服之如灌灵泉，一夜涨百日之功，然根基虚浮。', 13, '黄阶', 0, '💠', 3970, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (227, '九转归元丹', '九次炼化九次弃之，最后一炉只余一枚，服之境界归元圆满。', 13, '天阶', 0, '♻️', 9250, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (228, '天河灌顶丹', '服之如天河倒灌泥丸宫，灵力暴涨三成，过则伤经脉。', 13, '地阶', 0, '💧', 7040, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (229, '枯木逢春丹', '道基崩损者服之，可将残基重凝，然十年内不可再进境。', 13, '玄阶', 0, '🌱', 5680, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (233, '噬魂血刀', '刀身以万人血祭而成，每斩一人便长一线，握刀者耳畔常闻低语。', 14, '天阶', 0, '🗡️', 9620, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (234, '九幽冥火幡', '幡起幽火漫天，火不燃皮肉，专烧神魂，中者不觉痛便已魂灭。', 14, '天阶', 0, '🔥', 8830, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (235, '断岳重剑', '剑宽三尺、重八千斤，一剑落下山岳为开，唯需炼体有成者方可执。', 14, '地阶', 0, '⚔️', 7590, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (236, '摄魂钉', '三寸乌钉，打入眉心可摄人神魂，钉在墙上便能审其所知。', 14, '玄阶', 0, '📌', 6340, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (237, '千机弩', '一次上弦三十六矢，矢出如雨，淬毒之物更难防。', 14, '黄阶', 0, '🏹', 4870, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (238, '焚天印', '印成之时天火降世，落印之处方圆百丈化为焦土。', 14, '天阶', 0, '🔺', 9310, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (239, '寒螭鞭', '蛟筋所制，鞭出带霜，抽中者伤口即刻冻裂如瓷器。', 14, '地阶', 0, '🐍', 7120, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (240, '破军枪', '枪有杀气，愈战愈烈，破军之名取其一往无回。', 14, '地阶', 0, '🔱', 7860, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (241, '落魂铃', '轻摇一声人心神恍惚，三摇人魂不归，故魔宗弟子慎用。', 14, '玄阶', 0, '🔔', 6580, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (242, '斩月飞轮', '月牙双轮回旋，出必见血，入则回掌，最难缠的杀器。', 14, '玄阶', 0, '🌗', 6040, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (243, '血煞屠戮剑', '剑饮其主之血方肯出鞘，愈伤愈狠，与主共生共死。', 14, '天阶', 0, '🩸', 9480, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (244, '灵蜂针囊', '囊中养有千只灵蜂针，一放则如群蜂扑人，最难躲闪。', 14, '黄阶', 0, '🐝', 4230, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `content_item` VALUES (248, '宗门戒律录', '铁律三百条，首条曰：不得欺师灭祖。', 6, '黄阶', 0, '📕', 4380, 1, '2026-12-18 15:37:11', '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for cultivation_log
-- ----------------------------
DROP TABLE IF EXISTS `cultivation_log`;
CREATE TABLE `cultivation_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '修炼人（关联 user.username）',
  `method_key` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '法门标识：mogu/xuedan/xueji/duoshe/tuntian',
  `method_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '法门名快照',
  `outcome` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '结果：great 大成 / good 小成 / backlash 反噬',
  `delta` bigint NOT NULL DEFAULT 0 COMMENT '本次修为增减（负数为反噬）',
  `cost_stones` bigint NOT NULL DEFAULT 0 COMMENT '消耗灵石',
  `cost_contribution` bigint NOT NULL DEFAULT 0 COMMENT '消耗贡献值',
  `story` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '修炼异象文案',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '修炼时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_cl_user`(`username` ASC) USING BTREE,
  INDEX `idx_cl_method`(`username` ASC, `method_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '魔功殿·修炼记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of cultivation_log
-- ----------------------------

-- ----------------------------
-- Table structure for forum_income
-- ----------------------------
DROP TABLE IF EXISTS `forum_income`;
CREATE TABLE `forum_income`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '收益人',
  `stones` bigint NOT NULL DEFAULT 0 COMMENT '灵石收益',
  `contribution` bigint NOT NULL DEFAULT 0 COMMENT '贡献值收益',
  `source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '来源：incense 香火分成',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入账时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_fi_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '血辩台·帖主分成账本' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of forum_income
-- ----------------------------

-- ----------------------------
-- Table structure for forum_like
-- ----------------------------
DROP TABLE IF EXISTS `forum_like`;
CREATE TABLE `forum_like`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `post_id` bigint NOT NULL COMMENT '帖子 id（forum_post.id）',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '动作发起人',
  `action` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '动作：incense 香火供奉 / counter 驳道',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '动作时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_fl_post_user_action`(`post_id` ASC, `username` ASC, `action` ASC) USING BTREE,
  INDEX `idx_fl_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '血辩台·动作记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of forum_like
-- ----------------------------

-- ----------------------------
-- Table structure for forum_post
-- ----------------------------
DROP TABLE IF EXISTS `forum_post`;
CREATE TABLE `forum_post`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `author` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '发帖人',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '帖名',
  `content` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '正文',
  `views` bigint NOT NULL DEFAULT 0 COMMENT '围观量',
  `likes` bigint NOT NULL DEFAULT 0 COMMENT '道心相印（点赞）',
  `counters` bigint NOT NULL DEFAULT 0 COMMENT '被驳次数（血辩台驳道）',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1 显示 / 0 屏蔽',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发帖时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_post_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '论道帖' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of forum_post
-- ----------------------------
INSERT INTO `forum_post` VALUES (1, '血无常', '【置顶】宗门戒律第一条：不得欺师灭祖', '戒律三百条，此为第一条。违者：废修为、逐出宗门、追杀千里。望诸弟子谨记。', 5200, 1314, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (2, '白骨真人', '论炼体与炼心孰优孰劣', '炼体者皮糙肉厚一力破万法，炼心者神识如网千里锁敌。依老夫看，都没我一根骨头硬。不服者执法堂领教。', 3400, 880, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (3, '幽冥子', '幽冥鬼市亲历：我只带了三成寿元进去', '子时入市的道友切记：鬼商报价只砍一轮，第二轮他还价就是看上你的寿元了。附避坑清单，阅后即焚。', 4600, 720, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (4, '赤炎老祖', '求破境丹真伪鉴定', '丹坊新收一枚破境丹，丹纹三圈、气味微腥。有人说是赝品，有人说是丹纹独树一帜。懂行的道友掌掌眼。', 2100, 450, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (5, '千面魔君', '万剑坟场捡剑指南（勿外传）', '戌时剑鸣最弱，从东南坡绕开剑气林，见残剑先拜三拜。此帖发完我去坟场蹲点，看看是谁在偷师。', 5800, 903, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (6, '玉面罗刹', '血煞堂招新，只收心狠手辣者', '本堂扩招。要求：一敢下手，二不废话，三听指挥。修为不限，金丹以上可直接面见堂主。', 3900, 666, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (7, '苏九黎', '心魔幻阵第七层卡了三个月，求破', '每次都死在\"故人相认\"那一幕。明知是幻，偏偏醒不过来。过来人道友给个法子，愿以丹方相谢。', 1800, 512, 0, 1, '2026-12-18 15:37:11');
INSERT INTO `forum_post` VALUES (8, '阿蛮', '论道规则：辱骂道友者罚扫藏经阁三月', '新来的道友看过来：论道讲的是以理服人，骂人一时爽，藏经阁扫地扫断腰。文明论道，从你我做起。', 900, 233, 0, 1, '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for gx_clue
-- ----------------------------
DROP TABLE IF EXISTS `gx_clue`;
CREATE TABLE `gx_clue`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `instance_id` bigint NOT NULL,
  `code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '场景内线索编号',
  `kind` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '纸条' COMMENT '线索类型',
  `title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `key_clue` tinyint NOT NULL DEFAULT 0 COMMENT '是否指向真实规则的关键线索',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_clue`(`instance_id` ASC, `code` ASC) USING BTREE,
  INDEX `idx_gx_clue_ins`(`instance_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-副本线索' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_clue
-- ----------------------------
INSERT INTO `gx_clue` VALUES (1, 'ywh', 1, 'c2a', '痕迹', '地面水渍', '水渍在黄线内侧戛然而止，没有一个人越线。', 1, '2026-12-18 15:46:30');
INSERT INTO `gx_clue` VALUES (2, 'ywh', 1, 'c2b', '录音', '广播杂音', '「……若有人问时间，把表拨慢三分钟再答。」', 1, '2026-12-18 15:46:30');
INSERT INTO `gx_clue` VALUES (3, 'ywh', 2, 'c1a', '纸条', '前台便签', '「加班请走楼梯。听到打字声时，不要回应。」', 1, '2026-12-18 15:47:08');
INSERT INTO `gx_clue` VALUES (4, 'ywh', 2, 'c1b', '痕迹', '地面水印', '一串湿脚印从电梯口延伸向走廊，没有回程。', 0, '2026-12-18 15:47:08');
INSERT INTO `gx_clue` VALUES (5, 'ywh', 3, 'c1a', '纸条', '物业告示', '「3:33 后禁止乘梯，违者后果自负。」', 1, '2026-12-18 15:47:30');
INSERT INTO `gx_clue` VALUES (6, 'ywh', 5, 'c1a', '纸条', '时刻表背面', '「报出表上没有的站名时，闭眼数到十，别看窗外。」', 0, '2026-12-18 15:56:14');
INSERT INTO `gx_clue` VALUES (7, 'ywh', 5, 'c2a', '纸条', '站务便签', '「满车人都不抬头，那趟车别上；上了也要下一站就下。」', 1, '2026-12-18 15:56:19');
INSERT INTO `gx_clue` VALUES (8, 'ywh', 5, 'c3a', '纸条', '车厢广告贴纸', '「别回答任何问时间的人，也别看他们的脸。」', 0, '2026-12-18 15:56:21');
INSERT INTO `gx_clue` VALUES (9, 'ywh', 5, 'c3b', '痕迹', '座位上的折痕', '每个座位都压出一个人的形状，却没有一个起身。', 0, '2026-12-18 15:56:21');
INSERT INTO `gx_clue` VALUES (10, 'ywh', 5, 'c5a', '物件', '耳塞标签', '「听不见它也看不见窗外的站台。」', 0, '2026-12-18 15:56:27');
INSERT INTO `gx_clue` VALUES (11, 'ywh', 5, 'c4a', '录音', '调度日志', '「空车报站会多出一个站名，数到十它才过去。」', 0, '2026-12-18 15:56:29');
INSERT INTO `gx_clue` VALUES (12, 'ywh', 6, 'c2a', '痕迹', '井沿抓痕', '「它每喊一声名字，水就涨一米，第三次前必须走。」', 0, '2026-12-18 16:54:12');
INSERT INTO `gx_clue` VALUES (13, 'ywh', 6, 'c2b', '录音', '井内回声', '「别回话，一应答就成了邀约。」', 1, '2026-12-18 16:54:12');

-- ----------------------------
-- Table structure for gx_codex
-- ----------------------------
DROP TABLE IF EXISTS `gx_codex`;
CREATE TABLE `gx_codex`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '档案代号，如 GX-013',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '名称/标题',
  `category` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '诡异' COMMENT '分类：诡异/诡物/案件/笔记',
  `risk_level` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'D' COMMENT '危险等级 D/C/B/A/S',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?️' COMMENT '图标(emoji)',
  `summary` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '一句话简介',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '详细内容/杀人规则/背景',
  `tags` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '标签，逗号分隔',
  `starred` tinyint NOT NULL DEFAULT 0 COMMENT '是否重点 0/1',
  `archived` tinyint NOT NULL DEFAULT 0 COMMENT '是否归档 0/1',
  `owner` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '归属用户（个人笔记），NULL=全局',
  `view_count` bigint NOT NULL DEFAULT 0 COMMENT '浏览量',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_codex_code`(`code` ASC) USING BTREE,
  INDEX `idx_gx_codex_cat`(`category` ASC) USING BTREE,
  INDEX `idx_gx_codex_owner`(`owner` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 32 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-档案总表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_codex
-- ----------------------------
INSERT INTO `gx_codex` VALUES (1, 'GX-001', '午夜电梯', '诡异', 'B', '🛗', '只在凌晨 3:33 停靠负一层的电梯。', '规则：登上电梯后，若提示音响起三次，请勿回头。若你在镜中看见多出的人影，按住开门键直到它离开。负一层不存在任何楼层标识，切勿走出。', '电梯,镜像,凌晨', 1, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (2, 'GX-002', '红衣站台', '诡异', 'A', '🚉', '末班车总是多停一站，站台上站满不说话的红衣人。', '规则：不要与红衣人对视。若有人问你\"几点了\"，把手表的指针拨慢三分钟再回答。听到广播念你的名字时，立即蹲下数到十。', '站台,末班车,红衣', 1, 0, NULL, 1, '2026-12-18 15:37:11', '2026-12-18 15:38:50');
INSERT INTO `gx_codex` VALUES (3, 'GX-003', '走廊尽头的门', '诡异', 'C', '🚪', '每层楼的走廊尽头都会多出一扇门，编号是房间号的两倍。', '规则：不要尝试打开与自己房间号对应的那扇门。若门自己开了，说明里面\"东西\"已经出来了，立刻远离并报告收容局。', '走廊,门,编号', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (4, 'GX-004', '回声教室', '诡异', 'D', '🏫', '空教室里传来齐声朗读，但桌椅上空无一人。', '规则：进入后不看讲台。若朗读声叫到你的名字，用手指堵住耳朵，直到声音消失。切勿回应。', '教室,回声,朗读', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (5, 'GX-005', '井底来客', '诡异', 'S', '🕳️', '枯井深处传来叫他名字的声音，井水却在一个月内上涨了十米。', '规则：绝不可向井内张望超过三秒。任何应答都会被视为\"邀约\"。收容等级 S，非 S 级调查员禁止接近。', '井,邀约,高危', 1, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (6, 'GW-001', '噬影烛台', '诡物', 'B', '🕯️', '点燃后能吞噬阴影里的东西，但火焰会记住你的体温。', '能力：短时驱散低阶诡异。代价：每使用一次，体温下降 0.2℃，连续使用会导致\"冷感症\"。封存时须置于密闭金属盒。', '烛台,驱散,代价', 1, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (7, 'GW-002', '倒走的怀表', '诡物', 'A', '⏱️', '指针倒走，能回溯三分钟内的记忆，但会抹去一段真实经历作为交换。', '能力：回溯时间窗口 3 分钟。代价：随机遗忘一段个人记忆。禁止连续使用两次以上。', '怀表,回溯,记忆', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (8, 'GW-003', '人皮灯笼', '诡物', 'S', '🏮', '用未知材质糊成的灯笼，照亮的地方会\"看见\"本不存在的东西。', '能力：显形高阶诡异。代价：持有者会逐渐分不清自己与灯笼的\"皮肤\"。S 级封存，需意识锚点稳定。', '灯笼,显形,高危', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (9, 'AJ-001', '第七中学失踪案', '案件', 'A', '📁', '三个月内七名学生失踪，监控显示他们自己走进了不存在的第八间教室。', '背景：首次报警来自学生家长。现场遗留七双整齐摆放的鞋。初步判定与\"回声教室\"关联。结论：区域封锁，诡异等级 A。', '失踪,学校,封锁', 1, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (10, 'AJ-002', '长明公寓 404', '案件', 'B', '🏚️', '租客反映 404 房的灯从未熄灭，搬走的人都说\"它还在看着我\"。', '背景：物业拒绝进入 404。三次调查均记录到同一句低语\"你回来啦\"。判定：低位侵蚀型诡异附着，已在封印中。', '公寓,附着,封印', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (11, 'AJ-003', '地铁 13 号线', '案件', 'S', '🚇', '整条线路在无乘客时段自行运行，站台监控拍到车厢里坐满\"人\"。', '背景：调度中心无法联系司机。沿线六个站同时报告。收容局已列为最高优先级，禁止一切民间接近。', '地铁,群体,最高优先级', 1, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (12, 'BJ-001', '关于\"规则\"的共性', '笔记', 'D', '📝', '所有高危诡异都遵守某种可被识别的规则，破译规则是活下来的关键。', '笔记：规则通常隐藏在重复性行为里——固定的时间、固定的动作、固定的禁忌。记录越多，破译越快。下次进入副本要带好速记本。', '规则,破译,经验', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (13, 'BJ-002', '侵蚀初期自查清单', '笔记', 'D', '📝', '如何判断自己是否已被侵蚀：照镜子时先看影子。', '笔记：① 影子是否比身体先动；② 对疼痛的反应是否延迟；③ 是否开始听见不存在的呼吸声。出现两项以上，立即返回据点压制。', '侵蚀,自查,影子', 0, 0, NULL, 0, '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `gx_codex` VALUES (14, 'PD-1797579998995', '红衣客 · 杀人规则（本人破译）', '诡异', 'A', '👁', '马上——广播念到你名字时，蹲下数到十，切勿应声。　【地点】南郊废弃火车站', '本人在鬼域中亲手破译的杀人规则：\n马上——广播念到你名字时，蹲下数到十，切勿应声。　【地点】南郊废弃火车站\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）', '破译,副本,个人发现', 1, 0, 'ywh', 0, '2026-12-18 15:46:39', '2026-12-18 15:46:38');
INSERT INTO `gx_codex` VALUES (15, 'PD-1797580032140', '打字者 · 杀人规则（本人破译）', '诡异', 'D', '👁', '打字声响起时，务必离开该楼层。　【地点】城西金融大厦 17 层', '本人在鬼域中亲手破译的杀人规则：\n打字声响起时，务必离开该楼层。　【地点】城西金融大厦 17 层\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）', '破译,副本,个人发现', 1, 0, 'ywh', 0, '2026-12-18 15:47:12', '2026-12-18 15:47:12');
INSERT INTO `gx_codex` VALUES (16, 'PD-1797580055868', '镜中人 · 杀人规则（本人破译）', '诡异', 'B', '👁', '立刻——进入轿厢后不要看镜子，直到门完全打开。　【地点】老城区锦绣公寓', '本人在鬼域中亲手破译的杀人规则：\n立刻——进入轿厢后不要看镜子，直到门完全打开。　【地点】老城区锦绣公寓\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）', '破译,副本,个人发现', 1, 0, 'ywh', 0, '2026-12-18 15:47:36', '2026-12-18 15:47:35');
INSERT INTO `gx_codex` VALUES (17, 'PD-1797580070547', '井底来客 · 杀人规则（本人破译）', '诡异', 'S', '👁', '务必——它每叫一次名字就上涨一米，务必在第三次前离开。　【地点】北郊荒村古井', '本人在鬼域中亲手破译的杀人规则：\n务必——它每叫一次名字就上涨一米，务必在第三次前离开。　【地点】北郊荒村古井\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）', '破译,副本,个人发现', 1, 0, 'ywh', 0, '2026-12-18 15:47:51', '2026-12-18 15:47:50');
INSERT INTO `gx_codex` VALUES (18, 'GX-006', '深夜电台', '诡异', 'A', '📻', '停播多年的频率在凌晨自动开机，接起没有号码的来电。', '规则：主持人念到名字就关掉收音机；问你点什么歌一律挂断；听见自己的声音从喇叭里传出，捂耳离开。点播的歌都唱给当日失踪者。', '电台,点歌,来电', 1, 0, NULL, 0, '2026-12-18 15:55:13', '2026-12-18 15:55:13');
INSERT INTO `gx_codex` VALUES (19, 'GX-007', '走廊尽头的门', '诡异', 'C', '🚪', '每层楼走廊尽头都多出一扇门，门牌是房号的两倍。', '规则：门牌号翻倍者不得开启；门若自己开了立刻远离报告；听见有人喊门牌号别应也别回头。图纸上该位置本是承重墙。', '走廊,门牌,多出的门', 0, 0, NULL, 0, '2026-12-18 15:55:13', '2026-12-18 15:55:13');
INSERT INTO `gx_codex` VALUES (20, 'GX-008', '空车乘员', '诡异', 'S', '🚇', '13 号线在无乘客时段自行运行，车厢里坐满低头的人。', '规则：有人问时间别答也别对视；满车无人抬头就下一站下车；报出不存在的站名时闭眼数到十。与案件 AJ-003 关联。', '地铁,空车,末班', 1, 0, NULL, 0, '2026-12-18 15:55:13', '2026-12-18 15:55:13');
INSERT INTO `gx_codex` VALUES (21, 'GX-009', '窥灯者', '诡异', 'B', '💡', '长明公寓 404 的灯从未熄灭，搬走的人都说被注视。', '规则：门自己开缝别往里看；灯灭时闭眼数到二十等灯亮；听见屋内喊名字别应答。', '公寓,灯光,窥视', 0, 0, NULL, 0, '2026-12-18 15:55:13', '2026-12-18 15:55:13');
INSERT INTO `gx_codex` VALUES (22, 'GX-010', '守夜人', '诡异', 'B', '🕯️', '殡仪馆冷藏柜第七具每晚自行回来，第六格永远空着。', '规则：不开第六格；听见敲击别回应别停步；看见多出的第七具别看脸，转身报告。', '殡仪,冷藏,清点', 0, 0, NULL, 0, '2026-12-18 15:55:13', '2026-12-18 15:55:13');
INSERT INTO `gx_codex` VALUES (23, 'PD-1797580659354', '空车乘员 · 杀人规则（本人破译）', '诡异', 'S', '👁', '坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。　【地点】地铁 13 号线末班时段', '本人在鬼域中亲手破译的杀人规则：\n坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。　【地点】地铁 13 号线末班时段\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）', '破译,副本,个人发现', 1, 0, 'ywh', 0, '2026-12-18 15:57:39', '2026-12-18 15:57:39');
INSERT INTO `gx_codex` VALUES (24, 'GX-011', '镜中梳妆者', '诡异', 'A', '🪞', '旧宅梳妆镜里的人会比本体多梳一下，且从不回头。', '规则：镜中人抬手时不可跟着抬手；它梳到第二十一下必须闭眼；听见背后梳理声勿回头。能力（驾驭后）：镜面折影，可短暂替身挡下一次致命侵蚀。制衡属性：时。', '镜,梳妆,替身,时', 1, 0, NULL, 0, '2026-12-18 16:18:39', '2026-12-18 16:18:39');
INSERT INTO `gx_codex` VALUES (25, 'GX-012', '雨夜撑伞人', '诡异', 'B', '☂️', '雨夜路口站着一位撑黑伞的人，伞下没有脚。', '规则：它对视超过三秒就会跟到家；接受它的伞等于邀约；雨停前勿回头。能力（驾驭后）：聚雨成幕，遮蔽感应类诡异的锁定。制衡属性：影。', '雨,黑伞,遮蔽,影', 0, 0, NULL, 0, '2026-12-18 16:18:39', '2026-12-18 16:18:39');
INSERT INTO `gx_codex` VALUES (26, 'GX-013', '午夜代驾', '诡异', 'A', '🚗', '空车自己停靠，车门写着\"只送不回\"。', '规则：上车后不得看后视镜；司机问去哪要报真实地址；中途听见乘客报站勿应。能力（驾驭后）：夜行规避，短时间内规避高危区域的规则判定。制衡属性：梦。', '午夜,代驾,规避,梦', 1, 0, NULL, 0, '2026-12-18 16:18:39', '2026-12-18 16:18:39');
INSERT INTO `gx_codex` VALUES (27, 'GX-014', '病房点名者', '诡异', 'S', '🏥', '凌晨护士站点名，被念到名字的病人第二天床位就空了。', '规则：听见点名立刻捂住名牌；勿应答床号；点名顺序倒着数可逃过一劫。能力（驾驭后）：夺名换命，危急时以假名抵御一次致命规则。制衡属性：血。', '病房,点名,夺名,血', 1, 0, NULL, 0, '2026-12-18 16:18:39', '2026-12-18 16:18:39');
INSERT INTO `gx_codex` VALUES (28, 'BJ-003', '驭诡与侵蚀控制 · 王小明研究笔记', '笔记', 'D', '📓', '驯服诡异从不是每分钟都安全的事——记录驾驭的成功率与反噬。', '笔记：破译规则后得到的只是窗口，真正的驾驭是一次独立的豪赌。基础成功率低得令人绝望，多数尝试都以侵蚀反噬收场。王小明研究出稳定器可暂时压住反噬，鬼当铺的鬼墨能瞒过诡异的\"感觉\"。但记住——你每动用一次它的力量，它啃食你的速度就更快一分。唯一稳住局面的办法，是同时驾驭属性相对的诡异，让它们互相制衡，凑齐完整的拼图。', '驾驭,成功率,反噬,拼图,平衡', 1, 0, NULL, 0, '2026-12-18 16:18:39', '2026-12-18 16:18:39');

-- ----------------------------
-- Table structure for gx_commission
-- ----------------------------
DROP TABLE IF EXISTS `gx_commission`;
CREATE TABLE `gx_commission`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '委托名称',
  `location` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '事发地点',
  `risk_level` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'D' COMMENT '危险等级 D/C/B/A/S',
  `briefing` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '简短简报',
  `erosion_risk` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '低' COMMENT '预估侵蚀风险：极低/低/中/高/极高',
  `risk_notes` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '风险备注',
  `reward_coins` int NOT NULL DEFAULT 100 COMMENT '完成后报酬诡币',
  `dossier` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '查看卷宗-详细背景',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1 可接 / 0 下架',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_com_risk`(`risk_level` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-委托任务' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_commission
-- ----------------------------
INSERT INTO `gx_commission` VALUES (1, '深夜写字楼 · 异常回声', '城西金融大厦 17 层', 'D', '保洁称夜间空楼层传来打字声，需确认是否存在低位诡异。', '低', '避开 23:00 后的电梯，随身带封印胶带。', 80, '写字楼监控显示，17 层在凌晨亮灯但无人打卡。三层楼梯间发现一地打印纸，每张都写着同一句话：\"他还在打字\"。初步判定为执念型低位诡异，建议双人侦查。', 1, '2026-12-18 15:37:11');
INSERT INTO `gx_commission` VALUES (2, '午夜电梯 · 负一层调查', '老城区锦绣公寓', 'B', '调查 3:33 停靠负一层的电梯，寻找失踪住户线索。', '中', '切勿在镜中回头；携带噬影烛台。', 220, '该公寓电梯加装监控后， footage 显示在 3:33 电梯门在无人的情况下打开，随后 closed。两名住户在进入电梯后再未出现。与档案 GX-001 强关联。', 1, '2026-12-18 15:37:11');
INSERT INTO `gx_commission` VALUES (3, '红衣站台 · 末班车', '南郊废弃火车站', 'A', '在末班车时段观察红衣人规律，评估封锁必要性。', '高', '禁止对视；备好信号屏蔽器。', 480, '末班车时刻表上没有这趟车，但每月农历十五必定出现。曾有一名调查员应答了红衣人的问话，三日后在自家镜中发现自己的倒影穿着红衣。档案 GX-002。', 1, '2026-12-18 15:37:11');
INSERT INTO `gx_commission` VALUES (4, '枯井低语 · 高危收容', '北郊荒村古井', 'S', '井底持续传来呼唤声，需 S 级调查员执行封印。', '极高', '需 3 枚以上意识锚点；至少两人同行。', 1200, '水位异常上涨，声波分析显示呼唤声与失踪者声纹高度吻合。此前一支三人小队进入后仅一人撤离，精神状态不稳定，反复念叨\"下面很暖和\"。档案 GX-005，最高优先级。', 1, '2026-12-18 15:37:11');
INSERT INTO `gx_commission` VALUES (5, '回声教室 · 笔录收集', '第七中学旧教学楼', 'C', '夜间进入空教室，记录诡异朗读的规则细节。', '中', '听到名字勿回应；堵耳计数。', 150, '教学楼三层东侧教室，每晚 21:00 准时响起齐读声。录音设备拾取到的内容为一本不存在的教材。与案件 AJ-001 关联，需补充规则笔记。', 1, '2026-12-18 15:37:11');
INSERT INTO `gx_commission` VALUES (6, '走廊尽头 · 多出的门', '城北旧居民楼 4 层', 'C', '每层走廊尽头都多出一扇门，门牌号是房号的两倍，需核实规则。', '中', '勿开陌生门；门牌号翻倍者一律回避。', 180, '多名住户报称四层走廊尽头凭空多出一扇暖光小门，门牌恰为自己房号的两倍。物业图纸上该位置是承重墙。前一名调查员开门后失踪，只在楼梯间留下鞋。与档案 GX-003 强关联。', 1, '2026-12-18 15:55:13');
INSERT INTO `gx_commission` VALUES (7, '地铁十三号线 · 空车', '地铁 13 号线末班时段', 'S', '无乘客时段列车自行运行，车厢坐满低头的人，需登车调查。', '极高', '禁止对视与应答；至少备两枚意识锚点。', 1100, '调度中心无法联系司机，13 号线在无乘客时段自行发车。站台监控拍到车厢里坐满低头乘客，却没有一人购票进站。列车会报出时刻表上不存在的新站名。收容局列为最高优先级，与案件 AJ-003 关联。', 1, '2026-12-18 15:55:13');
INSERT INTO `gx_commission` VALUES (8, '长明公寓 · 404 不灭灯', '城东长明公寓 404', 'B', '404 的灯从未熄灭，搬走者皆称被注视，需确认附着源头。', '中', '灯灭时闭眼；勿应屋内呼唤。', 260, '物业拒绝进入 404，称该户灯从三年前搬入起就没灭过。多名租客搬走时都说「它还在看着我」。电工三次检修记录到灯灭，每次睁眼的人次日都未下楼。判定为低位窥视型附着，已在封印中。与案件 AJ-002 关联。', 1, '2026-12-18 15:55:13');
INSERT INTO `gx_commission` VALUES (9, '深夜电台 · 点歌人', '市广播电台旧直播室', 'A', '深夜频率接到无号码来电，点播的歌是唱给活人的，需溯源。', '高', '勿报名姓；勿应答点歌。', 520, '旧直播室在停播多年后于凌晨自动开机。值班录音里有一个没有号码的来电，点播的歌曲恰好都是当日失踪者的最爱。台长手谕写着：念到名字就关收音机，问点什么歌就挂断。与档案 GX-006 关联。', 1, '2026-12-18 15:55:13');
INSERT INTO `gx_commission` VALUES (10, '殡仪馆 · 第七具', '市殡仪馆冷藏间', 'B', '冷藏柜第七具每晚自行回来，第六格永远空着，需清点封存。', '中', '勿开第六格；勿看第七具的脸。', 240, '交接簿上每日清点均为六具，但夜班守夜人称每晚多出一具，且都长着熟人的脸。第六格冷藏柜常年空置却传来敲击声。守夜人留下字条：别敲回去，别停步，别看脸。', 1, '2026-12-18 15:55:13');

-- ----------------------------
-- Table structure for gx_facility
-- ----------------------------
DROP TABLE IF EXISTS `gx_facility`;
CREATE TABLE `gx_facility`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?',
  `effect` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '效果',
  `reduce_value` int NOT NULL DEFAULT 5 COMMENT '降低污染风险百分点',
  `installed` tinyint NOT NULL DEFAULT 0 COMMENT '是否已安装 0/1',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_fac`(`username` ASC, `name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-据点布置' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_facility
-- ----------------------------
INSERT INTO `gx_facility` VALUES (1, 'admin', '预警装置', '📡', '诡异接近时自动警报，争取撤离时间', 8, 1);
INSERT INTO `gx_facility` VALUES (2, 'admin', '隔离屏障', '🛡️', '物理隔绝低阶诡异，降低污染', 12, 1);
INSERT INTO `gx_facility` VALUES (3, 'test', '预警装置', '📡', '诡异接近时自动警报，争取撤离时间', 8, 1);
INSERT INTO `gx_facility` VALUES (4, 'test', '隔离屏障', '🛡️', '物理隔绝低阶诡异，降低污染', 12, 0);

-- ----------------------------
-- Table structure for gx_instance
-- ----------------------------
DROP TABLE IF EXISTS `gx_instance`;
CREATE TABLE `gx_instance`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `commission_id` bigint NOT NULL,
  `title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '鬼域名称',
  `location` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '事发地点',
  `risk_level` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'D',
  `domain_key` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'generic' COMMENT '场景模板 key',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '进行中',
  `scene_state` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '场景探索状态 JSON（节点/线索/推理进度）',
  `true_rule` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '本局真实杀人规则（结算后揭示）',
  `domain_level` int NOT NULL DEFAULT 1 COMMENT '鬼域扩张等级 1-5',
  `timer` int NOT NULL DEFAULT 0 COMMENT '已消耗时间/行动回合',
  `erosion_gain` int NOT NULL DEFAULT 0 COMMENT '本局侵蚀增量',
  `outcome_note` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '结局说明',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finish_time` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_ins_user`(`username` ASC) USING BTREE,
  INDEX `idx_gx_ins_status`(`username` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-副本实例' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_instance
-- ----------------------------
INSERT INTO `gx_instance` VALUES (1, 'ywh', 3, '红衣站台 · 末班车', '南郊废弃火车站', 'A', 'station', '收容成功', '{\"current\":\"s2\",\"visited\":[\"s1\",\"s2\"],\"searched\":[\"s2\"],\"revealed\":[\"s1\",\"s2\",\"s4\",\"s3\",\"s5\"],\"ruleOptions\":[\"无论红衣人问什么，都不要回答。\",\"马上——广播念到你名字时，蹲下数到十，切勿应声。\",\"有人问时间时，把手表拨慢三分钟再回答。\"],\"trueIdx\":1,\"trueRule\":\"马上——广播念到你名字时，蹲下数到十，切勿应声。\",\"deduced\":true,\"deduceTries\":1,\"traded\":false,\"contained\":true,\"events\":[\"进入鬼域：末班车总点停一站。站台上站满穿红衣的人，他们从不说话，只是看着你。\",\"⚠ 红衣客就在附近。\",\"移动至「站台」· 鬼域等级 1 · 侵蚀 +0；触动「红衣客」的领域，侵蚀额外 +7（先破译规则可安全通过）\",\"在「站台」找到 2 条线索 · 侵蚀 +1\",\"规则破译成功：「马上——广播念到你名字时，蹲下数到十，切勿应声。」——收容窗口已开启。\"],\"timer\":1}', '马上——广播念到你名字时，蹲下数到十，切勿应声。', 1, 1, 19, '收容成功：破译规则并封印诡物，获得 480 诡币与一件诡物。', '2026-12-18 15:43:05', '2026-12-18 15:46:47');
INSERT INTO `gx_instance` VALUES (2, 'ywh', 1, '深夜写字楼 · 异常回声', '城西金融大厦 17 层', 'D', 'office', '收容成功', '{\"current\":\"s1\",\"visited\":[\"s1\"],\"searched\":[\"s1\"],\"revealed\":[\"s1\",\"s2\",\"s4\"],\"ruleOptions\":[\"打字声响起时，务必离开该楼层。\",\"打字声停止的瞬间，才是收容的窗口。\",\"键盘声敲到第 3 下之前，必须离开办公区。\"],\"trueIdx\":0,\"trueRule\":\"打字声响起时，务必离开该楼层。\",\"deduced\":true,\"deduceTries\":1,\"traded\":false,\"contained\":true,\"events\":[\"进入鬼域：17 层的灯又亮了。电梯停在 16 与 17 之间，门缝里漏出规律的键盘声。\",\"在「楼层大厅」找到 2 条线索 · 侵蚀 +1\",\"规则破译成功：「打字声响起时，务必离开该楼层。」——收容窗口已开启。\"]}', '打字声响起时，务必离开该楼层。', 1, 0, 7, '收容成功：破译规则并封印诡物，获得 80 诡币与一件诡物。', '2026-12-18 15:47:05', '2026-12-18 15:47:16');
INSERT INTO `gx_instance` VALUES (3, 'ywh', 2, '午夜电梯 · 负一层调查', '老城区锦绣公寓', 'B', 'lift', '收容成功', '{\"current\":\"s1\",\"visited\":[\"s1\"],\"searched\":[\"s1\"],\"revealed\":[\"s1\",\"s2\",\"s4\"],\"ruleOptions\":[\"3:33 之后绝不踏入电梯，无论谁在呼喊。\",\"立刻——进入轿厢后不要看镜子，直到门完全打开。\",\"镜中的倒影比你先动时，立刻闭眼数到十。\"],\"trueIdx\":1,\"trueRule\":\"立刻——进入轿厢后不要看镜子，直到门完全打开。\",\"deduced\":true,\"deduceTries\":1,\"traded\":false,\"contained\":true,\"events\":[\"进入鬼域：3:33，电梯在无人呼叫的情况下停靠。镜面里，多出一个没有影子的人。\",\"在「公寓门厅」找到 1 条线索 · 侵蚀 +1\",\"规则破译成功：「立刻——进入轿厢后不要看镜子，直到门完全打开。」——收容窗口已开启。\"]}', '立刻——进入轿厢后不要看镜子，直到门完全打开。', 1, 0, 7, '收容成功：破译规则并封印诡物，获得 220 诡币与一件诡物。', '2026-12-18 15:47:28', '2026-12-18 15:47:39');
INSERT INTO `gx_instance` VALUES (4, 'ywh', 4, '枯井低语 · 高危收容', '北郊荒村古井', 'S', 'well', '收容成功', '{\"current\":\"s1\",\"visited\":[\"s1\"],\"searched\":[],\"revealed\":[\"s1\",\"s2\",\"s4\"],\"ruleOptions\":[\"任何应答都会被视为邀约，全程保持沉默。\",\"务必——它每叫一次名字就上涨一米，务必在第三次前离开。\",\"绝不向井内张望超过三秒。\"],\"trueIdx\":1,\"trueRule\":\"务必——它每叫一次名字就上涨一米，务必在第三次前离开。\",\"deduced\":true,\"deduceTries\":1,\"traded\":false,\"contained\":true,\"events\":[\"进入鬼域：枯井深处传来叫你名字的声音。井水一个月内上涨了十米，却没有人打过水。\",\"规则破译成功：「务必——它每叫一次名字就上涨一米，务必在第三次前离开。」——收容窗口已开启。\"]}', '务必——它每叫一次名字就上涨一米，务必在第三次前离开。', 1, 0, 6, '收容成功：破译规则并封印诡物，获得 1200 诡币与一件诡物。', '2026-12-18 15:47:46', '2026-12-18 15:47:55');
INSERT INTO `gx_instance` VALUES (5, 'ywh', 7, '地铁十三号线 · 空车', '地铁 13 号线末班时段', 'S', 'subway', '收容成功', '{\"current\":\"s4\",\"visited\":[\"s1\",\"s2\",\"s3\",\"s6\",\"s5\",\"s4\"],\"searched\":[\"s1\",\"s2\",\"s3\",\"s6\",\"s5\",\"s4\"],\"revealed\":[\"s1\",\"s2\",\"s4\",\"s3\",\"s5\",\"s6\"],\"ruleOptions\":[\"坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。\",\"车厢里有人问时间，不要回答也不要对视。\",\"听到广播报出不在时刻表上的站名，闭眼数到十再睁眼。\"],\"trueIdx\":0,\"trueOrig\":1,\"trueRule\":\"坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。\",\"deduced\":true,\"deduceTries\":2,\"traded\":false,\"contained\":true,\"events\":[\"进入鬼域：13 号线在无乘客时段自行运行，车厢里坐满低着头的人，却没有一张票。\",\"✕ 推理偏离真相，空车乘员的规则仍在暗处。\",\"推理错误：「车厢里有人问时间，不要回答也不要对视。」并不成立。诡异被惊动，侵蚀 +12。\",\"在「进站闸机」找到 1 条线索 · 侵蚀 +15\",\"移动至「站台」· 鬼域等级 1 · 侵蚀 +15\",\"在「站台」找到 1 条线索 · 侵蚀 +17\",\"⚠ 空车乘员就在附近。\",\"移动至「车厢」· 鬼域等级 2 · 侵蚀 +17；触动「空车乘员」的领域，侵蚀额外 +9（先破译规则可安全通过）\",\"在「车厢」找到 2 条线索 · 侵蚀 +28\",\"移动至「出站口」· 鬼域等级 2 · 侵蚀 +28\",\"在「出站口」找到 0 条线索 · 侵蚀 +30\",\"移动至「检修间」· 鬼域等级 3 · 侵蚀 +31\",\"在「检修间」找到 1 条线索 · 侵蚀 +32\",\"移动至「调度室」· 鬼域等级 3 · 侵蚀 +33\",\"在「调度室」找到 1 条线索 · 侵蚀 +34\",\"规则破译成功：「坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。」——收容窗口已开启。\"],\"timer\":5}', '坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。', 3, 5, 360, '收容成功：破译规则并封印诡物，获得 1100 诡币与一件诡物。', '2026-12-18 15:56:05', '2026-12-18 15:57:45');
INSERT INTO `gx_instance` VALUES (6, 'ywh', 4, '枯井低语 · 高危收容', '北郊荒村古井', 'S', 'well', '进行中', '{\"current\":\"s2\",\"visited\":[\"s1\",\"s2\"],\"searched\":[\"s2\"],\"revealed\":[\"s1\",\"s2\",\"s4\",\"s3\",\"s5\"],\"ruleOptions\":[\"它每叫一次名字就上涨一米，务必在第三次前离开。\",\"档案记载：任何应答都会被视为邀约，全程保持沉默。\",\"绝不向井内张望超过三秒。\"],\"trueIdx\":1,\"trueOrig\":2,\"trueRule\":\"档案记载：任何应答都会被视为邀约，全程保持沉默。\",\"deduced\":true,\"deduceTries\":2,\"traded\":true,\"contained\":false,\"events\":[\"进入鬼域：枯井深处传来叫你名字的声音。井水一个月内上涨了十米，却没有人打过水。\",\"✕ 推理偏离真相，井底来客的规则仍在暗处。\",\"推理错误：「它每叫一次名字就上涨一米，务必在第三次前离开。」并不成立。诡异被惊动，侵蚀 +12。\",\"规则破译成功：「档案记载：任何应答都会被视为邀约，全程保持沉默。」——收容窗口已开启。\",\"与「井中人」达成交易：获得「人皮灯·残片」，锚点 -1，侵蚀 +18（反噬）。\",\"移动至「井台」· 鬼域等级 1 · 侵蚀 +66\",\"在「井台」找到 2 条线索 · 侵蚀 +68\"],\"timer\":1}', '档案记载：任何应答都会被视为邀约，全程保持沉默。', 1, 1, 283, '', '2026-12-18 15:58:49', NULL);

-- ----------------------------
-- Table structure for gx_inventory
-- ----------------------------
DROP TABLE IF EXISTS `gx_inventory`;
CREATE TABLE `gx_inventory`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `supply_id` bigint NOT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `category` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?',
  `quantity` int NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_inv`(`username` ASC, `supply_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-我的仓库物资' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_inventory
-- ----------------------------
INSERT INTO `gx_inventory` VALUES (1, 'admin', 1, '基础压制药剂', '压制药剂', '💊', 3);
INSERT INTO `gx_inventory` VALUES (2, 'admin', 3, '封印胶带', '封印胶带', '🩹', 2);
INSERT INTO `gx_inventory` VALUES (3, 'ywh', 1, '基础压制药剂', '压制药剂', '💊', 0);
INSERT INTO `gx_inventory` VALUES (4, 'ywh', 2, '强效压制药剂', '压制药剂', '💉', 0);
INSERT INTO `gx_inventory` VALUES (7, 'admin', 6, '王小明·精神稳定器', '驭鬼辅助', '🧠', 1);
INSERT INTO `gx_inventory` VALUES (8, 'admin', 7, '鬼当铺·镇魂鬼墨', '驭鬼辅助', '🖋️', 1);

-- ----------------------------
-- Table structure for gx_pawn_trade
-- ----------------------------
DROP TABLE IF EXISTS `gx_pawn_trade`;
CREATE TABLE `gx_pawn_trade`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `wish_code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `wish_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `category` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '线索',
  `value_level` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '中',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?️',
  `task_title` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `task_desc` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `task_risk` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'C',
  `coin_cost` int NOT NULL DEFAULT 0,
  `erosion_cost` int NOT NULL DEFAULT 0,
  `default_erosion` int NOT NULL DEFAULT 0,
  `reward` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '待履约' COMMENT '待履约/已完成/已违约',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finish_time` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_pt_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-鬼当铺交易记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_pawn_trade
-- ----------------------------
INSERT INTO `gx_pawn_trade` VALUES (3, 'admin', 'W-02', '一条失踪者的线索', '线索', '中', '🔎', '问路', '在回声教室找到不存在的教材，抄下其中写有名字的那一页。', 'C', 120, 4, 14, '档案线索：失踪者下落', '待履约', '2026-12-18 16:57:44', NULL);

-- ----------------------------
-- Table structure for gx_pawn_wish
-- ----------------------------
DROP TABLE IF EXISTS `gx_pawn_wish`;
CREATE TABLE `gx_pawn_wish`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所求代号',
  `name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所求之物名称',
  `category` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '线索' COMMENT '线索/契机/灵异物品',
  `value_level` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '中' COMMENT '价值：低/中/高/极高',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?️',
  `description` varchar(400) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '所求描述',
  `task_title` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '对等任务名',
  `task_desc` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '任务内容（须完成）',
  `task_risk` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'C' COMMENT '对等任务难度 D/C/B/A/S',
  `coin_cost` int NOT NULL DEFAULT 0 COMMENT '交易索取的诡币',
  `erosion_cost` int NOT NULL DEFAULT 0 COMMENT '完成交易的侵蚀代价',
  `default_erosion` int NOT NULL DEFAULT 0 COMMENT '违约反噬侵蚀',
  `reward` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '交易所得',
  `sort` int NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_wish_code`(`code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-鬼当铺所求清单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_pawn_wish
-- ----------------------------
INSERT INTO `gx_pawn_wish` VALUES (1, 'W-01', '镇魂鬼墨一锭', '灵异物品', '低', '🖋️', '书写镇魂符，驾驭时可稳定诡异、抵消反噬。', '取墨', '前往长明公寓 404 暗格取回一锭鬼墨，全程不得应答屋内呼唤。', 'D', 60, 2, 8, '鬼当铺·镇魂鬼墨 ×1', 10);
INSERT INTO `gx_pawn_wish` VALUES (2, 'W-02', '一条失踪者的线索', '线索', '中', '🔎', '指向某位失踪住户最后出现的时间与地点。', '问路', '在回声教室找到不存在的教材，抄下其中写有名字的那一页。', 'C', 120, 4, 14, '档案线索：失踪者下落', 20);
INSERT INTO `gx_pawn_wish` VALUES (3, 'W-03', '一次契约契机', '契机', '高', '🗝️', '大幅提升下一次驾驭诡异的成功率，仅此一次。', '替身', '独自在走廊尽头的门中待到天亮，不得开启任何一扇门。', 'A', 300, 8, 24, '驭鬼契机：驾驭成功率 +40%（一次）', 30);
INSERT INTO `gx_pawn_wish` VALUES (4, 'W-04', '王小明的研究手稿', '灵异物品', '极高', '🧠', '王小明关于灵异制衡与侵蚀压制的核心手稿残页。', '井底取物', '下到枯井取回沉在井底的手稿，全程不得张望超过三秒、不得应答呼唤。', 'S', 700, 14, 36, '王小明手稿：永久压制侵蚀增速', 40);

-- ----------------------------
-- Table structure for gx_realm
-- ----------------------------
DROP TABLE IF EXISTS `gx_realm`;
CREATE TABLE `gx_realm`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '鬼域代号',
  `name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '鬼域名称',
  `zone` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'explore' COMMENT '分区：explore/pawn/taboo',
  `risk_level` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'D' COMMENT '危险等级 D/C/B/A/S',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?',
  `location` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '坐标/地点',
  `ghost_desc` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '游荡诡异描述',
  `ghost_count` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '诡异规模',
  `intro` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '鬼域简介',
  `rule_hint` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '杀人规则提示',
  `contract_hint` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '契约收服说明',
  `reward_desc` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '回报说明',
  `commission_id` bigint NULL DEFAULT NULL COMMENT '关联委托 id（进入副本用）',
  `sort` int NOT NULL DEFAULT 0,
  `status` tinyint NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_realm_code`(`code` ASC) USING BTREE,
  INDEX `idx_gx_realm_zone`(`zone` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-探索鬼域目录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_realm
-- ----------------------------
INSERT INTO `gx_realm` VALUES (1, 'R-01', '回声教室', 'explore', 'D', '🏫', '第七中学旧教学楼三层', '空教室里的齐读声与不存在的教材', '游荡低阶诡异 ×3', '入夜后桌椅空无一人，朗读声却准时响起。低阶执念型诡异聚集，适合新人练习破译。', '听到名字勿回应，堵耳计数至声停。', '破译规则后可尝试契约收服，低阶诡异成功率较高。', '诡币 · 规则笔记 · 低阶契约机会', 5, 10, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (2, 'R-02', '打字者办公室', 'explore', 'D', '⌨️', '城西金融大厦 17 层', '深夜空楼层持续的打字声', '游荡低阶诡异 ×2', '监控显示凌晨亮灯却无人打卡，楼梯间散落写着同一句话的打印纸。', '避开 23:00 后的电梯，随身带封印胶带。', '执念型残焰诡异，契约后可驱使微光驱散阴影。', '诡币 · 残焰诡异契约机会', 1, 20, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (3, 'R-03', '走廊尽头的门', 'explore', 'C', '🚪', '城北旧居民楼 4 层', '走廊尽头凭空多出的暖光小门', '游荡中阶诡异 ×2', '每层走廊尽头多出一扇门，门牌是房号的两倍，图纸上却是承重墙。', '勿开陌生门；门牌号翻倍者一律回避。', '门后客可契约收服，属性影，善穿门移形。', '诡币 · 影属性契约机会', 6, 30, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (4, 'R-04', '长明公寓 404', 'explore', 'B', '💡', '城东长明公寓 404', '从不熄灭的灯与注视感', '游荡中阶诡异 ×1', '灯从三年前就没灭过，搬走者都说「它还在看着我」。', '灯灭时闭眼；勿应屋内呼唤。', '窥灯者可契约，属性火，凝视可压制低阶诡异。', '诡币 · 火属性契约机会', 8, 40, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (5, 'R-05', '殡仪馆冷藏间', 'explore', 'B', '🕯️', '市殡仪馆冷藏间', '每晚自行回来的第七具', '游荡中阶诡异 ×1', '交接簿每日六具，夜班却称每晚多出一具，长着熟人的脸。', '勿开第六格；勿看第七具的脸。', '守夜人可契约，属性雾，可作替身挡一次侵蚀。', '诡币 · 雾属性契约机会', 10, 50, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (6, 'R-06', '鬼当铺', 'pawn', '特', '🏮', '两界之间的长明巷', '柜台后的东西没有脸', '不见底的货架', '诡异无法消灭，交易只有生死博弈，不存在善意。你提出线索、契机或灵异物品，它便开出对等价值的任务——价值越高，代价越重。', '提出所求须以任务相换；交易一旦达成，生死自负。', '鬼当铺不收容、不契约，只做等价交换。镇魂鬼墨等流通物可在此换取。', '所求之物 · 对等任务 · 生死自负', NULL, 10, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (7, 'R-07', '枯井低语', 'taboo', 'S', '🕳️', '北郊荒村古井', '井底呼唤与上涨的井水', '高危本源诡异', '井水一月上涨十米，呼唤声与失踪者声纹吻合。曾有三人小队仅一人撤离，反复念叨「下面很暖和」。', '绝不可向井内张望超三秒；任何应答视为邀约。', '高危本源，契约成功率极低，失败将被拖入井底。', '极高诡币 · S 级本源契约机会', 4, 10, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (8, 'R-08', '地铁十三号线 · 空车', 'taboo', 'S', '🚇', '地铁 13 号线末班时段', '车厢里坐满低头的人', '高危本源诡异', '无乘客时段列车自行运行，车厢坐满低头乘客却无人购票，会报出时刻表上不存在的站名。', '禁止对视与应答；满车无人抬头就下一站下车。', '空车乘员可契约，属性血，失败者会成为车厢里的下一个低头人。', '极高诡币 · 血属性本源契约机会', 7, 20, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (9, 'R-09', '红衣站台 · 末班车', 'taboo', 'A', '🚉', '南郊废弃火车站', '站台上不说话的红衣人', '高危诡异群', '末班车时刻表上没有这趟车，每月农历十五必定出现。曾有人应答问话，三日后镜中倒影穿上了红衣。', '禁止对视；被问时间把指针拨慢三分钟。', '红衣客可契约，属性时，代价是被记住名字。', '高诡币 · 时属性契约机会', 3, 30, 1, '2026-12-18 16:56:25');
INSERT INTO `gx_realm` VALUES (10, 'R-10', '深夜电台 · 点歌人', 'taboo', 'A', '📻', '市广播电台旧直播室', '没有号码的来电与点歌', '高危诡异', '停播多年后凌晨自动开机，点播的歌都是当日失踪者的最爱。念到名字就关收音机。', '勿报名姓；勿应答点歌；听见自己的声音捂耳离开。', '点歌人可契约，属性梦，以声音为媒介。', '高诡币 · 梦属性契约机会', 9, 40, 1, '2026-12-18 16:56:25');

-- ----------------------------
-- Table structure for gx_record
-- ----------------------------
DROP TABLE IF EXISTS `gx_record`;
CREATE TABLE `gx_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '历程' COMMENT '历程/行动/危机',
  `title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `detail` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_rec_user_type`(`username` ASC, `type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 58 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-个人记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_record
-- ----------------------------
INSERT INTO `gx_record` VALUES (1, 'admin', '历程', '加入收容局', '正式成为三级调查员，第一次领取委托。', '2026-12-18 15:37:11');
INSERT INTO `gx_record` VALUES (2, 'admin', '历程', '破译午夜电梯规则', '成功识别镜像禁忌，全员撤离。', '2026-12-18 15:37:11');
INSERT INTO `gx_record` VALUES (3, 'admin', '危机', '第一次鬼化预警', '侵蚀度一度冲到 47%，靠两枚锚点稳住。', '2026-12-18 15:37:11');
INSERT INTO `gx_record` VALUES (4, 'ywh', '行动', '接取委托：红衣站台 · 末班车', '南郊废弃火车站 · 危险等级 A', '2026-12-18 15:43:04');
INSERT INTO `gx_record` VALUES (5, 'ywh', '历程', '进入鬼域：红衣站台 · 末班车', '地点 南郊废弃火车站 · 危险 A', '2026-12-18 15:43:05');
INSERT INTO `gx_record` VALUES (6, 'ywh', '历程', '破译规则：红衣站台 · 末班车', '马上——广播念到你名字时，蹲下数到十，切勿应声。', '2026-12-18 15:46:39');
INSERT INTO `gx_record` VALUES (7, 'ywh', '行动', '委托结局：收容成功 · 红衣站台 · 末班车', '收容成功：破译规则并封印诡物，获得 480 诡币与一件诡物。', '2026-12-18 15:46:47');
INSERT INTO `gx_record` VALUES (8, 'ywh', '行动', '接取委托：深夜写字楼 · 异常回声', '城西金融大厦 17 层 · 危险等级 D', '2026-12-18 15:47:04');
INSERT INTO `gx_record` VALUES (9, 'ywh', '历程', '进入鬼域：深夜写字楼 · 异常回声', '地点 城西金融大厦 17 层 · 危险 D', '2026-12-18 15:47:05');
INSERT INTO `gx_record` VALUES (10, 'ywh', '历程', '破译规则：深夜写字楼 · 异常回声', '打字声响起时，务必离开该楼层。', '2026-12-18 15:47:12');
INSERT INTO `gx_record` VALUES (11, 'ywh', '行动', '委托结局：收容成功 · 深夜写字楼 · 异常回声', '收容成功：破译规则并封印诡物，获得 80 诡币与一件诡物。', '2026-12-18 15:47:16');
INSERT INTO `gx_record` VALUES (12, 'ywh', '行动', '接取委托：午夜电梯 · 负一层调查', '老城区锦绣公寓 · 危险等级 B', '2026-12-18 15:47:26');
INSERT INTO `gx_record` VALUES (13, 'ywh', '历程', '进入鬼域：午夜电梯 · 负一层调查', '地点 老城区锦绣公寓 · 危险 B', '2026-12-18 15:47:28');
INSERT INTO `gx_record` VALUES (14, 'ywh', '历程', '破译规则：午夜电梯 · 负一层调查', '立刻——进入轿厢后不要看镜子，直到门完全打开。', '2026-12-18 15:47:36');
INSERT INTO `gx_record` VALUES (15, 'ywh', '行动', '委托结局：收容成功 · 午夜电梯 · 负一层调查', '收容成功：破译规则并封印诡物，获得 220 诡币与一件诡物。', '2026-12-18 15:47:39');
INSERT INTO `gx_record` VALUES (16, 'ywh', '行动', '接取委托：枯井低语 · 高危收容', '北郊荒村古井 · 危险等级 S', '2026-12-18 15:47:44');
INSERT INTO `gx_record` VALUES (17, 'ywh', '历程', '进入鬼域：枯井低语 · 高危收容', '地点 北郊荒村古井 · 危险 S', '2026-12-18 15:47:46');
INSERT INTO `gx_record` VALUES (18, 'ywh', '历程', '破译规则：枯井低语 · 高危收容', '务必——它每叫一次名字就上涨一米，务必在第三次前离开。', '2026-12-18 15:47:51');
INSERT INTO `gx_record` VALUES (19, 'ywh', '行动', '委托结局：收容成功 · 枯井低语 · 高危收容', '收容成功：破译规则并封印诡物，获得 1200 诡币与一件诡物。', '2026-12-18 15:47:55');
INSERT INTO `gx_record` VALUES (20, 'ywh', '行动', '驾驭：逆行怀表', '平衡 波动 · 侵蚀 +1', '2026-12-18 15:48:09');
INSERT INTO `gx_record` VALUES (21, 'ywh', '行动', '购买物资：基础压制药剂 ×1', '花费 30 诡币', '2026-12-18 15:49:22');
INSERT INTO `gx_record` VALUES (22, 'ywh', '行动', '购买物资：强效压制药剂 ×1', '花费 80 诡币', '2026-12-18 15:49:23');
INSERT INTO `gx_record` VALUES (23, 'ywh', '行动', '使用物资：基础压制药剂', '压制侵蚀 -5%', '2026-12-18 15:49:25');
INSERT INTO `gx_record` VALUES (24, 'ywh', '行动', '使用物资：强效压制药剂', '压制侵蚀 -12%', '2026-12-18 15:49:26');
INSERT INTO `gx_record` VALUES (25, 'ywh', '行动', '接取委托：地铁十三号线 · 空车', '地铁 13 号线末班时段 · 危险等级 S', '2026-12-18 15:56:05');
INSERT INTO `gx_record` VALUES (26, 'ywh', '历程', '进入鬼域：地铁十三号线 · 空车', '地点 地铁 13 号线末班时段 · 危险 S', '2026-12-18 15:56:05');
INSERT INTO `gx_record` VALUES (27, 'ywh', '危机', '推理失误：地铁十三号线 · 空车', '误判规则，侵蚀大幅上升', '2026-12-18 15:56:09');
INSERT INTO `gx_record` VALUES (28, 'ywh', '历程', '破译规则：地铁十三号线 · 空车', '坐满人的车厢若没有一名乘客抬头，第一时间在下一站下车。', '2026-12-18 15:57:39');
INSERT INTO `gx_record` VALUES (29, 'ywh', '行动', '委托结局：收容成功 · 地铁十三号线 · 空车', '收容成功：破译规则并封印诡物，获得 1100 诡币与一件诡物。', '2026-12-18 15:57:45');
INSERT INTO `gx_record` VALUES (30, 'ywh', '行动', '接取委托：枯井低语 · 高危收容', '北郊荒村古井 · 危险等级 S', '2026-12-18 15:58:48');
INSERT INTO `gx_record` VALUES (31, 'ywh', '历程', '进入鬼域：枯井低语 · 高危收容', '地点 北郊荒村古井 · 危险 S', '2026-12-18 15:58:49');
INSERT INTO `gx_record` VALUES (49, 'ywh', '危机', '推理失误：枯井低语 · 高危收容', '误判规则，侵蚀大幅上升', '2026-12-18 16:53:46');
INSERT INTO `gx_record` VALUES (50, 'ywh', '历程', '破译规则：枯井低语 · 高危收容', '档案记载：任何应答都会被视为邀约，全程保持沉默。', '2026-12-18 16:53:48');
INSERT INTO `gx_record` VALUES (51, 'ywh', '危机', '诡异交易：枯井低语 · 高危收容', '「下来吧，下面很暖和。」', '2026-12-18 16:53:56');

-- ----------------------------
-- Table structure for gx_relic
-- ----------------------------
DROP TABLE IF EXISTS `gx_relic`;
CREATE TABLE `gx_relic`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '诡物名称',
  `ability` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '能力',
  `erosion_rate` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '低' COMMENT '侵蚀增速：极低/低/中/高/极高',
  `balance` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '稳定' COMMENT '灵异平衡状态：稳定/波动/临界/失控',
  `rules` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '诡物规则详情（使用代价）',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?️',
  `state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '仓库' COMMENT '驾驭/封存/仓库',
  `conflict` tinyint NOT NULL DEFAULT 0 COMMENT '是否与其他驾驭诡物冲突 0/1',
  `element` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '灵异属性：影/时/火/血/雾/梦 (用于多诡制衡)',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_relic_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-持有诡物' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_relic
-- ----------------------------
INSERT INTO `gx_relic` VALUES (1, 'admin', '噬影烛台', '驱散低阶诡异', '低', '稳定', '每用一次体温下降 0.2℃，不可连续使用超过两次。', '🕯️', '驾驭', 0, '影', '2026-12-18 15:37:11');
INSERT INTO `gx_relic` VALUES (2, 'admin', '倒走的怀表', '回溯三分钟记忆', '高', '波动', '随机遗忘一段真实记忆，禁止连续使用。', '⏱️', '仓库', 0, '时', '2026-12-18 15:37:11');
INSERT INTO `gx_relic` VALUES (3, 'admin', '人皮灯笼', '显形高阶诡异', '极高', '临界', '持有者会逐渐混淆自我与灯笼，需锚点稳定。', '🏮', '封存', 0, '血', '2026-12-18 15:37:11');
INSERT INTO `gx_relic` VALUES (4, 'test', '噬影烛台', '驱散低阶诡异', '低', '稳定', '每用一次体温下降 0.2℃，不可连续使用超过两次。', '🕯️', '驾驭', 0, '影', '2026-12-18 15:37:11');
INSERT INTO `gx_relic` VALUES (5, 'ywh', '断讯器', '屏蔽诡异的声波与感应指引', '中', '波动', '使用后短时间内也无法向外求援。', '📡', '仓库', 0, '雾', '2026-12-18 15:46:47');
INSERT INTO `gx_relic` VALUES (6, 'ywh', '残焰烛台', '驱散低阶诡异，短暂照亮阴影', '中', '波动', '每用一次体温下降 0.2℃，不可连续超过两次。', '🕯️', '仓库', 0, '火', '2026-12-18 15:47:16');
INSERT INTO `gx_relic` VALUES (7, 'ywh', '逆行怀表', '回溯三分钟内的记忆窗口', '中', '波动', '每次回溯随机遗忘一段真实记忆，禁止连续使用。', '⏱️', '驾驭', 0, '时', '2026-12-18 15:47:39');
INSERT INTO `gx_relic` VALUES (8, 'ywh', '人皮灯', '显形高阶诡异的轮廓', '高', '波动', '持有者逐渐分不清自己与灯，需锚点稳定。', '🏮', '仓库', 0, '血', '2026-12-18 15:47:55');
INSERT INTO `gx_relic` VALUES (9, 'ywh', '静音耳塞', '屏蔽诡异的报站与呼唤', '中', '波动', '戴上后连同伴的呼喊也听不见。', '🎧', '仓库', 0, '雾', '2026-12-18 15:57:45');
INSERT INTO `gx_relic` VALUES (10, 'ywh', '人皮灯·残片', '显形高阶诡异的轮廓', '高', '波动', '交易的产物，来路不明，代价由持有者自行承担。', '🏮', '仓库', 0, '血', '2026-12-18 16:53:56');

-- ----------------------------
-- Table structure for gx_search_history
-- ----------------------------
DROP TABLE IF EXISTS `gx_search_history`;
CREATE TABLE `gx_search_history`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `keyword` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `category` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `result_count` int NOT NULL DEFAULT 0,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_sh_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-搜索历史' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_search_history
-- ----------------------------

-- ----------------------------
-- Table structure for gx_status
-- ----------------------------
DROP TABLE IF EXISTS `gx_status`;
CREATE TABLE `gx_status`  (
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `erosion` int NOT NULL DEFAULT 12 COMMENT '侵蚀进度 0-100',
  `body_state` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '清醒' COMMENT '身体状态',
  `anchors` int NOT NULL DEFAULT 3 COMMENT '意识锚点剩余',
  `coins` int NOT NULL DEFAULT 500 COMMENT '诡币余额',
  `note` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '个人备注',
  `sound` tinyint NOT NULL DEFAULT 1 COMMENT '设置-音效 0/1',
  `distortion` tinyint NOT NULL DEFAULT 1 COMMENT '设置-画面失真 0/1',
  `last_rest_time` datetime NULL DEFAULT NULL COMMENT '上次有效据点休息时间',
  `world_level` int NOT NULL DEFAULT 1 COMMENT '全域污染等级：收容失败永久提高，世界难度递增',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`username`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-个人状态' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_status
-- ----------------------------
INSERT INTO `gx_status` VALUES ('admin', 18, '轻度侵蚀', 3, 880, '记住：规则比勇气更重要。', 1, 1, NULL, 1, '2026-12-18 15:37:11');
INSERT INTO `gx_status` VALUES ('test', 9, '清醒', 3, 500, '新来的调查员，先从低级副本做起。', 1, 1, NULL, 1, '2026-12-18 15:37:11');
INSERT INTO `gx_status` VALUES ('ywh', 67, '深度侵蚀', 1, 3270, '', 1, 1, NULL, 1, '2026-12-18 16:54:12');

-- ----------------------------
-- Table structure for gx_supply
-- ----------------------------
DROP TABLE IF EXISTS `gx_supply`;
CREATE TABLE `gx_supply`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `category` varchar(24) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `price` int NOT NULL DEFAULT 10 COMMENT '单价(诡币)',
  `effect` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '效果说明',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?',
  `stock` int NOT NULL DEFAULT 99,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_supply_name`(`name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-物资目录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_supply
-- ----------------------------
INSERT INTO `gx_supply` VALUES (1, '基础压制药剂', '压制药剂', 30, '服用后压制侵蚀进度 5 点，短暂清醒。', '💊', 99);
INSERT INTO `gx_supply` VALUES (2, '强效压制药剂', '压制药剂', 80, '压制侵蚀进度 12 点，持续效果更长。', '💉', 99);
INSERT INTO `gx_supply` VALUES (3, '封印胶带', '封印胶带', 45, '临时封印低阶诡物与异常物品。', '🩹', 99);
INSERT INTO `gx_supply` VALUES (4, '信号屏蔽器', '信号屏蔽器', 120, '屏蔽诡异的声波与感应指引，副本必备。', '📡', 99);
INSERT INTO `gx_supply` VALUES (5, '意识锚点耗材', '意识锚点耗材', 200, '稳定精神，可补充 1 枚意识锚点。', '⚓', 99);
INSERT INTO `gx_supply` VALUES (6, '王小明·精神稳定器', '驭鬼辅助', 260, '王小明研究品：驾驭时提升成功率、压制反噬侵蚀。', '🧠', 99);
INSERT INTO `gx_supply` VALUES (7, '鬼当铺·镇魂鬼墨', '驭鬼辅助', 340, '鬼当铺流通物：书写镇魂符，驾驭时稳定诡异、抵消侵蚀反噬。', '🖋️', 99);

-- ----------------------------
-- Table structure for gx_tamed
-- ----------------------------
DROP TABLE IF EXISTS `gx_tamed`;
CREATE TABLE `gx_tamed`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调查员',
  `ghost_key` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '来源鬼域 key',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '诡异名',
  `element` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '属性：火/影/时/梦/血/雾',
  `risk_level` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'D' COMMENT '危险等级',
  `ability` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '主动能力',
  `passive` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '被动特性',
  `taboo` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '使用禁忌/代价',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '?',
  `state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '驾驭中' COMMENT '驾驭中/封存',
  `use_count` int NOT NULL DEFAULT 0 COMMENT '力量使用次数',
  `power_level` int NOT NULL DEFAULT 1 COMMENT '力量熟练度',
  `erosion_rate` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '极低' COMMENT '侵蚀增速：极低/低/中/高/极高',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_gx_tamed_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-已驾驭诡异' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_tamed
-- ----------------------------
INSERT INTO `gx_tamed` VALUES (1, 'admin', 'office', '打字者', '火', 'C', '【主动】驱使残焰短暂照亮阴影、驱散低阶诡异。', '残焰会记住体温，使用者逐渐畏寒。', '每动用一次力量，侵蚀增速上升一档；连续使用会加速鬼化。', '🔥', '驾驭中', 2, 2, '低', '2026-12-18 16:18:39');

-- ----------------------------
-- Table structure for gx_user_commission
-- ----------------------------
DROP TABLE IF EXISTS `gx_user_commission`;
CREATE TABLE `gx_user_commission`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `commission_id` bigint NOT NULL,
  `title` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `location` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `risk_level` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'D',
  `outcome` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '进行中' COMMENT '结局：进行中/收容成功/撤离/沦陷',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `finish_time` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_uc_active`(`username` ASC, `commission_id` ASC, `outcome` ASC) USING BTREE,
  INDEX `idx_gx_uc_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-我的委托记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_user_commission
-- ----------------------------
INSERT INTO `gx_user_commission` VALUES (1, 'admin', 1, '深夜写字楼 · 异常回声', '城西金融大厦 17 层', 'D', '收容成功', '2026-12-18 15:37:11', NULL);
INSERT INTO `gx_user_commission` VALUES (2, 'ywh', 3, '红衣站台 · 末班车', '南郊废弃火车站', 'A', '收容成功', '2026-12-18 15:43:04', '2026-12-18 15:46:47');
INSERT INTO `gx_user_commission` VALUES (3, 'ywh', 1, '深夜写字楼 · 异常回声', '城西金融大厦 17 层', 'D', '收容成功', '2026-12-18 15:47:04', '2026-12-18 15:47:16');
INSERT INTO `gx_user_commission` VALUES (4, 'ywh', 2, '午夜电梯 · 负一层调查', '老城区锦绣公寓', 'B', '收容成功', '2026-12-18 15:47:26', '2026-12-18 15:47:39');
INSERT INTO `gx_user_commission` VALUES (5, 'ywh', 4, '枯井低语 · 高危收容', '北郊荒村古井', 'S', '收容成功', '2026-12-18 15:47:44', '2026-12-18 15:47:55');
INSERT INTO `gx_user_commission` VALUES (6, 'ywh', 7, '地铁十三号线 · 空车', '地铁 13 号线末班时段', 'S', '收容成功', '2026-12-18 15:56:05', '2026-12-18 15:57:45');
INSERT INTO `gx_user_commission` VALUES (7, 'ywh', 4, '枯井低语 · 高危收容', '北郊荒村古井', 'S', '进行中', '2026-12-18 15:58:48', NULL);

-- ----------------------------
-- Table structure for market_item
-- ----------------------------
DROP TABLE IF EXISTS `market_item`;
CREATE TABLE `market_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `seller` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '摊主（NPC 名或用户名）',
  `seller_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'npc' COMMENT '摊主类型：npc / user',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '货品名',
  `description` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '货品说明（功效 / 用法 / 入手去向）',
  `item_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '类型：artifact 法宝 / technique 功法 / divine_ability 神通 / pill 丹药 / material 妖兽材料',
  `grade` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '品阶：黄阶/玄阶/地阶/天阶',
  `rarity` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'common' COMMENT '稀有度：common/uncommon/rare/epic/legendary',
  `icon` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '展示图标',
  `reward_id` bigint NULL DEFAULT NULL COMMENT '玩家寄售关联 secret_reward.id（NPC 货为 NULL）',
  `price` bigint NOT NULL DEFAULT 0 COMMENT '售价（灵石）',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '状态：0 在售 / 1 已售 / 2 已撤单',
  `buyer` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '买主（成交后回填）',
  `buy_time` datetime NULL DEFAULT NULL COMMENT '成交时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上架时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_mi_status`(`status` ASC) USING BTREE,
  INDEX `idx_mi_type`(`item_type` ASC) USING BTREE,
  INDEX `idx_mi_seller`(`seller` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 32 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '坊市·在售货品' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of market_item
-- ----------------------------
INSERT INTO `market_item` VALUES (1, '噬魂老魔', 'npc', '噬魂幡', '三百冤魂炼就，出鞘时阴风怒号。便宜卖，童叟无欺——冤魂认主那点小事自己克服。', 'artifact', '黄阶', 'common', '🏴', NULL, 260, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (2, '白骨夫人', 'npc', '玄阴镜', '照人照鬼照心魔，镜中人比你先笑。玄阶货色，识货的来。', 'artifact', '玄阶', 'uncommon', '🪞', NULL, 780, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (3, '赤炎老祖', 'npc', '赤炎珠', '地火淬炼三十年，握着暖手，冬天很实用。也能烧人。', 'artifact', '玄阶', 'uncommon', '🔴', NULL, 920, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (4, '玄阴子', 'npc', '镇魔玄塔', '塔内封着一头上古凶灵，买了记得每日喂香火，别嫌麻烦。', 'artifact', '地阶', 'rare', '🗼', NULL, 2600, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (5, '血无常', 'npc', '太阴炼形图', '宗主压箱底的宝贝流出来了，别问为什么，问就是宗门近年手头紧。', 'artifact', '天阶', 'epic', '🗺️', NULL, 6800, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (6, '鬼手药王', 'npc', '残卷·血煞引', '半卷上古残篇，字迹斑驳。参悟片刻便觉魔气入体，物超所值。', 'fragment', '黄阶', 'common', '📜', NULL, 180, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (7, '鬼手药王', 'npc', '残卷·幽冥骨典', '另半卷上古残篇，读时半夜有敲窗声，属正常现象。', 'fragment', '玄阶', 'uncommon', '📜', NULL, 560, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (8, '噬魂老魔', 'npc', '血遁千里（残）', '一门逃跑神通的残本，只会前半段——但前半段足够保命了。', 'divine_ability', '玄阶', 'uncommon', '👁️', NULL, 1100, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (9, '玄阴子', 'npc', '噬灵之瞳', '挖自某位不肯透露姓名的化神修士。装上之后看什么都透三分。', 'divine_ability', '地阶', 'rare', '👁️', NULL, 3200, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (10, '鬼手药王', 'npc', '淬体血丹', '一枚入腹，魔气攻心又顺气。服用后修为小涨，疼是一定疼的。', 'pill', '黄阶', 'common', '💊', NULL, 150, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (11, '鬼手药王', 'npc', '九转噬魂丹', '药王得意之作。服后修为大涨，偶尔看见已故之人，别理他们。', 'pill', '玄阶', 'uncommon', '💊', NULL, 480, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (12, '赤炎老祖', 'npc', '残篇·焚天诀', '练到一半发现是残篇的功法。练一半也够吓人了。', 'technique', '玄阶', 'uncommon', '📕', NULL, 880, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (13, '幽冥牙人', 'npc', '妖兽内丹', '【黄阶妖兽材料】妖兽内丹，取自千年妖兽腹中。服用：药力霸道，熔为修为时丹田发暖；炼宝：以此物为器胚可炼成「噬灵珠」（黄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '黄阶', 'common', '🐾', NULL, 160, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (14, '鬼手药王', 'npc', '赤鳞兽甲片', '【黄阶妖兽材料】赤鳞兽甲片，取自赤鳞兽蜕下的甲片，坚硬胜铁。服用：能壮筋骨、小增修为；炼宝：以此物为器胚可炼成「赤鳞甲」（黄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '黄阶', 'common', '🐾', NULL, 145, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (15, '鬼手药王', 'npc', '洗髓丹', '【黄阶】洗经伐髓，服后经脉如新、修为稳步增长。初次服用浑身发痒，属正常。', 'pill', '黄阶', 'common', '💊', NULL, 130, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (16, '鬼手药王', 'npc', '血莲丹', '【玄阶】血池红莲结丹，服后血气如莲绽开，修为大涨。服药当夜别照镜子。', 'pill', '玄阶', 'uncommon', '💊', NULL, 420, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (17, '玄阴子', 'npc', '破障丹', '【地阶】专破瓶颈，境界卡住时服一枚最灵。没卡住时吃等于浪费灵石。', 'pill', '地阶', 'rare', '💊', NULL, 1450, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (18, '幽冥牙人', 'npc', '妖狐心肝', '【玄阶妖兽材料】妖狐心肝，取自百年妖狐胸腔。服用：服后心窍通透、修为微涨，会短暂变得嘴甜；炼宝：以此物为器胚可炼成「狐火铃」（玄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '玄阶', 'uncommon', '🐾', NULL, 520, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (19, '幽冥牙人', 'npc', '灵猿脑髓', '【玄阶妖兽材料】灵猿脑髓，取自灵猿颅中髓。服用：服后神识敏锐，参悟功法更快，修为小涨；炼宝：以此物为器胚可炼成「灵猿印」（玄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '玄阶', 'uncommon', '🐾', NULL, 540, 0, NULL, NULL, '2026-12-18 15:37:11');
INSERT INTO `market_item` VALUES (20, '血衣楼主', 'npc', '玄铁犀甲', '【地阶妖兽材料】玄铁犀甲，只可炼宝，不可服用——硬过精铁，入口先碎牙，丹炉也化不开。取自玄铁犀肩胛上的整块厚甲。炼宝：以此物为器胚可炼成「玄铁犀铠」（地阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '地阶', 'rare', '🐾', NULL, 1500, 0, NULL, NULL, '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for market_order
-- ----------------------------
DROP TABLE IF EXISTS `market_order`;
CREATE TABLE `market_order`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '交易人',
  `trade_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '方向：buy 购入 / sell 卖出',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '货品名快照',
  `item_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '货品类型快照',
  `rarity` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '稀有度快照',
  `price` bigint NOT NULL DEFAULT 0 COMMENT '成交价（灵石，买入为支出、卖出为所得）',
  `counterparty` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '对手方（NPC 摊主）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '成交时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_mo_user`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '坊市·交易手札' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of market_order
-- ----------------------------

-- ----------------------------
-- Table structure for quest
-- ----------------------------
DROP TABLE IF EXISTS `quest`;
CREATE TABLE `quest`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `quest_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'sect' COMMENT '类型：sect 宗门悬赏 / personal 个人悬赏',
  `publisher` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '发布人（宗门悬赏为 NULL，个人悬赏为用户名）',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务名',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '任务详情',
  `category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类：斩妖/夺宝/护送/炼丹/寻物/戒律/其它',
  `difficulty` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '难度：简单/普通/困难/地狱',
  `min_realm` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '炼气' COMMENT '修为门槛：炼气~魔尊，低于该境界不可接取',
  `max_accept` int NOT NULL DEFAULT 1 COMMENT '接取名额（完成/进行中占用名额，放弃后释放）',
  `reward_contribution` bigint NOT NULL DEFAULT 0 COMMENT '贡献值奖励（宗门悬赏）',
  `reward_stones` bigint NOT NULL DEFAULT 0 COMMENT '灵石奖励（宗门悬赏，可与贡献值兼得）',
  `reward_item` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '物品奖励（个人悬赏：天才地宝/法宝等）',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '图标（emoji）',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1 上架 / 0 下架',
  `accept_count` bigint NOT NULL DEFAULT 0 COMMENT '累计接取次数（热度展示）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_quest_type`(`quest_type` ASC) USING BTREE,
  INDEX `idx_quest_category`(`category` ASC) USING BTREE,
  INDEX `idx_quest_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 23 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '任务阁·任务牌' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of quest
-- ----------------------------
INSERT INTO `quest` VALUES (1, 'sect', NULL, '清剿血狼坡狼群', '血狼坡狼群近来愈发猖獗，劫掠过往行商。斩狼二十，取狼王左耳为凭。', '斩妖', '普通', '筑基', 10, 300, 20, NULL, '⚔️', 1, 320, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (2, 'sect', NULL, '夜探万剑坟场斩剑灵', '坟场剑灵夜半出鞘伤人。入得进去，斩得剑灵三尊，归来者皆道中之人。', '斩妖', '困难', '金丹', 5, 800, 60, NULL, '🗡️', 1, 150, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (3, 'sect', NULL, '讨伐沉渊魔蛟', '沉渊之底魔蛟苏醒，掀翻渔船七十二。此任务九死一生，性命自负，宗门不收尸。', '斩妖', '地狱', '元婴', 3, 2000, 200, NULL, '🐉', 1, 21, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (4, 'sect', NULL, '幽冥鬼市购破境丹', '鬼市子时开市，丹价一日三涨。替宗主购得破境丹两枚，真伪自辨，吃亏自负。', '夺宝', '普通', '筑基', 8, 350, 30, NULL, '⚗️', 1, 260, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (5, 'sect', NULL, '万剑坟场拾遗残剑', '剑冢边缘偶有残剑浮土而出。拾得三柄有灵残剑，上缴藏经阁即可。', '夺宝', '简单', '炼气', 20, 150, 10, NULL, '⚒️', 1, 410, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (6, 'sect', NULL, '护送丹车队过乱星岭', '炼丹堂三车血参要过乱星岭，岭上散修劫道成风。人货俱全者，赏。', '护送', '普通', '筑基', 6, 400, 25, NULL, '🛡️', 1, 190, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (7, 'sect', NULL, '护送新弟子入宗', '山下接引八名记名弟子入宗。要求：人不丢，心不歪，路上不许讲鬼故事。', '护送', '简单', '炼气', 20, 100, 5, NULL, '🧭', 1, 520, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (8, 'sect', NULL, '为炼丹堂采百年血参', '断魂崖阴面生百年血参七株，须寅时采摘，日头一出便枯。', '炼丹', '简单', '炼气', 15, 120, 8, NULL, '🌿', 1, 480, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (9, 'sect', NULL, '炼制三炉回春丹', '丹房拨药材若干，成丹三炉。炸炉者扣当月例钱，成丹者丹堂记功。', '炼丹', '普通', '筑基', 10, 450, 35, NULL, '🔥', 1, 230, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (10, 'sect', NULL, '寻找失落的化神诀残页', '化神诀下半卷失踪百年，线索只有一句：剑鸣最弱时，向东南坡去。', '寻物', '困难', '金丹', 4, 700, 80, NULL, '📜', 1, 88, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (11, 'sect', NULL, '寻回走失的噬魂兽', '执法堂豢养的噬魂兽趁夜出逃，会学人哭。找回者赏，被吓哭者不赏。', '寻物', '普通', '筑基', 10, 300, 20, NULL, '🐺', 1, 210, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (12, 'sect', NULL, '罚扫藏经阁三月', '自领此任者，须是触犯戒律以功抵过之身。扫帚自备，藏经阁长老验收。', '戒律', '简单', '炼气', 3, 80, 3, NULL, '🧹', 1, 66, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (16, 'personal', '赤炎老祖', '寻九叶凤凰草', '炼一炉自用丹缺一味主药。九叶凤凰草，叶背带火纹者为真。找到即刻交割，一手草一手宝。', '炼丹', '普通', '筑基', 2, 0, 0, '百年血参两株', '🌿', 1, 95, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (17, 'personal', '墨鸦', '取回坠入万蛇窟的佩剑', '执法堂制式魔剑坠崖，剑通灵性，认主不认贼。取得原剑归还者，另有谢礼。', '寻物', '困难', '金丹', 1, 0, 0, '上古剑丸·青蚀', '⚔️', 1, 37, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (18, 'personal', '苏九黎', '心魔幻阵陪练', '卡在第七层三个月了，需要一位道友陪我进幻阵走一遍。要求：道心稳固，见故人不至于当场泪崩。', '其它', '普通', '筑基', 3, 0, 0, '千机堂秘制安神香十支', '🌫️', 1, 120, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (19, 'personal', '千面魔君', '辨认真伪魔宗古图', '得一残图，真伪难辨。持图去鬼市需一位懂古篆的道友随行鉴定。真图者，谢礼从优。', '寻物', '困难', '金丹', 1, 0, 0, '魔宗秘藏古图（若为真）', '🗺️', 1, 42, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (20, 'personal', '玉面罗刹', '血煞堂外哨换防三日', '本堂外哨连值日久，寻三位道友替岗三日。只求尽责，不求勇武。', '护送', '简单', '炼气', 3, 0, 0, '血煞堂护身符一枚', '🛡️', 1, 210, '2026-12-18 15:37:11');
INSERT INTO `quest` VALUES (21, 'personal', '阿蛮', '寻会讲故事的道友', '藏经阁扫地太闷。寻一位会讲志怪故事的道友，每日酉时来扫帚堆边说书半个时辰。', '其它', '简单', '炼气', 1, 0, 0, '阿蛮娘亲手做的酱肘子（管够）', '🍖', 1, 66, '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for search_log
-- ----------------------------
DROP TABLE IF EXISTS `search_log`;
CREATE TABLE `search_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `keyword` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '搜索关键词',
  `category_id` bigint NULL DEFAULT NULL COMMENT '分类过滤条件（可空）',
  `result_count` int NOT NULL DEFAULT 0 COMMENT '本次结果条数',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '发起搜索的用户（可空）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '搜索时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_keyword`(`keyword` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '首页搜索日志表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of search_log
-- ----------------------------

-- ----------------------------
-- Table structure for secret_reward
-- ----------------------------
DROP TABLE IF EXISTS `secret_reward`;
CREATE TABLE `secret_reward`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '得主（关联 user.username）',
  `item_id` bigint NOT NULL COMMENT '触发秘境条目 id（关联 content_item.id）',
  `reward_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '类型：stones/contribution/cultivation/technique/fragment/artifact/divine_ability/material/dao_clarity',
  `reward_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '奖励名称快照',
  `rarity` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'common' COMMENT '稀有度：common/rare/epic/legendary',
  `amount` bigint NOT NULL DEFAULT 0 COMMENT '数值奖励量（灵石/贡献值/修为），奇遇类为 0',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '归属状态：0 持有 / 1 已售出 / 2 寄售中',
  `detail` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '奖励描述（奇遇文案）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入账时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_sreward_user`(`username` ASC) USING BTREE,
  INDEX `idx_sreward_item`(`item_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '秘境·探索奖励记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of secret_reward
-- ----------------------------

-- ----------------------------
-- Table structure for sect_member
-- ----------------------------
DROP TABLE IF EXISTS `sect_member`;
CREATE TABLE `sect_member`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '道号',
  `realm` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '大境界',
  `stage` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '境界层次',
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '称号/职位',
  `hall` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '所属堂口',
  `power` bigint NOT NULL DEFAULT 0 COMMENT '战力',
  `contribution` bigint NOT NULL DEFAULT 0 COMMENT '宗门贡献',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '头像 emoji',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入门时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_member_name`(`name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 128 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '宗门榜·弟子名录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sect_member
-- ----------------------------
INSERT INTO `sect_member` VALUES (1, '血无常', '渡劫', '九劫', '魔尊', '主殿', 9999999, 999999, '😈', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (2, '阎罗娘子', '渡劫', '九劫', '副宗主', '血煞堂', 8800000, 620000, '🌙', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (3, '玄冥太上', '渡劫', '五劫', '太上长老', '主殿', 8200000, 580000, '🌌', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (4, '枯荣太上', '渡劫', '三劫', '太上长老', '主殿', 7900000, 560000, '🍂', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (5, '白骨真人', '渡劫', '七劫', '执法长老', '执法堂', 8500000, 540000, '💀', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (6, '无相太上', '渡劫', '一劫', '太上长老', '主殿', 7500000, 530000, '🫥', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (7, '血河太上', '大乘', '巅峰', '太上长老', '血煞堂', 6800000, 480000, '🩸', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (8, '天枢太上', '大乘', '后期', '太上长老', '千机堂', 6500000, 460000, '⭐', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (9, '千面魔君', '大乘', '后期', '内务长老', '千机堂', 5900000, 410000, '🎭', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (10, '幽冥子', '大乘', '后期', '长老', '幽冥堂', 5200000, 380000, '🌑', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (11, '阴无极', '大乘', '中期', '内门长老', '幽冥堂', 4800000, 350000, '🌑', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (12, '厉青锋', '大乘', '初期', '内门长老', '执法堂', 4500000, 330000, '⚔️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (13, '慕容寒', '合体', '巅峰', '内门长老', '千机堂', 4200000, 310000, '❄️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (14, '姬无夜', '合体', '后期', '内门长老', '血煞堂', 4100000, 300000, '🌃', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (15, '司徒冥', '合体', '后期', '内门长老', '幽冥堂', 4000000, 295000, '👁️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (16, '上官烬', '合体', '中期', '内门长老', '炼丹堂', 3900000, 285000, '🔥', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (17, '东方曜', '合体', '中期', '内门长老', '主殿', 3800000, 280000, '☀️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (18, '南宫影', '合体', '初期', '内门长老', '执法堂', 3700000, 275000, '🌘', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (19, '西门朔', '合体', '初期', '内门长老', '千机堂', 3650000, 270000, '🌪️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (20, '北堂幽', '合体', '初期', '内门长老', '幽冥堂', 3600000, 265000, '🕯️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (21, '玉面罗刹', '合体', '巅峰', '堂主', '血煞堂', 4150000, 260000, '🌺', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (22, '赤炎老祖', '合体', '后期', '丹殿长老', '炼丹堂', 3950000, 245000, '🔥', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (23, '噬魂叟', '炼虚', '圆满', '长老', '幽冥堂', 2100000, 180000, '👁️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (24, '铁面判', '炼虚', '圆满', '外门长老', '执法堂', 1850000, 155000, '🛡️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (25, '鬼手翁', '炼虚', '圆满', '外门长老', '炼丹堂', 1820000, 152000, '🖐️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (26, '墨鸦', '炼虚', '大成', '首席弟子', '执法堂', 1800000, 160000, '🐦', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (27, '枯木禅', '炼虚', '大成', '外门长老', '主殿', 1700000, 150000, '🪵', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (28, '血煞尊', '炼虚', '大成', '外门长老', '血煞堂', 1680000, 148000, '🩸', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (29, '幽鬼婆', '炼虚', '大成', '外门长老', '幽冥堂', 1650000, 145000, '👵', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (30, '燕无归', '炼虚', '小成', '外门长老', '执法堂', 1620000, 142000, '🕊️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (31, '石敢当', '炼虚', '小成', '外门长老', '主殿', 1600000, 140000, '🗿', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (32, '雷震子', '炼虚', '小成', '外门长老', '执法堂', 1580000, 138000, '⚡', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (33, '毒娘子', '炼虚', '小成', '外门长老', '炼丹堂', 1560000, 135000, '☠️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (34, '赵无情', '炼虚', '小成', '外门长老', '血煞堂', 1540000, 132000, '🔪', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (35, '钱通神', '炼虚', '小成', '外门长老', '千机堂', 1520000, 130000, '💰', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (36, '孙大隐', '炼虚', '小成', '外门长老', '幽冥堂', 1500000, 128000, '🕳️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (37, '郑铁山', '炼虚', '小成', '外门长老', '执法堂', 1480000, 125000, '⛰️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (38, '周五邪', '炼虚', '小成', '外门长老', '血煞堂', 1460000, 122000, '🃏', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (39, '吴钩叟', '炼虚', '小成', '外门长老', '千机堂', 1440000, 120000, '🗡️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (40, '凌天骄', '化神', '巅峰', '圣子', '主殿', 980000, 120000, '🔥', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (41, '冷月心', '化神', '巅峰', '圣女', '主殿', 960000, 115000, '🌙', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (42, '苏九黎', '化神', '巅峰', '真传弟子', '千机堂', 900000, 95000, '🦋', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (43, '顾长歌', '化神', '中期', '真传弟子', '千机堂', 880000, 92000, '🎼', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (44, '谢无咎', '化神', '后期', '真传弟子', '血煞堂', 890000, 88000, '⚔️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (45, '沈傲霜', '化神', '初期', '真传弟子', '执法堂', 830000, 90000, '❄️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (46, '白夜行', '元婴', '巅峰', '真传弟子', '幽冥堂', 800000, 85000, '🌑', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (47, '韩立雪', '元婴', '巅峰', '真传弟子', '炼丹堂', 780000, 82000, '❄️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (48, '叶无痕', '元婴', '后期', '真传弟子', '血煞堂', 760000, 80000, '🍃', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (49, '楚天阔', '元婴', '后期', '真传弟子', '千机堂', 740000, 78000, '🌊', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (50, '段惊鸿', '元婴', '中期', '真传弟子', '执法堂', 720000, 75000, '🦅', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (51, '唐不哭', '元婴', '中期', '真传弟子', '血煞堂', 700000, 72000, '😢', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (52, '花非花', '元婴', '初期', '真传弟子', '幽冥堂', 680000, 70000, '🌸', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (53, '秦无焰', '元婴', '初期', '真传弟子', '炼丹堂', 660000, 68000, '🔥', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (54, '林青衣', '金丹', '巅峰', '内门弟子', '千机堂', 420000, 48000, '👕', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (55, '陆斩月', '金丹', '巅峰', '内门弟子', '血煞堂', 400000, 45000, '🌙', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (56, '萧别离', '金丹', '后期', '内门弟子', '执法堂', 380000, 42000, '🚶', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (57, '慕青鸾', '金丹', '后期', '内门弟子', '千机堂', 360000, 40000, '🦅', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (58, '厉飞雨', '金丹', '中期', '内门弟子', '炼丹堂', 340000, 38000, '🌧️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (59, '钟离昧', '金丹', '中期', '内门弟子', '幽冥堂', 320000, 35000, '🔔', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (60, '独孤残', '金丹', '初期', '内门弟子', '血煞堂', 300000, 32000, '🦾', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (61, '南飞雁', '金丹', '初期', '内门弟子', '主殿', 280000, 30000, '🪶', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (62, '雷小斧', '金丹', '初期', '内门弟子', '血煞堂', 270000, 29000, '🪓', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (63, '苏小媚', '金丹', '初期', '内门弟子', '千机堂', 265000, 28500, '🦊', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (64, '阿蛮', '金丹', '中期', '内门弟子', '炼丹堂', 310000, 30000, '🍖', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (65, '铁牛', '筑基', '巅峰', '外门弟子', '血煞堂', 90000, 12000, '🐂', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (66, '王二牛', '筑基', '后期', '外门弟子', '执法堂', 85000, 11000, '🐃', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (67, '张小乙', '筑基', '中期', '外门弟子', '千机堂', 80000, 10000, '📜', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (68, '陈三炮', '筑基', '初期', '外门弟子', '炼丹堂', 75000, 9000, '💥', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (69, '刘四刀', '筑基', '初期', '外门弟子', '血煞堂', 70000, 8500, '🔪', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (70, '赵五毒', '筑基', '初期', '外门弟子', '幽冥堂', 65000, 8000, '☠️', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (71, '孙六指', '筑基', '初期', '外门弟子', '千机堂', 60000, 7500, '✋', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (72, '周七煞', '筑基', '初期', '外门弟子', '执法堂', 55000, 7000, '👿', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (73, '吴小宝', '炼气', '九层', '记名弟子', '主殿', 9000, 1500, '🧒', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (74, '郑大钱', '炼气', '八层', '记名弟子', '千机堂', 8000, 1300, '💰', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (75, '冯二狗', '炼气', '七层', '记名弟子', '血煞堂', 7000, 1100, '🐕', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (76, '陈小花', '炼气', '六层', '记名弟子', '炼丹堂', 6000, 900, '🌷', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (77, '褚小石', '炼气', '五层', '记名弟子', '幽冥堂', 5000, 700, '🪨', '2026-12-18 15:37:11');
INSERT INTO `sect_member` VALUES (78, '卫小刀', '炼气', '三层', '记名弟子', '执法堂', 3000, 400, '🔪', '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户名（3-20 位字母/数字/下划线，唯一）',
  `password` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '密码，MD5 32 位十六进制存储',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'admin', 'e10adc3949ba59abbe56e057f20f883e', '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `user` VALUES (2, 'test', 'e10adc3949ba59abbe56e057f20f883e', '2026-12-18 15:37:11', '2026-12-18 15:37:11');
INSERT INTO `user` VALUES (3, 'ywh', '99a541b1767705fc56501698fb871e5f', '2026-12-18 15:38:01', '2026-12-18 15:38:01');

-- ----------------------------
-- Table structure for user_content
-- ----------------------------
DROP TABLE IF EXISTS `user_content`;
CREATE TABLE `user_content`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '所属用户',
  `content_id` bigint NOT NULL COMMENT '内容条目 id',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_content`(`user_id` ASC, `content_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 256 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户个人副本/收藏表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_content
-- ----------------------------
INSERT INTO `user_content` VALUES (1, 2, 1, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (2, 2, 166, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (3, 2, 167, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (4, 2, 168, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (5, 2, 169, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (6, 2, 170, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (7, 2, 171, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (8, 2, 172, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (9, 2, 173, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (10, 2, 174, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (11, 2, 175, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (12, 2, 248, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (13, 2, 2, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (14, 2, 16, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (15, 2, 17, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (16, 2, 18, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (17, 2, 19, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (18, 2, 20, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (19, 2, 21, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (20, 2, 22, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (21, 2, 23, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (22, 2, 24, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (23, 2, 25, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (24, 2, 26, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (25, 2, 27, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (26, 2, 3, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (27, 2, 4, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (28, 2, 31, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (29, 2, 32, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (30, 2, 33, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (31, 2, 34, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (32, 2, 35, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (33, 2, 36, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (34, 2, 37, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (35, 2, 38, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (36, 2, 39, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (37, 2, 40, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (38, 2, 41, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (39, 2, 42, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (40, 2, 5, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (41, 2, 46, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (42, 2, 47, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (43, 2, 48, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (44, 2, 49, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (45, 2, 50, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (46, 2, 51, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (47, 2, 52, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (48, 2, 53, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (49, 2, 54, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (50, 2, 55, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (51, 2, 56, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (52, 2, 57, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (53, 2, 181, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (54, 2, 182, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (55, 2, 183, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (56, 2, 184, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (57, 2, 185, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (58, 2, 6, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (59, 2, 61, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (60, 2, 62, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (61, 2, 63, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (62, 2, 64, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (63, 2, 65, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (64, 2, 66, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (65, 2, 67, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (66, 2, 68, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (67, 2, 69, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (68, 2, 70, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (69, 2, 71, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (70, 2, 188, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (71, 2, 189, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (72, 2, 190, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (73, 2, 191, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (74, 2, 192, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (75, 2, 193, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (76, 2, 194, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (77, 2, 195, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (78, 2, 196, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (79, 2, 197, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (80, 2, 198, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (81, 2, 199, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (82, 2, 7, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (83, 2, 76, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (84, 2, 77, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (85, 2, 78, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (86, 2, 79, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (87, 2, 80, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (88, 2, 81, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (89, 2, 82, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (90, 2, 83, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (91, 2, 84, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (92, 2, 85, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (93, 2, 86, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (94, 2, 203, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (95, 2, 204, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (96, 2, 205, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (97, 2, 206, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (98, 2, 207, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (99, 2, 208, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (100, 2, 209, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (101, 2, 210, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (102, 2, 211, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (103, 2, 212, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (104, 2, 213, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (105, 2, 8, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (106, 2, 91, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (107, 2, 92, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (108, 2, 93, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (109, 2, 94, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (110, 2, 95, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (111, 2, 96, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (112, 2, 97, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (113, 2, 98, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (114, 2, 99, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (115, 2, 100, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (116, 2, 101, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (117, 2, 218, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (118, 2, 219, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (119, 2, 220, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (120, 2, 221, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (121, 2, 222, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (122, 2, 223, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (123, 2, 224, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (124, 2, 225, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (125, 2, 226, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (126, 2, 227, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (127, 2, 228, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (128, 2, 229, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (129, 2, 9, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (130, 2, 106, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (131, 2, 107, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (132, 2, 108, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (133, 2, 109, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (134, 2, 110, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (135, 2, 111, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (136, 2, 112, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (137, 2, 113, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (138, 2, 114, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (139, 2, 115, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (140, 2, 116, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (141, 2, 233, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (142, 2, 234, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (143, 2, 235, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (144, 2, 236, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (145, 2, 237, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (146, 2, 238, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (147, 2, 239, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (148, 2, 240, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (149, 2, 241, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (150, 2, 242, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (151, 2, 243, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (152, 2, 244, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (153, 2, 10, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (154, 2, 121, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (155, 2, 122, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (156, 2, 123, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (157, 2, 124, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (158, 2, 125, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (159, 2, 126, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (160, 2, 127, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (161, 2, 128, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (162, 2, 129, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (163, 2, 130, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (164, 2, 131, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (165, 2, 11, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (166, 2, 136, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (167, 2, 137, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (168, 2, 138, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (169, 2, 139, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (170, 2, 140, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (171, 2, 141, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (172, 2, 142, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (173, 2, 143, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (174, 2, 144, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (175, 2, 12, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (176, 2, 151, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (177, 2, 152, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (178, 2, 153, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (179, 2, 154, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (180, 2, 155, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (181, 2, 156, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (182, 2, 157, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (183, 2, 158, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (184, 2, 159, '2026-12-18 15:37:11');
INSERT INTO `user_content` VALUES (185, 2, 160, '2026-12-18 15:37:11');

-- ----------------------------
-- Table structure for user_profile
-- ----------------------------
DROP TABLE IF EXISTS `user_profile`;
CREATE TABLE `user_profile`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，自增',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户名（唯一，关联 user.username）',
  `nickname` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '道号（展示昵称）',
  `icon` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '头像：emoji 或图片 URL（后端默认 ?）',
  `realm` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '炼气' COMMENT '境界：炼气~魔尊',
  `cultivation` bigint NOT NULL DEFAULT 0 COMMENT '修为值（魔功殿修炼累计，跨过门槛自动晋升境界）',
  `hall` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '血煞堂' COMMENT '所属堂口',
  `bio` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '道语签名',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户个人档案表（洞府）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_profile
-- ----------------------------

-- ----------------------------
-- Table structure for user_quest
-- ----------------------------
DROP TABLE IF EXISTS `user_quest`;
CREATE TABLE `user_quest`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '接取人（关联 user.username）',
  `quest_id` bigint NOT NULL COMMENT '任务 id（关联 quest.id）',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '状态：0 进行中 / 1 已完成 / 2 已放弃',
  `reward_contribution` bigint NOT NULL DEFAULT 0 COMMENT '完成时所得贡献值快照',
  `reward_stones` bigint NOT NULL DEFAULT 0 COMMENT '完成时所得灵石快照',
  `reward_item` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '完成时所得物品快照（个人悬赏）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '接取时间',
  `finish_time` datetime NULL DEFAULT NULL COMMENT '完成 / 放弃时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_uq_user`(`username` ASC) USING BTREE,
  INDEX `idx_uq_quest`(`quest_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '任务阁·弟子接取记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_quest
-- ----------------------------

-- ----------------------------
-- Table structure for user_secret
-- ----------------------------
DROP TABLE IF EXISTS `user_secret`;
CREATE TABLE `user_secret`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '破界人（关联 user.username）',
  `item_id` bigint NOT NULL COMMENT '秘境条目 id（关联 content_item.id）',
  `cost` bigint NOT NULL DEFAULT 0 COMMENT '进入时消耗的贡献值快照（随机探秘记引路费）',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '秘境名快照',
  `grade` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '品阶快照',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '图标快照',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '进入时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_usecret_user`(`username` ASC) USING BTREE,
  INDEX `idx_usecret_item`(`item_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '秘境·弟子破界记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_secret
-- ----------------------------

-- ----------------------------
-- Table structure for user_skill
-- ----------------------------
DROP TABLE IF EXISTS `user_skill`;
CREATE TABLE `user_skill`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '参悟人（关联 user.username）',
  `item_id` bigint NOT NULL COMMENT '功法条目 id（关联 content_item.id）',
  `cost` bigint NOT NULL DEFAULT 0 COMMENT '参悟时消耗的贡献值快照',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '功法名快照',
  `grade` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '品阶快照',
  `icon` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '图标快照',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '参悟时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_us_user`(`username` ASC) USING BTREE,
  INDEX `idx_us_item`(`item_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '功法阁·弟子参悟记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_skill
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;
