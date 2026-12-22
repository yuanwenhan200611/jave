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

 Date: 22/12/2026 09:52:26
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
INSERT INTO `admin_user` VALUES (1, 'admin', 'e10adc3949ba59abbe56e057f20f883e', '天魔门执事', '2026-12-22 09:04:56', '2026-12-22 09:04:56');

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
INSERT INTO `category` VALUES (1, '功法', 0, 1, 1, '📜', '诸天功法，皆可习练', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (2, '秘境', 0, 1, 2, '🗺️', '无尽秘境，待你开辟', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (3, '丹药', 0, 1, 3, '⚗️', '逆天改命之丹', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (4, '法宝', 0, 1, 4, '🗡️', '神兵利器，掌中乾坤', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (5, '灵兽', 0, 1, 5, '🐉', '万兽臣服，皆入麾下', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (6, '典籍', 0, 1, 6, '📖', '万载传承，尽数收录', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (8, '炼体功法', 1, 2, 1, '💪', '淬体炼骨，根基之道', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (9, '心法口诀', 1, 2, 2, '🧘', '凝聚灵力，运转周天', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (10, '上古秘境', 2, 2, 1, '🗿', '洪荒遗地，机缘无数', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (11, '幻境试炼', 2, 2, 2, '🌫️', '心魔考验，突破之地', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (12, '回春丹', 3, 2, 1, '🌿', '疗伤圣药', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (13, '破境丹', 3, 2, 2, '⚡', '助修士破除瓶颈', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (14, '攻击法宝', 4, 2, 1, '⚔️', '斩敌破阵', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (15, '防御法宝', 4, 2, 2, '🛡️', '护体保命', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (16, '飞行灵兽', 5, 2, 1, '🦅', '翱翔九天', '2026-12-22 09:04:56');
INSERT INTO `category` VALUES (17, '守护灵兽', 5, 2, 2, '🐺', '忠心护主', '2026-12-22 09:04:56');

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
INSERT INTO `content_item` VALUES (1, '魔宗起居注', '历代宗主手札，藏着宗门最大的秘密', 6, '地阶', 0, '📖', 6100, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (2, '九转玄冥体', '以魔气淬体的无上炼体法，肉身可撼山岳', 8, '地阶', 1500, '💪', 8600, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (3, '化神诀残卷', '残缺的上古化神法门，参悟者寥寥', 9, '玄阶', 600, '📜', 3900, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (4, '吞天魔功', '上古魔宗镇宗功法，吞纳天地灵气化为己用', 9, '天阶', 3000, '📜', 9999, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (5, '幽冥血海秘境', '上古魔神陨落之地，遍地机缘亦遍地杀机', 10, '天阶', 2000, '🗿', 9200, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (6, '心魔幻阵', '闯过者道心通明，闯不过者道基尽毁', 11, '玄阶', 400, '🌫️', 7300, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (7, '九转还魂丹', '传说可令陨落修士重生的禁忌丹药', 12, '天阶', 0, '🌿', 8800, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (8, '破境丹', '卡境界者的福音，一枚可搏一次突破契机', 13, '地阶', 0, '⚡', 6500, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (9, '诛仙魔剑', '饮血万千的魔道至宝，出鞘必见血', 14, '天阶', 0, '⚔️', 9998, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (10, '玄武宝甲', '取上古玄武甲壳炼制，刀枪不入', 15, '地阶', 0, '🛡️', 5400, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (11, '赤炎火凤', '南明离火所化，可载人日行十万八千里', 16, '天阶', 0, '🦅', 7700, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (12, '啸月天狼', '月圆之夜战力翻倍的忠勇灵兽', 17, '玄阶', 0, '🐺', 4800, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (16, '金刚不坏身', '以周身三百六十骨节为炉，日夜锤打，皮肉如金石，刀斧难伤分毫。', 8, '天阶', 3000, '🗿', 9120, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (17, '血煞炼骨术', '引凶兽精血入骨，骨中生煞，一击可碎山门。然煞气反噬，心如擂鼓。', 8, '地阶', 1500, '🩸', 7840, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (18, '春雷淬身诀', '每岁惊蛰引天雷淬体，痛极则生，九淬之后血肉自生雷纹。', 8, '玄阶', 600, '⚡', 6210, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (19, '不周山印', '以身作山，重逾万钧，气机一动便压塌一方天地。', 8, '天阶', 3000, '⛰️', 8760, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (20, '玄龟息法', '吞吐迟缓如龟，可闭气三月不死，肉身生鳞，万毒不侵。', 8, '黄阶', 200, '🐢', 4320, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (21, '焚身决', '以真火自焚其身，焚去凡胎浊骨，浴火一遭，胜修十年苦功。', 8, '玄阶', 600, '🔥', 5680, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (22, '冰魄寒体', '久居极北寒渊，以身饲冰，血凝成霜，举手投足皆是万里冰封。', 8, '地阶', 1500, '❄️', 7010, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (23, '万木回春体', '借草木生机淬体，断肢可续，重伤自愈，唯惧烈火焚林。', 8, '黄阶', 200, '🌿', 3890, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (24, '修罗战体', '以杀养体，每斩一敌肉躯便厚重一分，杀满千敌可徒手撕蛟。', 8, '天阶', 3000, '🗡️', 9450, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (25, '紫府真形', '观想紫府神宫，将肉身炼作道场，内蕴一方小世界，坚不可摧。', 8, '地阶', 1500, '🔮', 7260, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (26, '龙象大力诀', '每日子时扛石磨骨，积九牛二虎之力于双臂，力可撼岳。', 8, '玄阶', 600, '🐘', 5480, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (27, '枯荣禅体', '一念枯、一念荣，枯时如朽木可受万击，荣时生机暴涨还以重拳。', 8, '地阶', 1500, '🍂', 6730, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (31, '太虚周天诀', '一念引气走周天，三百六十窍窍窍皆通，吐纳之间自成天地。', 9, '天阶', 3000, '🌀', 9340, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (32, '清心明性经', '魔宗弟子入门第一课，斩杂念、定道心，心魔不生则万法可修。', 9, '黄阶', 200, '🪷', 4120, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (33, '紫气东来诀', '寅时面东而坐，纳第一缕紫气入丹田，修至圆满则气血如朝霞。', 9, '地阶', 1500, '🌅', 7680, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (34, '九幽噬灵法', '以神魂为钩，吞噬残魂补己身，神识远胜同阶，然夜夜闻哭声。', 9, '天阶', 3000, '👁️', 8890, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (35, '无相真空咒', '心中无一物，万法皆是空。敌之神通落于身上，如投石入水。', 9, '玄阶', 600, '🕳️', 5970, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (36, '两仪归元诀', '阴阳二气交抱轮转，攻守一体，动若奔雷，静若古井。', 9, '地阶', 1500, '☯️', 7420, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (37, '燃灯续命篇', '以自身寿元为薪，点燃一盏心灯，灯不灭则命不绝。', 9, '玄阶', 600, '🕯️', 5630, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (38, '万象归心图', '观想三千世界尽入方寸，神识铺开可察方圆百里草木之动。', 9, '玄阶', 600, '🌌', 6080, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (39, '北冥蓄灵诀', '气海如北冥之渊，蓄灵十倍于常修，久战不竭。', 9, '地阶', 1500, '🌊', 7150, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (40, '一念千年诀', '识海自成一界，外界一瞬，识海已参悟千载，闭关破境之神物。', 9, '天阶', 3000, '⏳', 9010, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (41, '寒潭静照法', '心如寒潭映月，照见己身诸般妄念，妄念一散，灵台自清。', 9, '玄阶', 600, '🌙', 5340, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (42, '劫火焚心经', '每夜观想劫火焚心，焚去怯懦，此后临阵不惧、赴死不退。', 9, '地阶', 1500, '🔥', 6890, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (46, '不周山墟', '天柱折处，残峰悬空，山腹藏有上古神魔断骨，机缘与杀机并存。', 10, '天阶', 2000, '⛰️', 9560, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (47, '归墟海眼', '万水归流之尽头，海水倒灌天穹，深处可闻先民钟鸣。', 10, '天阶', 2000, '🌊', 9280, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (48, '枯骨荒原', '白骨堆积成丘，风过如万人低语，昼夜颠倒，尸傀游荡。', 10, '玄阶', 400, '🦴', 6340, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (49, '昆仑遗宫', '雪线之上的白玉宫阙，门前立无面石像，擅入者皆成石俑。', 10, '地阶', 1200, '🏯', 8120, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (50, '落星谷', '千年前天外陨星坠此，谷中石皆有星纹，触之可窥一线天机。', 10, '玄阶', 400, '☄️', 5820, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (51, '幽冥鬼市', '子时方现的街市，鬼商贩卖活人不敢要的东西，只收寿元。', 10, '地阶', 1200, '🏮', 7630, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (52, '万剑坟场', '上古剑修尽殁于此，残剑插地如林，剑气未散，日夜铮鸣。', 10, '天阶', 2000, '⚔️', 9740, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (53, '沉舟海窟', '千艘古船沉于海底，船中货物保存如新，唯无人敢取。', 10, '玄阶', 400, '🚢', 5980, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (54, '雷泽古林', '古木参天皆被雷火焚成焦炭，每逢雨夜雷声复起。', 10, '地阶', 1200, '🌩️', 7180, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (55, '血月荒祠', '每三十年血月临空，祠堂自开，祭品便是闯入者。', 10, '天阶', 2000, '🌕', 8920, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (56, '镜湖倒影界', '湖面映出的世界，与真实世界镜像颠倒，入者易迷失归途。', 10, '玄阶', 400, '🪞', 6150, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (57, '天梯石阶', '九万九千级石阶通往云端，每一级都记着一位陨落者的名字。', 10, '地阶', 1200, '🪜', 7840, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (61, '九重问心阶', '一阶一问，九问九答，答不出的问题会化作利刃割开记忆。', 11, '地阶', 1200, '🪜', 7560, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (62, '镜中己身', '与另一个自己交手，他知晓你所有招式的破绽——因为他就是你。', 11, '天阶', 2000, '🪞', 9030, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (63, '黄粱一梦阵', '入阵即过完一生，醒来不过半炷香，然九成人不愿醒。', 11, '地阶', 1200, '💭', 7840, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (64, '七情困锁', '喜、怒、忧、思、悲、恐、惊各成一关，破一关割一情。', 11, '玄阶', 400, '🎭', 6420, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (65, '无相试心台', '台上无物，唯有一面空镜，照出的不是你，而是你想要成为的人。', 11, '天阶', 2000, '🔮', 8760, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (66, '血池炼魂场', '魂魄入血池反复煎熬，熬得住则神识凝如实质。', 11, '地阶', 1200, '🩸', 7310, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (67, '百鬼夜行图', '画中百鬼齐出，需在画中活过一夜，鸡鸣方能脱身。', 11, '玄阶', 400, '👻', 5980, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (68, '枯井回声境', '向井中呼喊，回应你的声音会说出你此生最不堪的往事。', 11, '黄阶', 0, '🕳️', 4270, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (69, '轮回九世劫', '九世轮回，世世横死，第九世若仍执剑，方见真我。', 11, '天阶', 2000, '⏳', 9180, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (70, '寒冰绝念关', '心跳一停，幻境自破；心若不静，先冻住的是自己。', 11, '玄阶', 400, '❄️', 6150, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (71, '万念俱灰台', '所有念想被抽走的一瞬，便是破境之机，亦是道消之始。', 11, '地阶', 1200, '🌑', 7420, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (76, '大回春丹', '断肢可续、五脏可补，疗伤圣药，一枚值一座小宗门。', 12, '地阶', 0, '💊', 8320, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (77, '小还丹', '散修囊中常备之物，止血生肌，服之立见效。', 12, '黄阶', 0, '🟡', 4890, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (78, '复脉养元丹', '重伤垂危者服之，脉象先稳，元气后补，为疗伤争取三日。', 12, '玄阶', 0, '🫀', 6740, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (79, '碧灵清心丸', '解百毒、清心火，走火入魔初起服之，可将魔念压回识海。', 12, '地阶', 0, '🟢', 7480, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (80, '续命金丹', '以百年寿元为丹引，为将死之人续命一年，一年之内不可再服。', 12, '天阶', 0, '⚜️', 8940, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (81, '洗髓还元丹', '洗去体内丹毒与旧伤根，服后如获新生，然过程痛不欲生。', 12, '地阶', 0, '🫧', 7820, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (82, '止血散', '最寻常的疗伤之药，碾碎敷于伤口，血即止住。', 12, '黄阶', 0, '🧂', 4120, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (83, '固本培元丹', '体虚气弱者服之，如以温汤灌田，三日之内气力自复。', 12, '玄阶', 0, '🌾', 5960, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (84, '回天造化丹', '只要一息尚存，便可从鬼门关拉回半条命，炼成者寥寥。', 12, '天阶', 0, '✨', 9180, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (85, '养血生肌丹', '失血过多者之福音，服后三日便可再战。', 12, '玄阶', 0, '🩸', 6210, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (86, '百草敷元膏', '非丹而是膏，涂于伤处，草木生机自皮肤渗入经脉。', 12, '黄阶', 0, '🌱', 3870, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (91, '冲虚丹', '助筑基后期冲破虚境，服后三日经脉如鼓胀，慎用。', 13, '玄阶', 0, '🌀', 7140, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (92, '化神引', '引动神魂蜕变之丹，服之者十有其三神魂崩散，余者化神。', 13, '天阶', 0, '👁️', 9260, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (93, '凝金丹', '将散乱灵力凝为一颗金丹，金丹既成，寿元再增三百。', 13, '地阶', 0, '🟡', 8140, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (94, '凿壁丹', '如凿壁透光，专为瓶颈如铁壁者所炼，一凿即通。', 13, '玄阶', 0, '🔨', 6320, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (95, '洗尘丹', '洗去修行途中积下的杂浊之气，为下一次破境清场。', 13, '黄阶', 0, '💧', 4380, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (96, '九窍通明丹', '服后九窍俱开，灵气往来无碍，破境成功率增三成。', 13, '地阶', 0, '🕳️', 7680, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (97, '渡劫护心丹', '天劫临头前服下，可护住心脉不被劫雷震碎。', 13, '天阶', 0, '🌩️', 8940, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (98, '破妄丹', '破除心中妄念与自我设限，副作用是三日之内口吐真言。', 13, '玄阶', 0, '🪞', 5870, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (99, '固境丹', '境界初成时服之，可将新生境界夯实，免跌落之虞。', 13, '地阶', 0, '🏔️', 7210, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (100, '引灵丹', '以丹力牵引外灵入体，为筑基之人铺第一级台阶。', 13, '黄阶', 0, '🌬️', 4050, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (101, '魂契丹', '以自身一缕神魂为契，换取一次强行冲关的机会。', 13, '天阶', 0, '🔗', 8760, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (106, '斩月弯刀', '刀光如新月一线，斩出时无声无息，敌人往往先倒后闻声。', 14, '地阶', 0, '🌙', 8360, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (107, '九幽噬魂幡', '幡动则百鬼出，吞噬敌之神魂，为魔宗镇派重器。', 14, '天阶', 0, '🏴', 9120, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (108, '裂山锤', '一锤落下山崩地裂，重而不失准，力修最爱。', 14, '玄阶', 0, '🔨', 6240, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (109, '血饮枪', '枪尖饮血则愈利，一场大战之后枪身赤红如烙铁。', 14, '地阶', 0, '🔱', 7530, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (110, '青莲剑', '剑身刻莲纹，出剑气成莲华，清正而不容邪祟。', 14, '天阶', 0, '🪷', 8740, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (111, '夺魂钉', '七枚一套，钉入则锁魂，离体则魂散，防不胜防。', 14, '玄阶', 0, '📌', 6080, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (112, '落雷锥', '掷出引天雷附于锥身，专破护身结界。', 14, '地阶', 0, '⚡', 7280, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (113, '缚龙索', '上古缚龙之索，越是挣扎勒得越紧，捆人亦捆兽。', 14, '地阶', 0, '🪢', 6950, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (114, '焚天扇', '一扇起风、二扇生火、三扇燎野，非大能不可轻挥。', 14, '天阶', 0, '🪭', 8620, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (115, '铁骨鞭', '以妖骨节节串成，抽人不见血，伤在筋骨与神魂。', 14, '玄阶', 0, '🦴', 5470, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (116, '飞蝗针', '一次可散出三百六十枚细针，蚁多咬死象。', 14, '黄阶', 0, '📍', 4260, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (121, '太虚玄光罩', '罩起如琉璃，可挡三次同阶全力一击，三次之后自碎。', 15, '天阶', 0, '🔵', 8940, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (122, '金刚护心镜', '贴于胸前者，可卸三成力于身外，唯惧背后偷袭。', 15, '玄阶', 0, '🪞', 6470, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (123, '九幽尸衣', '以千年尸茧织成，刀剑不穿、火烧不烂，着之者气息如死人。', 15, '地阶', 0, '👘', 7360, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (124, '缠丝软甲', '千根蚕丝缠成，轻若无物，贴身可挡暗器与流矢。', 15, '黄阶', 0, '🕸️', 4590, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (125, '山河盾', '盾上刻山河地理，受击时万里山川共担其力。', 15, '天阶', 0, '🏔️', 9180, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (126, '寒玉障壁', '掷出成障，寒气凝壁，破之需三击同处。', 15, '玄阶', 0, '❄️', 6080, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (127, '不动明王钟', '钟起声波成域，域中万法皆缓三分，攻守两用。', 15, '地阶', 0, '🔔', 7590, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (128, '替身符偶', '刻主人生辰的木偶，替主人受一次死击即成齑粉。', 15, '玄阶', 0, '🎎', 6830, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (129, '紫金钵盂', '钵口朝天可罩自身，水火不侵，唯行动迟缓。', 15, '地阶', 0, '🍚', 7040, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (130, '血魂护主牌', '以心头血养之，主人垂危时自动挡下致命一击。', 15, '天阶', 0, '🩸', 8860, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (131, '藤甲护身', '山藤老根编成，箭矢难入，然遇火即焚，需谨慎。', 15, '黄阶', 0, '🌿', 3720, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (136, '玄冰白鹤', '自极北寒渊来，双翼展开可凝云成冰，飞行无声。', 16, '地阶', 0, '🕊️', 7280, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (137, '幽冥蝠王', '夜行如影，散播阴气遮蔽天光，最宜潜行潜入。', 16, '玄阶', 0, '🦇', 6340, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (138, '金翅大鹏', '一翅九万里，振翅可起飓风，非大能者镇不住其性。', 16, '天阶', 0, '🦅', 9660, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (139, '云纹青鸾', '青鸾过处云雾自生，可藏行迹，性情温顺通人意。', 16, '地阶', 0, '🪶', 7690, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (140, '赤鬃焰马', '踏火而行，四蹄过处留一串燃痕，奔行百里不歇。', 16, '玄阶', 0, '🐎', 5870, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (141, '雷翼飞蛟', '生双翼，御雷而行，落雷之处焦土遍野。', 16, '天阶', 0, '🐉', 9210, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (142, '纸鹤灵', '符纸所折，载人不足百斤，然价廉易得，散修最爱。', 16, '黄阶', 0, '📃', 3920, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (143, '紫翼天蝠', '翼生紫纹，飞行时周身紫雾弥漫，可迷敌目。', 16, '玄阶', 0, '🦇', 5610, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (144, '风隼', '身小而疾，御之者如乘风，传讯千里可日还。', 16, '黄阶', 0, '🦅', 4180, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (151, '玄甲铁犀', '皮坚如铁，横身一挡可替主人受三击，性慢而忠。', 17, '地阶', 0, '🦏', 7140, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (152, '九尾天狐', '狐尾每增一尾便多一幻术，护主时以幻遮身，以媚惑敌。', 17, '天阶', 0, '🦊', 9370, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (153, '石胎守卫', '以山石封神魂而成，不眠不休守在洞府门口三百载。', 17, '地阶', 0, '🗿', 7460, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (154, '赤眼蛟蜥', '两眼赤红如灯，能吐毒雾成墙，护主时全身鳞甲炸立。', 17, '玄阶', 0, '🦎', 6180, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (155, '千年树妖', '根须盘地，可自地底缚敌，护院最是牢靠。', 17, '地阶', 0, '🌳', 6890, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (156, '白骨犬', '枯骨所化，不知痛、不畏死，主人一声令下便冲阵。', 17, '黄阶', 0, '🐕', 4260, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (157, '玄龟老祖', '背负玄甲，寿逾万年，护身结界可抵元婴一击。', 17, '天阶', 0, '🐢', 9050, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (158, '墨麒麟', '无角之麟，气息厚重压场，邪祟见之不敢近。', 17, '天阶', 0, '🐐', 8940, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (159, '照影猫', '九命之猫，能窥人心念，主人遇险前必先炸毛。', 17, '黄阶', 0, '🐈', 3970, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (160, '铁背苍猿', '臂能举鼎，护主时挡在最前，挨打愈多怒气愈盛。', 17, '玄阶', 0, '🦍', 5640, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (166, '万法源流考', '考证诸天功法源流，一册在手，可辨天下功法之根脚。', 6, '天阶', 0, '📚', 8860, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (167, '山河地理志', '记载九州灵脉、秘境、灵材产地，行商修士必备。', 6, '玄阶', 0, '🗺️', 6410, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (168, '百炼丹方集', '丹修手抄药方八百余则，多处批注：此方慎用。', 6, '地阶', 0, '⚗️', 7730, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (169, '神兵谱', '录古今法宝名器，附其铸造者之辛酸旧事。', 6, '地阶', 0, '🗡️', 7560, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (170, '上古神魔录', '录神魔之战始末，读之者常于梦中见血。', 6, '天阶', 0, '👁️', 9180, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (171, '灵兽驯养经', '自筑基期至化神期的驯兽之法，附灵兽脾性一览。', 6, '玄阶', 0, '🐾', 5980, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (172, '阵道真解', '三百六十阵图详解，破阵者当先识阵。', 6, '地阶', 0, '🕸️', 7090, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (173, '星象推演录', '以星轨推演大劫之期，无人敢信，又无人敢不看。', 6, '玄阶', 0, '🌟', 6230, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (174, '残卷·太初篇', '仅余七页，却引得三派为此血战一场。', 6, '天阶', 0, '📜', 9410, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (175, '草木灵材典', '录天下灵草三千种，附图辨真伪，采药人赖此活命。', 6, '黄阶', 0, '🌱', 4120, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (181, '桃都山', '山有大桃木盘曲三千里，上栖金鸡，日出则天下鸡皆鸣。', 10, '地阶', 1200, '🍑', 6890, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (182, '焚天火域', '地火奔涌不熄，火中藏有火灵，浴火炼器者视之为宝地。', 10, '玄阶', 400, '🌋', 6050, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (183, '九幽黄泉渡', '黄泉之上无舟自渡，渡口舟子只问一句：可悔？', 10, '天阶', 2000, '⛵', 9170, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (184, '听雨古城', '城郭犹在，人皆不见，唯雨声终年不歇，雨落处碑文自现。', 10, '黄阶', 0, '🌧️', 4460, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (185, '星陨海沟', '海沟深不见底，陨星沉眠于此，每逢月圆泛出幽光如潮。', 10, '地阶', 1200, '🌌', 7210, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (188, '七情幻界', '喜、怒、忧、思、悲、恐、惊轮番加身，能守一情不动者，方出此境。', 11, '地阶', 1200, '🎭', 8310, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (189, '镜花水月阵', '所见皆为倒影，所击皆为镜面，破阵之钥从来不在手中。', 11, '玄阶', 400, '🪞', 6120, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (190, '千世轮回劫', '一入此境历千世生死，每世皆忘前尘，能于第三世自悟者万中无一。', 11, '天阶', 2000, '🕸️', 9380, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (191, '无间杀阵', '四面八方皆杀机，不得停、不得退，唯有向前斩出一条血路。', 11, '地阶', 1200, '🗡️', 7890, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (192, '问心桥', '桥长九丈，每行一步便问一桩旧事，答错则坠入忘川。', 11, '黄阶', 0, '🌉', 4570, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (193, '芥子须弥境', '入一微尘而见万里山河，出时外界不过一炷香，识海却已苍老。', 11, '地阶', 1200, '🔍', 7060, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (194, '无相幻阵', '此阵不设形、不设声，闯入者所见所闻皆是自己最怕之物。', 11, '玄阶', 400, '🕳️', 6430, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (195, '落子天元局', '以自身为棋子入局对弈，对手是阵灵，输一子则少一年寿元。', 11, '天阶', 2000, '♟️', 9050, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (196, '无常梦乡', '梦中富贵荣华、妻儿绕膝，醒来方知身已过期三日。', 11, '黄阶', 0, '🌙', 4180, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (197, '千机傀儡廊', '廊中傀儡皆按上古宗师招式出手，过廊可尽习百家之技。', 11, '玄阶', 400, '🎎', 6790, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (198, '倒悬天梯', '天梯倒挂于虚空，上一步便少一寸修为，登顶者修为散尽却道心圆成。', 11, '地阶', 1200, '🪜', 7320, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (199, '一梦浮生阁', '于阁中睡一觉，醒来或已顿悟，或已白发。', 11, '玄阶', 400, '🛏️', 5560, 1, '2026-12-22 09:04:56', '2026-12-22 09:05:24');
INSERT INTO `content_item` VALUES (203, '生骨续脉丹', '断骨可接，经脉可续，服后三日痛如千万蚁行，此后行动如初。', 12, '地阶', 0, '🦴', 7340, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (204, '青囊回春散', '医修随身之物，撒于伤口知痛即止血，不知痛者已是无救。', 12, '黄阶', 0, '🌿', 4980, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (205, '百毒化清丸', '万毒攻心时服之，可将毒素尽数逼入足底，七日不得行路。', 12, '玄阶', 0, '🫧', 6170, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (206, '雪魄凝神丹', '寒渊雪莲炼成，神魂飘摇时含之，识海如落雪般静定。', 12, '地阶', 0, '❄️', 7560, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (207, '龙血生肌膏', '取蛟龙心头血调膏，刀伤剑创一夜可愈，唯留赤纹如龙鳞。', 12, '玄阶', 0, '🩸', 6620, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (208, '回天再造丹', '肉白骨、起沉疴，然服之者须以三成修为相偿。', 12, '天阶', 0, '✨', 9140, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (209, '清心莲子羹', '丹药中难得的温和之物，服之可解药毒、安六神。', 12, '黄阶', 0, '🪷', 3610, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (210, '不灭金身丹', '服后皮肉生金纹，十息之内外伤不侵，唯惧内伤。', 12, '地阶', 0, '🛡️', 7130, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (211, '续命灯芯丸', '以灯芯草裹寿元为丸，重创垂死者可再争一炷香。', 12, '玄阶', 0, '🕯️', 5890, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (212, '鹿茸养元丹', '温养气血，久病体虚者服之，面色自红润如少年。', 12, '黄阶', 0, '🦌', 3860, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (213, '九幽止血散', '魔宗行军常备，血涌如泉者一撒即止，唯药性霸道，用之者夜半怕冷。', 12, '玄阶', 0, '🩹', 5420, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (218, '冲关破境丹', '瓶颈将破未破时服之，一念冲关，成则登堂，败则道基受损。', 13, '地阶', 0, '⚡', 8060, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (219, '洗髓易骨丹', '褪去凡胎浊骨，脱胎换骨一回，痛彻骨髓，此后修行一日千里。', 13, '天阶', 0, '🦴', 8970, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (220, '紫府开窍丹', '神识蒙昧者服之，可强开紫府一窍，从此所见天地清明三分。', 13, '地阶', 0, '🔮', 7280, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (221, '燃血冲霄丹', '燃烧精血换取一时疯涨的灵力，境界可越一级，代价是十年寿数。', 13, '玄阶', 0, '🩸', 6540, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (222, '金丹化纹丹', '金丹将凝者服之，可于丹上烙下一道天纹，威能陡增。', 13, '天阶', 0, '🌕', 8690, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (223, '心魔破障丹', '专克突破时的心魔，服之心如铁石，唯余一念。', 13, '玄阶', 0, '🪨', 5980, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (224, '悟道菩提子', '菩提树下结子，含于舌下入定，顿悟之机比苦修多出七分。', 13, '地阶', 0, '🌳', 7610, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (225, '筑基固本丸', '筑基期弟子常备，可稳固根基，减三成走火入魔之险。', 13, '黄阶', 0, '🪷', 4350, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (226, '淬灵散', '碎灵玉为粉，服之如灌灵泉，一夜涨百日之功，然根基虚浮。', 13, '黄阶', 0, '💠', 3970, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (227, '九转归元丹', '九次炼化九次弃之，最后一炉只余一枚，服之境界归元圆满。', 13, '天阶', 0, '♻️', 9250, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (228, '天河灌顶丹', '服之如天河倒灌泥丸宫，灵力暴涨三成，过则伤经脉。', 13, '地阶', 0, '💧', 7040, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (229, '枯木逢春丹', '道基崩损者服之，可将残基重凝，然十年内不可再进境。', 13, '玄阶', 0, '🌱', 5680, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (233, '噬魂血刀', '刀身以万人血祭而成，每斩一人便长一线，握刀者耳畔常闻低语。', 14, '天阶', 0, '🗡️', 9620, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (234, '九幽冥火幡', '幡起幽火漫天，火不燃皮肉，专烧神魂，中者不觉痛便已魂灭。', 14, '天阶', 0, '🔥', 8830, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (235, '断岳重剑', '剑宽三尺、重八千斤，一剑落下山岳为开，唯需炼体有成者方可执。', 14, '地阶', 0, '⚔️', 7590, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (236, '摄魂钉', '三寸乌钉，打入眉心可摄人神魂，钉在墙上便能审其所知。', 14, '玄阶', 0, '📌', 6340, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (237, '千机弩', '一次上弦三十六矢，矢出如雨，淬毒之物更难防。', 14, '黄阶', 0, '🏹', 4870, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (238, '焚天印', '印成之时天火降世，落印之处方圆百丈化为焦土。', 14, '天阶', 0, '🔺', 9310, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (239, '寒螭鞭', '蛟筋所制，鞭出带霜，抽中者伤口即刻冻裂如瓷器。', 14, '地阶', 0, '🐍', 7120, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (240, '破军枪', '枪有杀气，愈战愈烈，破军之名取其一往无回。', 14, '地阶', 0, '🔱', 7860, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (241, '落魂铃', '轻摇一声人心神恍惚，三摇人魂不归，故魔宗弟子慎用。', 14, '玄阶', 0, '🔔', 6580, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (242, '斩月飞轮', '月牙双轮回旋，出必见血，入则回掌，最难缠的杀器。', 14, '玄阶', 0, '🌗', 6040, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (243, '血煞屠戮剑', '剑饮其主之血方肯出鞘，愈伤愈狠，与主共生共死。', 14, '天阶', 0, '🩸', 9480, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (244, '灵蜂针囊', '囊中养有千只灵蜂针，一放则如群蜂扑人，最难躲闪。', 14, '黄阶', 0, '🐝', 4230, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `content_item` VALUES (248, '宗门戒律录', '铁律三百条，首条曰：不得欺师灭祖。', 6, '黄阶', 0, '📕', 4380, 1, '2026-12-22 09:04:56', '2026-12-22 09:04:56');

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
INSERT INTO `forum_post` VALUES (1, '血无常', '【置顶】宗门戒律第一条：不得欺师灭祖', '戒律三百条，此为第一条。违者：废修为、逐出宗门、追杀千里。望诸弟子谨记。', 5200, 1314, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (2, '白骨真人', '论炼体与炼心孰优孰劣', '炼体者皮糙肉厚一力破万法，炼心者神识如网千里锁敌。依老夫看，都没我一根骨头硬。不服者执法堂领教。', 3400, 880, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (3, '幽冥子', '幽冥鬼市亲历：我只带了三成寿元进去', '子时入市的道友切记：鬼商报价只砍一轮，第二轮他还价就是看上你的寿元了。附避坑清单，阅后即焚。', 4600, 720, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (4, '赤炎老祖', '求破境丹真伪鉴定', '丹坊新收一枚破境丹，丹纹三圈、气味微腥。有人说是赝品，有人说是丹纹独树一帜。懂行的道友掌掌眼。', 2100, 450, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (5, '千面魔君', '万剑坟场捡剑指南（勿外传）', '戌时剑鸣最弱，从东南坡绕开剑气林，见残剑先拜三拜。此帖发完我去坟场蹲点，看看是谁在偷师。', 5800, 903, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (6, '玉面罗刹', '血煞堂招新，只收心狠手辣者', '本堂扩招。要求：一敢下手，二不废话，三听指挥。修为不限，金丹以上可直接面见堂主。', 3900, 666, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (7, '苏九黎', '心魔幻阵第七层卡了三个月，求破', '每次都死在\"故人相认\"那一幕。明知是幻，偏偏醒不过来。过来人道友给个法子，愿以丹方相谢。', 1800, 512, 0, 1, '2026-12-22 09:04:56');
INSERT INTO `forum_post` VALUES (8, '阿蛮', '论道规则：辱骂道友者罚扫藏经阁三月', '新来的道友看过来：论道讲的是以理服人，骂人一时爽，藏经阁扫地扫断腰。文明论道，从你我做起。', 900, 233, 0, 1, '2026-12-22 09:04:56');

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
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-副本线索' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_clue
-- ----------------------------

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
) ENGINE = InnoDB AUTO_INCREMENT = 71 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-档案总表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_codex
-- ----------------------------
INSERT INTO `gx_codex` VALUES (15, 'BJ-003', '驭诡与侵蚀控制 · 王小明研究笔记', '笔记', 'D', '📓', '驯服诡异从不是每分钟都安全的事——记录驾驭的成功率与反噬。', '笔记：破译规则后得到的只是窗口，真正的驾驭是一次独立的豪赌。基础成功率低得令人绝望，多数尝试都以侵蚀反噬收场。王小明研究出稳定器可暂时压住反噬，鬼当铺的鬼墨能瞒过诡异的\"感觉\"。但记住——你每动用一次它的力量，它啃食你的速度就更快一分。唯一稳住局面的办法，是同时驾驭属性相对的诡异，让它们互相制衡，凑齐完整的拼图。', '驾驭,成功率,反噬,拼图,平衡', 1, 0, NULL, 0, '2026-12-22 09:04:57', '2026-12-22 09:04:57');
INSERT INTO `gx_codex` VALUES (18, 'GW-003', '人皮灯笼', '诡物', 'S', '🏮', '用未知材质糊成的灯笼，照亮的地方会\"看见\"本不存在的东西。', '能力：显形高阶诡异。代价：持有者会逐渐分不清自己与灯笼的\"皮肤\"。S 级封存，需意识锚点稳定。', '灯笼,显形,高危', 0, 0, NULL, 0, '2026-12-22 09:04:57', '2026-12-22 09:04:57');
INSERT INTO `gx_codex` VALUES (22, 'BJ-001', '关于\"规则\"的共性', '笔记', 'D', '📝', '所有高危诡异都遵守某种可被识别的规则，破译规则是活下来的关键。', '笔记：规则通常隐藏在重复性行为里——固定的时间、固定的动作、固定的禁忌。记录越多，破译越快。下次进入副本要带好速记本。', '规则,破译,经验', 0, 0, NULL, 0, '2026-12-22 09:04:57', '2026-12-22 09:04:57');
INSERT INTO `gx_codex` VALUES (23, 'BJ-002', '侵蚀初期自查清单', '笔记', 'D', '📝', '如何判断自己是否已被侵蚀：照镜子时先看影子。', '笔记：① 影子是否比身体先动；② 对疼痛的反应是否延迟；③ 是否开始听见不存在的呼吸声。出现两项以上，立即返回据点压制。', '侵蚀,自查,影子', 0, 0, NULL, 0, '2026-12-22 09:04:57', '2026-12-22 09:04:57');
INSERT INTO `gx_codex` VALUES (24, 'GX-015', '鬼绳', '诡异', 'C', '🪢', '以草绳为媒介，套住脖颈便勒杀，复苏后漫天绳索索命。', '规则：听见绳索拖地声立刻远离，绳圈垂到头顶前滚出三米；被草绳勒住时不可挣扎，屏息装死等它松开。弱点：黄金不受鬼力侵扰，金箔裹绳可封。出处：《神秘复苏》王岳体内鬼绳。', '鬼绳,草绳,勒杀,黄金', 0, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (25, 'GX-016', '鬼手', '诡异', 'C', '✋', '飞机上掐人脖颈的无形之手，关押后可被拼接到其他鬼身上。', '规则：脖颈发紧先低头护喉；听见耳边低低数数立刻离座；鬼手只在阴影里摸人，灯亮时不换座。出处：《神秘复苏》飞机鬼掐人事件。', '鬼手,掐人,航班,拼图', 0, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (26, 'GX-017', '人偶娃娃', '诡异', 'C', '🎎', '301 室衣柜里的人偶，触碰触媒即被盯上，锁进柜子也会换位置。', '规则：不碰它的头发与衣物；把它锁进柜子后无论听见什么都别再开门；柜里传出童谣立刻离开。破解：找到并彻底破坏人偶本体。出处：《神秘复苏》九栋 301 室人偶娃娃事件。', '人偶,童谣,301,媒介', 0, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (27, 'GX-018', '鬼镜', '诡异', 'B', '🪞', '民国驭鬼者关押厉鬼的容器，镜中可留影，复活需有人接应并放出镜中一只鬼。', '规则：镜中倒影先动立刻背身；镜中人数与现实不符不可再看第二眼；绝不可把手贴上镜面。出处：《神秘复苏》鬼镜、镜中鬼。', '鬼镜,镜中鬼,容器,复活', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (28, 'GX-019', '报纸鬼', '诡异', 'B', '📰', '染血旧报纸成精，拓印人脸、篡改记忆，一直在寻找一张「脸」。', '规则：不读报上寻人启事；不在报纸空白处签名；报纸自己翻页时扣住版面立刻离开。出处：《神秘复苏》染血旧报纸、报纸鬼。', '报纸,拓脸,改忆,寻人启事', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (29, 'GX-020', '人头气球', '诡异', 'A', '🎈', '中山市上空成片的红气球，系住厉鬼吊离地面压制，也会把带灵异气息的人一起带走。', '规则：别抬头直视气球下的东西；被盯上时收敛灵异气息装作普通人；细线缠腕不可拉扯，屏息等它松开。出处：《神秘复苏》中山市人头气球事件、红色气球。', '红气球,人头气球,压制,中山市', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (30, 'GX-021', '哭坟鬼', '诡异', 'A', '🕯️', '孝衣白帽、白布遮脸，跪伏坟头哭泣；哭声即必死规律，距离优先且可叠加。', '规则：听见哭声立刻背离声源离开；绝不能落泪；远离哭得最响的人。它没有鬼域，恐怖程度不弱于敲门鬼。出处：《神秘复苏》第 426 章哭坟鬼上车。', '哭坟鬼,哭声,叠加,遮脸布', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (31, 'GX-022', '鬼衣', '诡异', 'B', '🥻', '旧寿衣成精，穿上刀枪不入、水火不侵，却持续杀死宿主直至复苏成新的鬼衣。', '规则：绝不可试穿；一旦穿上别硬扯，先解开左襟第三颗衣扣；听见有人夸「合身」立刻离开。出处：《神秘复苏》鬼衣/寿衣设定。', '寿衣,鬼衣,绝对防御,尸化', 0, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (32, 'GX-023', '鬼敲门录音', '诡异', 'C', '🎧', '七秒敲门声的音频版诅咒：听过即被标记，第三夜敲门鬼找上门。', '规则：不外放、不戴耳机听超过一秒；听过的人当晚必须开灯、有人作伴；删净源文件前不要转发。出处：《神秘复苏》鬼敲门诅咒可通过录音传播。', '敲门声,录音,诅咒传播,标记', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (33, 'GX-024', '鬼婴', '诡异', 'C', '🍼', '会「长大」的灵异：一看见、二触碰、三听到、四呼吸阴霾，最终蜕变为饿死鬼。', '规则：不与它对视；不让它碰到皮肤；听见啼哭别循声去找，退到有光处。趁它尚未「听见」前封锁。出处：《神秘复苏》鬼婴/饿死鬼成长四阶段。', '鬼婴,四阶段,看见,触碰', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (34, 'GX-025', '鬼橱', '诡异', 'B', '🗝️', '民国古董木橱，先替它做两件事，再满足你一个愿望——得一切，亦失一切。', '规则：不对鬼橱说自己想要什么；它开出的条件先看清代价；愿望实现后立刻离开，别再提第二个。出处：《神秘复苏》鬼橱、两个条件换一个要求。', '鬼橱,愿望,交易,两个条件', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (35, 'GX-026', '柴刀鬼', '诡异', 'A', '🪓', '凯撒大酒店过道里的守门人，听见劈柴声便意味着他闻到了生人气。', '规则：听见劈柴声别回头，先退进亮绿灯的房间；别在过道奔跑；别碰燃烧的绿色炉火。出处：《神秘复苏》凯撒大酒店灵异事件。', '凯撒大酒店,柴刀鬼,炉火,十三号房', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (36, 'GX-027', '鬼钢琴', '诡异', 'A', '🎵', '凯撒大酒店音乐厅无人自弹的黑色钢琴，曲成八音盒诅咒：曲不停不死，曲终必死。', '规则：曲终前必须找到下一只八音盒；演奏中途别靠近钢琴、别碰琴键；曲中响起掌声立刻捂耳离开。出处：《神秘复苏》八音盒诅咒、鬼钢琴。', '钢琴,八音盒,诅咒,凯撒大酒店', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (37, 'GX-028', '干尸新娘', '诡异', 'S', '🏮', '荒岭鬼宅里凤冠霞帔的干尸新娘，招魂唤名、无视鬼域，红灯笼是它挑新郎的眼睛。', '规则：不应宅内唤名；红灯笼灭后不踏进正堂；不掀盖头、不碰喜床红烛。出处：《神秘复苏》荒岭鬼宅干尸新娘（鬼新娘）。', '鬼新娘,干尸新娘,招魂,红灯笼', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (38, 'GX-029', '幽灵船', '诡异', 'S', '🗺️', '海雾中浮现的无灯旧船，船长寻觅接舵之人，航海图只在浮现前五分钟显现坐标。', '规则：不接船长递来的船舵；雾笛响时远离船舷、别往雾里看；五分钟内按坐标撤离，过时勿再登船。出处：《神秘复苏》幽灵船事件。', '幽灵船,船长,航海图,雾笛', 1, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (39, 'GX-030', '鬼喊人', '诡异', 'B', '🪞', '从不露面，只在身后用最熟悉的声音喊你名字，一回头便再也回不来。', '规则：听见身后喊名绝不回头、不应声、不停步；要确认身后动静，先用镜子照，且必须站在有路灯的地方。出处：《神秘复苏》鬼喊人（身后喊名，回头必死）。', '鬼喊人,喊名,回头,镜子', 0, 0, NULL, 0, '2026-12-22 09:26:06', '2026-12-22 09:26:06');
INSERT INTO `gx_codex` VALUES (65, 'PD-1797903066743', '鬼绳 · 杀人规则（本人破译）', '诡异', 'C', '👁', '记住：被草绳勒住时不可挣扎，屏住呼吸装死，等它自己松开。　【地点】大昌市西郊 · 废弃纺织仓库', '本人在鬼域中亲手破译的杀人规则：\n记住：被草绳勒住时不可挣扎，屏住呼吸装死，等它自己松开。　【地点】大昌市西郊 · 废弃纺织仓库\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）', '破译,副本,个人发现', 1, 0, 'test', 0, '2026-12-22 09:31:07', '2026-12-22 09:31:06');
INSERT INTO `gx_codex` VALUES (66, 'GW-001', '鬼橱', '诡物', 'B', '🗝️', '民国传下的古董木橱，替它办成两件事，就能换一个愿望。', '能力：以两个条件换一个要求，所求之物必会应验。代价：得一切亦失一切，愿望总会以另一种方式索回代价；不可再提第二个愿望。封存：置于无人的旧宅西厢，不向它开口。', '鬼橱,愿望,交易,代价', 1, 0, NULL, 0, '2026-12-22 09:37:19', '2026-12-22 09:37:19');
INSERT INTO `gx_codex` VALUES (67, 'GW-002', '鬼镜', '诡物', 'A', '🪞', '民国驭鬼者留下的镜面容器，可关押厉鬼、留存倒影。', '能力：把厉鬼封在镜中；镜中留影可与现实呼应。代价：镜中倒影会先于本体动作，复活需有人接应并放出镜中一只鬼；绝不可把手贴上镜面。', '鬼镜,容器,关押,倒影', 0, 0, NULL, 0, '2026-12-22 09:37:19', '2026-12-22 09:37:19');
INSERT INTO `gx_codex` VALUES (68, 'AJ-001', '大昌市第七中学 · 鬼敲门事件', '案件', 'A', '📁', '一段七秒的敲门录音在城内疯传，听过的人第三夜都听见自家门被敲响。', '背景：最早出现在大昌市第七中学的晚自习，随后经网络与录音扩散。敲门声共七下，听完即被标记，第三夜鬼敲门必至。规律：堵住耳朵可隔绝音频版诅咒，但真正被缠上的人逃不掉。处置：回收并销毁全部录音源文件，封锁传播链。关联诡异：敲门鬼。', '大昌市,第七中学,鬼敲门,录音,敲门鬼', 1, 0, NULL, 0, '2026-12-22 09:37:19', '2026-12-22 09:37:19');
INSERT INTO `gx_codex` VALUES (69, 'AJ-002', '鬼邮局 · 送信事件', '案件', 'A', '📮', '废弃邮局深夜亮灯，邮差按名单送信，收信人三日内必死。', '背景：大昌市老城区一处停用多年的邮局，夜里仍有人穿着旧式邮服投递信件。信上写着收信人的名字与死期，无法拒收、无法退回。规律：不要拆信、不要签收、不要替别人代收；名单每夜更新。处置：追查邮局入口与送信路线，阻断投递。关联诡异：鬼邮局、邮差。', '鬼邮局,邮差,送信,名单,死期', 1, 0, NULL, 0, '2026-12-22 09:37:19', '2026-12-22 09:37:19');
INSERT INTO `gx_codex` VALUES (70, 'AJ-003', '大昌市 · 鬼湖事件', '案件', 'S', '🌊', '城郊废弃水库一夜成“湖”，水面下浮着不属于任何人的尸体，打捞者无一生还。', '背景：鬼湖形成后水面不断扩大，湖中灵异可把靠近者拖入水底；潜水与打捞均告失败。规律：无风起浪、水面倒映出不该有的建筑时立即远离；不要触碰湖中漂来的东西。处置：以 S 级标准封锁湖区，禁止任何民间靠近。关联诡异：鬼湖、湖中水鬼。', '鬼湖,水库,封锁,水鬼,最高优先级', 1, 0, NULL, 0, '2026-12-22 09:37:19', '2026-12-22 09:37:19');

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
) ENGINE = InnoDB AUTO_INCREMENT = 37 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-委托任务' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_commission
-- ----------------------------
INSERT INTO `gx_commission` VALUES (11, '第七高中事件【敲门鬼】· 探查', '第七高中', 'S', '高中接连出事，走廊传出诡异敲门声，进入校园探查源头。', '极高', '听见敲门声即被标记，身上长尸斑持续走向死亡。', 1200, '校内监控拍到空走廊里有人形轮廓停在门前，随后敲门声响起。凡听到者，第三天开始皮肤出现尸斑，医学无法解释。本源级诡异，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (12, '弘法寺地下事件【鬼眼】· 探查', '弘法寺地下', 'S', '寺庙下方封闭地下鬼域，前人进入无一生还，探查这只灵异。', '极高', '十层鬼域，制造幻觉、冻结目标、操控空间，探查压制极强。', 1200, '弘法寺下方发现一处不存在的地宫入口，踏入者眼前会展开层层幻境。据说鬼眼共有十层鬼域，越往下越难自拔。本源级诡异，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (13, '富仁商场事件【无头鬼影】· 探查', '富仁商场 & 黄岗村', 'S', '商场持续有人消失，影子里藏杀机，追踪无头鬼影。', '极高', '潜藏影子偷袭，能吞噬别的灵异、夺取对方能力。', 1200, '商场监控显示，失踪者最后都是独自走进自己的影子。此灵异后来在黄岗村扎根，能吞噬其他灵异壮大自身。本源级，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (14, '黄岗村事件【鬼差】· 探查', '黄岗村', 'S', '村落灵堂棺椁滋生灵异，整村成为其活动范围，进入即落入循环。', '极高', '单独行动者更易被袭，吞噬灵异碎片变强、压制其他诡异。', 1200, '黄岗村灵堂的棺椁自己合上又打开，进村的人反复经历同一天。鬼差游荡村中，专挑落单者。本源级，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (15, '旧民国邮局事件【鬼邮局】· 探查', '旧民国邮局', 'S', '中立大型灵异区域，信使徘徊，可接任务换线索与灵异物品，代价沉重。', '极高', '六点熄灯后全部规则解锁；靠信件、地址运行，交易伴随巨大风险。', 1000, '旧民国邮局常年亮着灯，信使送来没有寄件人的信。这里可以交易线索与灵异物品，但每一笔都需以任务相换，代价沉重。诡异无法消灭，只遵循自身规则。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (16, '桃源古宅事件【鬼画】· 探查', '桃源古宅', 'S', '民国古宅挂一幅古画，画内自成世界，进去的人再没走出来。', '极高', '将人和灵异拉入画中世界，制造傀儡，不断吞噬扩张鬼域。', 1200, '桃源古宅正厅挂着一幅古画，画中庭院有人走动。靠近者会被拉入画中，成为画里的傀儡。本源级，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (17, '黑水湖事件【鬼湖】· 探查', '黑水湖', 'S', '黑水湖常年平静，湖底埋棺椁，靠近湖边者无故失踪。', '极高', '湖水隔离、封存灵异，拉扯靠近者沉底，持续侵蚀闯入者。', 1200, '黑水湖水面从不结冰也不起浪，湖底却沉着数具棺椁。靠近者会被无形的手拖入水中。湖水能封存灵异。本源级，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (18, '大昌市阴霾事件【饿死鬼】· 探查', '大昌市', 'S', '整座城市被黑色阴霾覆盖，阴霾中的灵异不断成长，危机四起。', '极高', '标记目标、依靠声音追杀，成型后笼罩全城吞噬其他灵异壮大。', 1200, '大昌市上空阴霾不散，夜里能听见饥饿的吞咽声。饿死鬼靠声音追杀，完全成型后将笼罩全城。本源级，无法消灭。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (19, '灵异班车事件【鬼公交】· 探查', '灵异班车', 'A+', '无固定站点的公交，穿梭现实与鬼域之间，搭上不知被送往何处。', '极高', '上车须守车上规矩，违规触发死亡规律；本身是移动灵异通道。', 1000, '一辆没有线路牌的公交，只在午夜出现，站点不在任何地图上。上车者须遵守车内规矩，违规者再没下车。它是移动的灵异通道。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (20, '陈家庄事件【半面尸】· 探查', '陈家庄', 'S', '陈家庄灵异源头，半面尸游荡其间，照面者无一幸免。', '极高', '命中者全部能力与灵异威力削减一半，所驭厉鬼化虚假幻象无法释放真实力量。', 1200, '陈家庄的半面尸只在人回头时现身。凡被它攻击命中，能力、灵异威力削减一半，驾驭的厉鬼会变成仅存外形的虚假幻象，无法释放任何真实灵异力量。诡异无法消灭，只遵循自身规则。', 1, '2026-12-22 09:04:57');
INSERT INTO `gx_commission` VALUES (21, '城东网吧 · 敲门录音', '大昌市城东 · 逐日网吧', 'C', '一段七秒的敲门录音在网吧与小区群里疯传，听过的人都在第三天夜里听见自家门被敲响，需溯源回收。', '中', '不要把录音外放，不要戴耳机听超过一秒；已听过的人当晚别独处。', 190, '录音只有七秒：咚、咚、咚三声，画面一片漆黑。传播的人只当是搞笑音频，却不知道这正是鬼敲门诅咒的扩散方式——听到敲门声即被标记，第三天夜里它会准时找上门。音频版诅咒只能覆盖低级目标，堵住耳朵就能隔绝，删干净所有源文件是眼下唯一的办法。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (22, '大昌市妇幼保健院 · 夜半婴啼', '大昌市 · 妇幼保健院旧产房', 'C', '旧产房夜半传出婴儿啼哭，有人看见青黑色婴孩贴着地面爬行，需确认鬼婴处在哪个成长阶段。', '中', '别与它对视；别让它的皮肤碰到你；听见哭声别循声去找。', 180, '鬼婴是一种会「长大」的灵异：第一阶段只能被看见；第二阶段开始触碰；第三阶段声音就能索命；第四阶段吐纳阴霾、吞噬其他厉鬼。它来自一名死去的负责人体内。趁着它还没「听见」，封锁旧产房，还来得及。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (23, '民国古宅 · 鬼橱交易', '大昌市 · 城中村拆迁区民国古宅', 'B', '拆迁工地挖出一栋民国古宅，西厢的古董木橱能实现愿望，先后三名拾荒者暴富后横死，需查封。', '高', '别对着木橱许愿；若已经许愿，别回头再提第二个条件。', 300, '鬼橱立在西厢第二间，漆皮剥落，橱门总关不严。它会先让你替它做两件事，做完便满足你一个愿望——可它给的每样东西，都会从别处扣走。当年有人在典当行吃过它的亏，反手逼着老板高价收下一枚金戒指。得一切，亦失一切。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (24, '老城区夜路 · 鬼喊人', '大昌市老城区 · 背街小巷', 'B', '夜班工人下班途中接连失踪，幸存者说身后有人喊自己小名，一回头就昏了过去，需查清鬼喊人规律。', '高', '听见身后喊名字，别回头、别应声、别停下。', 280, '鬼喊人从不露面，只在身后用最熟悉的声音喊你的名字——可能是母亲的、同事的，甚至是你自己的。只要回头，就再也回不来了。幸存者说，它喊的第二声会变成你心里最放不下的那个人。应对方法只有一个：不回头一直走，走到灯亮的地方，或者借镜子看清身后。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (25, '凯撒大酒店 · 十三号房', '大京市 · 凯撒大酒店', 'A', '停业酒店十三号房与三十一号房长期挂维修，住客能听见劈柴声，需入内查明旧铁炉与柴刀鬼的来历。', '极高', '别碰发绿的炉火；听见劈柴声，先退进亮绿灯的房间。', 480, '凯撒大酒店表面停业多年，内里却像一座关押厉鬼的炉膛。十三号房的旧铁炉烧着不发烫的绿火，能灼烧、压制体内的灵异；过道里游荡着扛柴刀的守门人，听见劈柴声就说明他闻到了生人气。有人留下的字条只写着三十一号房，而鬼橱给出的却是十三号——两个房间都在同一座酒店里。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (26, '凯撒大酒店 · 停不下的八音盒', '大京市 · 凯撒大酒店二层音乐厅', 'A', '二层音乐厅半夜自己响起钢琴曲，听过的人被一段停不下来的曲子缠上，需找到琴声与八音盒的关联。', '极高', '别让音乐停下；曲子结束前必须找到下一只八音盒。', 500, '音乐厅中央摆着一架无人弹奏的黑色钢琴，琴键自己沉浮。这段曲子被刻进八音盒后成了要命的诅咒：音乐不停，人就死不了；可曲子总有放完的时候，音乐一停，听的人必死无疑。有人亲手把八音盒交出去时只说了一句：能撑几天，看它心情。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (27, '荒岭鬼宅 · 干尸新娘', '小春市 · 荒岭鬼宅', 'S', '荒岭深处一座木宅终年挂着两盏红灯笼，投宿的男子全被留下成亲，需核验鬼新娘的招魂规律。', '极高', '别应宅内唤名；红灯笼灭后别进正堂；别掀新娘盖头。', 1100, '木宅正厅点着红烛，凤冠霞帔的新娘端坐在喜床上，盖头下却是一具干尸。它会招魂——叫你的名字、唤你的祖辈，把人硬拖进这场办不完的婚事里；招魂时甚至无视鬼域，还能召来别的厉鬼作陪嫁。门楣上那两盏红灯笼，就是它挑新郎的眼睛。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (28, '东海 · 幽灵船', '东海 · 无风海域', 'S', '海雾最浓时浮出一艘无灯旧船，航海图只在浮现前五分钟显现坐标，船长在等一个接舵的人。', '极高', '别接船长的舵；听见雾笛声远离船舷；过时不要再登船。', 1200, '幽灵船没有灯，船身斑驳，甲板上堆着不属于这个年代的旧物。它只在海雾最浓时浮现，航海图提前五分钟才会显出坐标。船长在船上等了很久，只想找个人替他把舵。曾经有一辆灵异公交与它迎面对撞——那一撞，让半辆公交的司机彻底死机。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (29, '西郊仓库事件【鬼绳】· 探查', '大昌市西郊 · 废弃纺织仓库', 'C', '废弃仓库夜夜传出绳索拖地声，梁上垂着打转的绳圈，疑为鬼绳作祟，需查清源头并封存。', '中', '听见绳索拖地声勿抬头；绳圈垂到头顶前滚出三米。', 160, '仓库深处的绳垛夜里自己动了。鬼绳以草绳为媒介，套住谁的脖子就勒死谁，复苏后漫天绳索索命。黄金不受鬼力侵扰，用金箔裹住草绳便能将它封存带走。', 1, '2026-12-22 09:26:06');
INSERT INTO `gx_commission` VALUES (30, '航班鬼掐人事件【鬼手】· 探查', '大昌市飞往大京市的夜航航班', 'C', '夜航客舱有乘客被看不见的手掐住脖颈窒息，需登机查明源头并关押。', '中', '脖颈发紧先低头护喉；听见耳边低低数数立刻离座。', 170, '巡航之后客舱灯暗下来，有乘客突然像被看不见的手掐住脖子，指缝间全是青紫指印。鬼手依附在座椅与阴影里，专挑松懈的乘客下手。有人在这一航班上将它关押，后来还把这只手与别的东西拼在了一起。', 1, '2026-12-22 09:26:07');
INSERT INTO `gx_commission` VALUES (31, '九栋 301 室事件【人偶娃娃】· 探查', '老城区九栋居民楼 301 室', 'C', '301 室住户接连失踪，屋内一具人偶娃娃被反复锁进柜子却总换位置，需核实触媒与摧毁之法。', '中', '勿碰人偶的头发与衣物；锁进柜子后别再开门。', 150, '301 室空置多年，有人误触了人偶娃娃的触媒，从此被它盯上。它会顺着门缝、衣柜、床底一点点靠近；夜里还会在柜子里唱童谣。唯有彻底破坏人偶本体，才能摆脱它。', 1, '2026-12-22 09:26:07');
INSERT INTO `gx_commission` VALUES (32, '民国旧宅事件【鬼镜】· 探查', '城南 · 民国旧宅地下收藏室', 'B', '旧宅地窖立着一面民国大镜，镜中人影会自己行动，此前对镜留影者再未出来，需调查这具容器。', '高', '镜中倒影先动立刻背身；不要对着镜子数人。', 300, '这面镜子并不只是灵异物品——它是民国时期驭鬼者用来关押厉鬼的容器。镜中封存着数道影子，它们记得自己死时的模样。想借镜复生，必须有人在外接应，代价是放出镜中的一只鬼。', 1, '2026-12-22 09:26:07');
INSERT INTO `gx_commission` VALUES (33, '大京市酒店事件【报纸鬼】· 探查', '大京市 · 旧酒店 8 层档案室', 'B', '酒店住客陆续忘记自己的姓名与亲属，只反复念叨一张不存在的报纸，需查清染血旧报纸来源。', '高', '勿读寻人启事；勿在报纸空白处签下名字。', 320, '一份染血的旧报纸叠在档案室铁柜里，报头日期无法辨认。被它拓过脸的人，记忆会像铅字一样被重排。报纸鬼一直在找一张脸——千万别让自己的脸出现在版面上，更别在空白处签下名字。', 1, '2026-12-22 09:26:07');
INSERT INTO `gx_commission` VALUES (34, '中山市事件【人头气球】· 探查', '中山市 · 老城区夜空', 'A', '中山市夜空飘起成片红气球，气球下吊着人形轮廓，有驭鬼者抬头后当场被带走，需查明规律。', '极高', '别抬头直视气球下的东西；细线缠上手腕别扯。', 450, '红气球不是凶器，恰恰相反：它把厉鬼系住、吊离地面，飞得越高压得越稳。可它不认人——只要身上带着灵异气息，一经确认就会被当成厉鬼一起吊走。中山市上空已飘着上百只，没人知道它们要把什么带去哪里。', 1, '2026-12-22 09:26:07');
INSERT INTO `gx_commission` VALUES (35, '小春市荒岭事件【哭坟鬼】· 探查', '小春市 · 荒岭坟场', 'A', '荒岭坟场夜里传来成片哭声，靠近者跟着落泪而亡，需查清坟丘位置与哭声规律。', '极高', '听见哭声立刻背离声源走；别哭、别停留。', 480, '荒岭坟场中央有一座新坟，孝衣白帽、白布遮脸的身影跪在坟前。哭声一起，周围人便跟着落泪，落泪者当场毙命。它没有鬼域，但哭声优先级极高，会先杀离它最近的活人，且人越多、空间越小，哭声叠得越快。', 1, '2026-12-22 09:26:07');
INSERT INTO `gx_commission` VALUES (36, '老城区寿衣铺事件【鬼衣】· 探查', '老城区 · 福寿寿衣铺', 'B', '寿衣铺橱窗里那套旧寿衣夜里会自己换位置，试穿者刀枪不入，数日后却成了铺里的新模特，需查封。', '高', '切莫试穿；已经穿上的别硬扒，先解左襟第三颗扣。', 310, '老板说这套寿衣是老主顾生前定下的，没来得及取。穿上的人刀枪不入、水火不侵，可它每时每刻都在把活人往里「收」：先是怕冷，后是关节僵硬，最后脸色像纸扎。等它彻底收紧，宿主就成了新的鬼衣。', 1, '2026-12-22 09:26:07');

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
) ENGINE = InnoDB AUTO_INCREMENT = 25 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-副本实例' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_instance
-- ----------------------------
INSERT INTO `gx_instance` VALUES (24, 'ywh', 18, '大昌市阴霾事件【饿死鬼】· 探查', '大昌市', 'S', 'esi', '进行中', '{\"current\":\"s1\",\"visited\":[\"s1\"],\"searched\":[],\"revealed\":[\"s1\",\"s2\",\"s4\"],\"ruleOptions\":[\"绝不能让它吞噬足够的灵异完全成型，否则整座城都会被笼罩。\",\"尽量保持安静，它被声音标记后会沿声追杀。\",\"幸存者称：进入回声强的区域时，制造多个假声混淆它的判断。\"],\"trueIdx\":2,\"trueOrig\":1,\"trueRule\":\"幸存者称：进入回声强的区域时，制造多个假声混淆它的判断。\",\"deduced\":false,\"deduceTries\":0,\"traded\":false,\"contained\":false,\"tamed\":false,\"events\":[\"进入鬼域：大昌市被黑色阴霾吞没，细碎的咀嚼声从四面八方传来。它记住了你的脚步声，正在黑暗里朝你靠近。\"]}', '幸存者称：进入回声强的区域时，制造多个假声混淆它的判断。', 1, 0, 2, '', '2026-12-22 09:47:25', NULL);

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
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-我的仓库物资' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_inventory
-- ----------------------------
INSERT INTO `gx_inventory` VALUES (1, 'admin', 1, '基础压制药剂', '压制药剂', '💊', 3);
INSERT INTO `gx_inventory` VALUES (2, 'admin', 3, '封印胶带', '封印胶带', '🩹', 2);
INSERT INTO `gx_inventory` VALUES (3, 'admin', 6, '王小明·精神稳定器', '驭鬼辅助', '🧠', 1);
INSERT INTO `gx_inventory` VALUES (4, 'admin', 7, '鬼当铺·镇魂鬼墨', '驭鬼辅助', '🖋️', 1);
INSERT INTO `gx_inventory` VALUES (5, 'ywh', 8, '驭鬼契机', '驭鬼辅助', '🗝️', 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-鬼当铺交易记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_pawn_trade
-- ----------------------------
INSERT INTO `gx_pawn_trade` VALUES (1, 'admin', 'W-02', '一条失踪者的线索', '线索', '中', '🔎', '问诗', '在九栋 301 室找到那本写满名字的日记，抄下其中写有名字的那一页。', 'C', 120, 4, 14, '档案线索：失踪者下落', '待履约', '2026-12-22 09:04:57', NULL);
INSERT INTO `gx_pawn_trade` VALUES (2, 'ywh', 'W-03', '一次契约契机', '契机', '高', '🗝️', '替身', '独自在寿衣铺的试衣间待到天亮，不得试穿任何一件寿衣。', 'A', 300, 8, 24, '驭鬼契机：驾驭成功率 +40%（一次）', '已完成', '2026-12-22 09:48:18', '2026-12-22 09:48:21');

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
INSERT INTO `gx_pawn_wish` VALUES (1, 'W-01', '镇魂鬼墨一锭', '灵异物品', '低', '🖋️', '书写镇魂符，驾驭时可稳定诡异、抵消反噬。', '取墨', '前往民国旧宅的鬼镜暗格取回一锭鬼墨，全程不得与镜中倒影对视。', 'D', 60, 2, 8, '鬼当铺·镇魂鬼墨 ×1', 10);
INSERT INTO `gx_pawn_wish` VALUES (2, 'W-02', '一条失踪者的线索', '线索', '中', '🔎', '指向某位失踪住户最后出现的时间与地点。', '问诗', '在九栋 301 室找到那本写满名字的日记，抄下其中写有名字的那一页。', 'C', 120, 4, 14, '档案线索：失踪者下落', 20);
INSERT INTO `gx_pawn_wish` VALUES (3, 'W-03', '一次契约契机', '契机', '高', '🗝️', '大幅提升下一次驾驭诡异的成功率，仅此一次。', '替身', '独自在寿衣铺的试衣间待到天亮，不得试穿任何一件寿衣。', 'A', 300, 8, 24, '驭鬼契机：驾驭成功率 +40%（一次）', 30);
INSERT INTO `gx_pawn_wish` VALUES (4, 'W-04', '王小明的研究手稿', '灵异物品', '极高', '🧠', '王小明关于灵异制衡与侵蚀压制的核心手稿残页。', '雾中取物', '潜入幽灵船的货舱取回沉在舱底的手稿，全程不得接过船舵、不得应答雾笛。', 'S', 700, 14, 36, '王小明手稿：永久压制侵蚀增速', 40);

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
  `alias` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '别名/俗称',
  `category` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '诡异类别',
  `survival_rate` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '已登记生还率',
  `rewards` varchar(400) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '高额回报条目',
  `danger` int NOT NULL DEFAULT 0 COMMENT '危险度 0-100',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_gx_realm_code`(`code` ASC) USING BTREE,
  INDEX `idx_gx_realm_zone`(`zone` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 155 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-探索鬼域目录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_realm
-- ----------------------------
INSERT INTO `gx_realm` VALUES (6, 'R-06', '鬼当铺', 'pawn', '特', '🏮', '两界之间的长明巷', '柜台后的东西没有脸', '不见底的货架', '诡异无法消灭，交易只有生死博弈，不存在善意。你提出线索、契机或灵异物品，它便开出对等价值的任务——价值越高，代价越重。', '提出所求须以任务相换；交易一旦达成，生死自负。', '鬼当铺不收容、不契约，只做等价交换。镇魂鬼墨等流通物可在此换取。', '所求之物 · 对等任务 · 生死自负', NULL, 10, 1, '2026-12-22 09:04:57', '长明巷柜台', '中立类 · 两界之间', '', '', 60);
INSERT INTO `gx_realm` VALUES (87, 'R-01', '西郊仓库事件【鬼绳】', 'explore', 'C', '🪢', '大昌市西郊 · 废弃纺织仓库', '夜里拖行的草绳与悬空的绳圈', '游荡低阶诡异 ×2', '仓库深处的绳垛夜里自己动了，一根打了死结的草绳垂在梁上打转，像在等谁的脖子。', '听见绳索拖地声勿抬头；绳圈垂到头顶前滚出三米；被勒住别挣扎。', '鬼绳可契约收服，属性血，可驱使草绳缚住目标一瞬。', '诡币 · 规则笔记 · 血属性契约机会', 29, 10, 1, '2026-12-22 09:26:07', '绳垛索命', '民俗类 · 废弃纺织仓库', '', '', 32);
INSERT INTO `gx_realm` VALUES (88, 'R-02', '航班事件【鬼手】', 'explore', 'C', '✋', '大昌市飞往大京市的夜航航班', '看不见的手与脖颈上的青紫指印', '游荡低阶诡异 ×2', '巡航后客舱灯暗下，有人捂着脖子尖叫，指缝间全是青紫指印。', '脖颈发紧先低头护喉；耳边传来数数声立刻离座；灯亮时别换座。', '鬼手可契约，属性影，可隔空掐锁目标咽喉。', '诡币 · 规则笔记 · 影属性契约机会', 30, 20, 1, '2026-12-22 09:26:07', '机舱里的手', '交通类 · 夜航客机', '', '', 34);
INSERT INTO `gx_realm` VALUES (89, 'R-03', '九栋 301 室事件【人偶娃娃】', 'explore', 'C', '🎎', '老城区九栋居民楼 301 室', '被锁进柜里还会自己换位置的人偶', '游荡低阶诡异 ×1', '301 室衣柜每晚传出木头碰撞声，打开柜门，人偶娃娃坐在里面，正朝你看。', '别碰它的头发与衣物；锁进柜子后别再开门；童谣一响立刻离开。', '人偶娃娃可契约，属性梦，能把人拖进它的童谣里。', '诡币 · 线索笔记 · 梦属性契约机会', 31, 30, 1, '2026-12-22 09:26:07', '衣柜娃娃', '民居类 · 老式居民楼', '', '', 30);
INSERT INTO `gx_realm` VALUES (90, 'R-04', '民国旧宅事件【鬼镜】', 'explore', 'B', '🪞', '城南 · 民国旧宅地下收藏室', '镜中自己会动的人影', '游荡中阶诡异 ×2', '地窖立着一面等身大镜，镜里的房间比现实多一扇门，门后站着人。', '倒影先动立刻背身；镜中人多出来别数第二遍；别把手贴上镜面。', '镜中鬼可契约，属性梦，能把人拖进镜面另一侧。', '诡币 · 旧宅笔记 · 梦属性契约机会', 32, 40, 1, '2026-12-22 09:26:07', '镜中多出的门', '古宅类 · 民国地窖', '', '', 52);
INSERT INTO `gx_realm` VALUES (91, 'R-05', '大京市酒店事件【报纸鬼】', 'explore', 'B', '📰', '大京市 · 旧酒店 8 层档案室', '铁柜里自己翻页的染血旧报纸', '游荡中阶诡异 ×2', '档案室的铁柜半夜传出翻页声，一份旧报纸摊在桌上，铅字正自己重排。', '别看寻人启事；别在空白处签名；报纸自己翻页就扣住离开。', '报纸鬼可契约，属性影，可短暂篡改目标记忆。', '诡币 · 旧报纸残页 · 影属性契约机会', 33, 50, 1, '2026-12-22 09:26:07', '自己翻页的报纸', '报刊类 · 酒店档案室', '', '', 54);
INSERT INTO `gx_realm` VALUES (92, 'R-17', '中山市事件【人头气球】', 'explore', 'A', '🎈', '中山市 · 老城区夜空', '吊着人形轮廓的红气球群', '游荡高危诡异 ×3', '夜色里成百上千只红气球浮在半空，细线那头连着听不清的呼吸声。', '别抬头直视气球下的东西；收起身上的灵异气息装普通人；细线缠腕别扯。', '人头气球可契约，属性时，能把目标短暂吊离地面压制。', '诡币 · 高额回报 · 时属性契约机会', 34, 60, 1, '2026-12-22 09:26:07', '红气球', '都市类 · 老城夜空', '', '', 74);
INSERT INTO `gx_realm` VALUES (93, 'R-18', '小春市荒岭事件【哭坟鬼】', 'explore', 'A', '🕯️', '小春市 · 荒岭坟场', '孝衣白帽跪伏坟头的身影', '游荡高危诡异 ×2', '荒岭坟场尽头跪着穿孝衣的身影，白布遮脸，哭声一起整片坟场都跟着回响。', '听见哭声立刻背离声源走；别哭别落泪；远离哭得最响的人。', '哭坟鬼可契约，属性雾，遮脸布一响便压得目标泪流不止。', '诡币 · 高额回报 · 雾属性契约机会', 35, 70, 1, '2026-12-22 09:26:07', '坟头孝衣', '民俗类 · 荒岭坟场', '', '', 76);
INSERT INTO `gx_realm` VALUES (94, 'R-19', '老城区寿衣铺事件【鬼衣】', 'explore', 'B', '🥻', '老城区 · 福寿寿衣铺', '橱窗里会自己换位置的玄色旧寿衣', '游荡中阶诡异 ×1', '寿衣铺橱窗里立着一套玄色旧寿衣，没人穿它，袖口却在夜里动了一下。', '别试穿旧寿衣；穿上后别硬扒，先解左襟第三颗扣；听见夸合身立刻走。', '鬼衣可契约，属性血，可披身挡下一次致命攻击。', '诡币 · 寿衣铺旧账本 · 血属性契约机会', 36, 80, 1, '2026-12-22 09:26:07', '橱窗里的寿衣', '民俗类 · 寿衣老铺', '', '', 56);
INSERT INTO `gx_realm` VALUES (145, 'R-07', '第七高中事件【敲门鬼】', 'taboo', 'S', '🚪', '第七高中', '徘徊在走廊的敲门声', '本源诡异 ×1', '一所高中被灵异笼罩，校内接连出事，传出诡异敲门声，你进入校园探查源头。', '听见敲门声就会被标记，鬼域铺开，身上长出尸斑，持续走向死亡。', '本源级诡异，无法彻底消灭；契约成功率极低，失败者将被标记。', '极高诡币 · S 级本源契约机会', 11, 10, 1, '2026-12-22 09:37:19', '七秒敲门声', '校园类 · 第七高中', '0.4%', '一座被鬼域吞没的旧教学楼坐标|敲门鬼杀人规律的原始记载|S 级本源契约机会（近乎死局）', 96);
INSERT INTO `gx_realm` VALUES (146, 'R-08', '弘法寺地下事件【鬼眼】', 'taboo', 'S', '👁️', '弘法寺地下', '蛰伏于地下鬼域的凝视', '本源诡异 ×1', '寺庙下方存在一处封闭的地下鬼域，里面蛰伏着这只灵异，无数前人进入之后没能离开。', '拥有十层鬼域，能够制造幻觉、冻结目标、操控空间，探查和压制能力极强。', '十层鬼域层层压制，本源级诡异无法消灭，只遵循自身规则；契约近乎死局。', '极高诡币 · S 级本源契约机会', 12, 20, 1, '2026-12-22 09:37:19', '十层鬼域', '寺庙类 · 弘法寺地下', '0.2%', '鬼眼凝视的封存法|十层鬼域的层层构造图|S 级本源契约机会（近乎死局）', 98);
INSERT INTO `gx_realm` VALUES (147, 'R-09', '富仁商场事件【无头鬼影】', 'taboo', 'S', '🌑', '富仁商场 & 黄岗村', '藏在影子里的无头轮廓', '本源诡异 ×1', '商场持续有人莫名消失，影子里面藏着杀机；后续在黄岗村，这片灵异扎根在村落之中。', '潜藏在影子中偷袭，能够吞噬别的灵异，夺取对方的能力。', '能吞噬灵异并夺取能力，本源级诡异无法消灭，契约等于与虎谋皮。', '极高诡币 · 能力吞噬型本源契约机会', 13, 30, 1, '2026-12-22 09:37:19', '影子里的无头人', '都市类 · 富仁商场 / 黄岗村', '0.3%', '被吞噬者的能力残片|鬼影潜行规律的原始记载|S 级本源契约机会', 97);
INSERT INTO `gx_realm` VALUES (148, 'R-10', '黄岗村事件【鬼差】', 'taboo', 'S', '⚰️', '黄岗村', '灵堂棺椁滋生的差役', '本源诡异 ×1', '村落灵堂的棺椁滋生灵异，整座村子成为它的活动范围，进入村子就会落入循环。', '单独行动的人更容易遭到袭击，可以吞噬灵异碎片不断变强，压制其他诡异。', '会吞噬灵异碎片变强并压制其他诡异，本源级无法消灭；结伴而行或有一线生机。', '极高诡币 · S 级本源契约机会', 14, 40, 1, '2026-12-22 09:37:19', '灵堂棺椁', '村落类 · 黄岗村', '0.5%', '吞噬灵异碎片成长的法门|鬼差巡逻路线图|S 级本源契约机会', 95);
INSERT INTO `gx_realm` VALUES (149, 'R-11', '旧民国邮局事件【鬼邮局】', 'taboo', 'S', '📮', '旧民国邮局', '深夜徘徊的信使', '中立大型灵异区域', '一处中立的大型灵异区域，常年有信使徘徊，可以接取任务换取线索与灵异物品，但代价沉重。', '六点熄灯，熄灯之后全部规则解锁；依靠信件、地址运行，交易伴随着巨大风险。', '中立区域，以信件与地址运行；接取任务换取线索与灵异物品，代价沉重、无善意可言。', '线索 · 灵异物品 · 沉重代价', 15, 50, 1, '2026-12-22 09:37:19', '六点熄灯', '中立类 · 旧民国邮局', '1.2%', '寄往任意地址的一封信（仅一次）|一件被退回的「死信」|鬼邮局信使的规矩抄本', 90);
INSERT INTO `gx_realm` VALUES (150, 'R-12', '桃源古宅事件【鬼画】', 'taboo', 'S', '🖼️', '桃源古宅', '画中世界的傀儡', '本源诡异 ×1', '民国古宅之中挂着一幅古画，画内自成世界，很多进去的人再也没有走出来。', '将人和灵异拉入画中的世界，制造傀儡，不断吞噬扩张画里的鬼域。', '被拉入画中者多沦为傀儡，本源级无法消灭，只遵循画中规则。', '极高诡币 · S 级本源契约机会', 16, 60, 1, '2026-12-22 09:37:19', '画中世界', '古宅类 · 桃源古宅', '0.1%', '画中一页（可带走的一小块鬼域）|一门失传的「入画」手段|画中傀儡的名单', 99);
INSERT INTO `gx_realm` VALUES (151, 'R-13', '黑水湖事件【鬼湖】', 'taboo', 'S', '🌊', '黑水湖', '湖底棺椁与沉水之力', '本源诡异 ×1', '一片常年平静的黑水湖泊，湖底埋藏棺椁，靠近湖边的人经常无故失踪。', '湖水具备隔离、封存灵异的效果，同时会拉扯靠近者沉入水底，持续侵蚀闯入者。', '湖水可封存灵异、持续侵蚀闯入者，本源级无法消灭；靠近即危险。', '极高诡币 · 封存型本源契约机会', 17, 70, 1, '2026-12-22 09:37:19', '沉水棺椁', '水域类 · 黑水湖', '0.3%', '湖底沉物（任取一件灵异物品）|「水鬼」杀人规则的原始记载|一封被湖水封存的旧信', 98);
INSERT INTO `gx_realm` VALUES (152, 'R-14', '大昌市阴霾事件【饿死鬼】', 'taboo', 'S', '🌫️', '大昌市', '阴霾中成长的饥饿厉鬼', '本源诡异 ×1', '整座城市被黑色阴霾覆盖，阴霾之中的灵异不断成长，城内危机四起。', '可以标记目标，依靠声音追杀，完全成型之后笼罩全城，吞噬其他灵异壮大自己。', '成型后笼罩全城、吞噬灵异，本源级无法消灭；须在其完全成型前动手。', '极高诡币 · S 级本源契约机会', 18, 80, 1, '2026-12-22 09:37:19', '黑色阴霾', '城市类 · 大昌市', '0.2%', '成形前的阴霾样本|饿死鬼标记与追声规律|S 级本源契约机会（近乎死局）', 99);
INSERT INTO `gx_realm` VALUES (153, 'R-15', '灵异班车事件【鬼公交】', 'taboo', 'A+', '🚌', '灵异班车', '无站点的移动车厢', '移动灵异通道', '一辆没有固定站点的公交，来回穿梭在现实和各个鬼域之间，搭上它不知道会被送往何处。', '上车就要遵守车上的规矩，一旦违规就会触发死亡规律，它本身是移动的灵异通道。', '本身是移动的灵异通道，遵守车上规矩才有活路；无法消灭，只遵循车内规则。', '高诡币 · 跨鬼域通道通行机会', 19, 90, 1, '2026-12-22 09:37:19', '无站班车', '交通类 · 移动车厢', '3.5%', '一次跨鬼域通行资格|鬼公交的乘车守则|半张未到站的旧车票', 82);
INSERT INTO `gx_realm` VALUES (154, 'R-16', '陈家庄事件【半面尸】', 'taboo', 'S', '🎭', '陈家庄', '半张腐烂面孔的尸影', '本源诡异 ×1', '陈家庄一带的灵异源头，半面尸游荡其间，凡与它照面、遭其攻击的人无一幸免。', '被它攻击命中，目标全部能力、灵异威力削减一半；并且目标驾驭的所有厉鬼都会变成虚假幻象，仅存外形，无法释放任何真实灵异力量。诡异无法消灭，只遵循自身规则。', '本源级诡异无法消灭，只遵循自身规则；一旦被命中，能力与所驭厉鬼皆成虚妄。', '极高诡币 · S 级本源契约机会', 20, 100, 1, '2026-12-22 09:37:19', '半张脸', '村落类 · 陈家庄', '0.4%', '被削去一半的能力残片|半面尸照面规律|S 级本源契约机会', 97);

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
) ENGINE = InnoDB AUTO_INCREMENT = 89 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-个人记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_record
-- ----------------------------
INSERT INTO `gx_record` VALUES (1, 'admin', '历程', '加入收容局', '正式成为三级调查员，第一次领取委托。', '2026-12-22 09:04:57');
INSERT INTO `gx_record` VALUES (2, 'admin', '历程', '破译午夜电梯规则', '成功识别镜像禁忌，全员撤离。', '2026-12-22 09:04:57');
INSERT INTO `gx_record` VALUES (3, 'admin', '危机', '第一次鬼化预警', '侵蚀度一度冲到 47%，靠两枚锚点稳住。', '2026-12-22 09:04:57');
INSERT INTO `gx_record` VALUES (4, 'admin', '历程', '完成首次鬼域收容', '依照规则封存了鬼绳，全员撤离。', '2026-12-22 09:26:44');
INSERT INTO `gx_record` VALUES (85, 'ywh', '行动', '接取委托：大昌市阴霾事件【饿死鬼】· 探查', '大昌市 · 危险等级 S', '2026-12-22 09:47:25');
INSERT INTO `gx_record` VALUES (86, 'ywh', '历程', '进入鬼域：大昌市阴霾事件【饿死鬼】· 探查', '地点 大昌市 · 危险 S', '2026-12-22 09:47:25');
INSERT INTO `gx_record` VALUES (87, 'ywh', '行动', '与鬼当铺达成交易：一次契约契机', '对等任务「替身」· 难度 A · 付定金 300 诡币', '2026-12-22 09:48:18');
INSERT INTO `gx_record` VALUES (88, 'ywh', '历程', '完成鬼当铺交易：一次契约契机', '任务「替身」完成 · 仓库 +驭鬼契机×1（下次驾驭一次性成功率 +40%） · 侵蚀 +8%', '2026-12-22 09:48:21');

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
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-持有诡物' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_relic
-- ----------------------------
INSERT INTO `gx_relic` VALUES (1, 'admin', '噬影烛台', '驱散低阶诡异', '低', '稳定', '每用一次体温下降 0.2℃，不可连续使用超过两次。', '🕯️', '驾驭', 0, '影', '2026-12-22 09:04:57');
INSERT INTO `gx_relic` VALUES (2, 'admin', '倒走的怀表', '回溯三分钟记忆', '高', '波动', '随机遗忘一段真实记忆，禁止连续使用。', '⏱️', '仓库', 0, '时', '2026-12-22 09:04:57');
INSERT INTO `gx_relic` VALUES (3, 'admin', '人皮灯笼', '显形高阶诡异', '极高', '临界', '持有者会逐渐混淆自我与灯笼，需锚点稳定。', '🏮', '封存', 0, '血', '2026-12-22 09:04:57');
INSERT INTO `gx_relic` VALUES (4, 'test', '噬影烛台', '驱散低阶诡异', '低', '稳定', '每用一次体温下降 0.2℃，不可连续使用超过两次。', '🕯️', '驾驭', 0, '影', '2026-12-22 09:04:57');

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
INSERT INTO `gx_status` VALUES ('admin', 18, '轻度侵蚀', 3, 880, '记住：规则比勇气更重要。', 1, 1, NULL, 1, '2026-12-22 09:04:57');
INSERT INTO `gx_status` VALUES ('test', 9, '清醒', 3, 500, '新来的调查员，先从低级副本做起。', 1, 1, NULL, 1, '2026-12-22 09:04:57');
INSERT INTO `gx_status` VALUES ('ywh', 13, '轻度侵蚀', 2, 600, '', 1, 1, NULL, 1, '2026-12-22 09:48:21');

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
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-物资目录' ROW_FORMAT = Dynamic;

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
INSERT INTO `gx_supply` VALUES (8, '驭鬼契机', '驭鬼辅助', 99999, '鬼当铺契合之物：驾驭时一次性大幅提升成功率、压制反噬。', '🗝️', 0);
INSERT INTO `gx_supply` VALUES (9, '王小明·研究手稿', '永久增益', 99999, '王小明核心手稿：永久压制侵蚀增速，每回合侵蚀增长大幅降低。', '🧠', 0);
INSERT INTO `gx_supply` VALUES (10, '失踪者线索', '线索', 99999, '鬼当铺交换所得：记载失踪者最后出现的时间与地点。', '🔎', 0);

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
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-已驾驭诡异' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_tamed
-- ----------------------------
INSERT INTO `gx_tamed` VALUES (1, 'admin', 'office', '打字者', '火', 'C', '【主动】驱使残焰短暂照亮阴影、驱散低阶诡异。', '残焰会记住体温，使用者逐渐畏寒。', '每动用一次力量，侵蚀增速上升一档；连续使用会加速鬼化。', '🔥', '驾驭中', 2, 2, '低', '2026-12-22 09:04:57');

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
) ENGINE = InnoDB AUTO_INCREMENT = 38 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '诡异复苏-我的委托记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of gx_user_commission
-- ----------------------------
INSERT INTO `gx_user_commission` VALUES (2, 'admin', 21, '城东网吧 · 敲门录音', '大昌市城东 · 逐日网吧', 'C', '收容成功', '2026-12-22 09:26:44', NULL);
INSERT INTO `gx_user_commission` VALUES (37, 'ywh', 18, '大昌市阴霾事件【饿死鬼】· 探查', '大昌市', 'S', '进行中', '2026-12-22 09:47:25', NULL);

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
) ENGINE = InnoDB AUTO_INCREMENT = 249 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '坊市·在售货品' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of market_item
-- ----------------------------
INSERT INTO `market_item` VALUES (218, '噬魂老魔', 'npc', '噬魂幡', '三百冤魂炼就，出鞘时阴风怒号。便宜卖，童叟无欺——冤魂认主那点小事自己克服。', 'artifact', '黄阶', 'common', '🏴', NULL, 260, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (219, '白骨夫人', 'npc', '玄阴镜', '照人照鬼照心魔，镜中人比你先笑。玄阶货色，识货的来。', 'artifact', '玄阶', 'uncommon', '🪞', NULL, 780, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (220, '赤炎老祖', 'npc', '赤炎珠', '地火淬炼三十年，握着暖手，冬天很实用。也能烧人。', 'artifact', '玄阶', 'uncommon', '🔴', NULL, 920, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (221, '玄阴子', 'npc', '镇魔玄塔', '塔内封着一头上古凶灵，买了记得每日喂香火，别嫌麻烦。', 'artifact', '地阶', 'rare', '🗼', NULL, 2600, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (222, '血无常', 'npc', '太阴炼形图', '宗主压箱底的宝贝流出来了，别问为什么，问就是宗门近年手头紧。', 'artifact', '天阶', 'epic', '🗺️', NULL, 6800, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (223, '鬼手药王', 'npc', '残卷·血煞引', '半卷上古残篇，字迹斑驳。参悟片刻便觉魔气入体，物超所值。', 'fragment', '黄阶', 'common', '📜', NULL, 180, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (224, '鬼手药王', 'npc', '残卷·幽冥骨典', '另半卷上古残篇，读时半夜有敲窗声，属正常现象。', 'fragment', '玄阶', 'uncommon', '📜', NULL, 560, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (225, '噬魂老魔', 'npc', '血遁千里（残）', '一门逃跑神通的残本，只会前半段——但前半段足够保命了。', 'divine_ability', '玄阶', 'uncommon', '👁️', NULL, 1100, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (226, '玄阴子', 'npc', '噬灵之瞳', '挖自某位不肯透露姓名的化神修士。装上之后看什么都透三分。', 'divine_ability', '地阶', 'rare', '👁️', NULL, 3200, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (227, '鬼手药王', 'npc', '淬体血丹', '一枚入腹，魔气攻心又顺气。服用后修为小涨，疼是一定疼的。', 'pill', '黄阶', 'common', '💊', NULL, 150, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (228, '鬼手药王', 'npc', '九转噬魂丹', '药王得意之作。服后修为大涨，偶尔看见已故之人，别理他们。', 'pill', '玄阶', 'uncommon', '💊', NULL, 480, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (229, '赤炎老祖', 'npc', '残篇·焚天诀', '练到一半发现是残篇的功法。练一半也够吓人了。', 'technique', '玄阶', 'uncommon', '📕', NULL, 880, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (230, '幽冥牙人', 'npc', '妖兽内丹', '【黄阶妖兽材料】妖兽内丹，取自千年妖兽腹中。服用：药力霸道，熔为修为时丹田发暖；炼宝：以此物为器胚可炼成「噬灵珠」（黄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '黄阶', 'common', '🐾', NULL, 160, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (231, '鬼手药王', 'npc', '赤鳞兽甲片', '【黄阶妖兽材料】赤鳞兽甲片，取自赤鳞兽蜕下的甲片，坚硬胜铁。服用：能壮筋骨、小增修为；炼宝：以此物为器胚可炼成「赤鳞甲」（黄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '黄阶', 'common', '🐾', NULL, 145, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (232, '鬼手药王', 'npc', '洗髓丹', '【黄阶】洗经伐髓，服后经脉如新、修为稳步增长。初次服用浑身发痒，属正常。', 'pill', '黄阶', 'common', '💊', NULL, 130, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (233, '鬼手药王', 'npc', '血莲丹', '【玄阶】血池红莲结丹，服后血气如莲绽开，修为大涨。服药当夜别照镜子。', 'pill', '玄阶', 'uncommon', '💊', NULL, 420, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (234, '玄阴子', 'npc', '破障丹', '【地阶】专破瓶颈，境界卡住时服一枚最灵。没卡住时吃等于浪费灵石。', 'pill', '地阶', 'rare', '💊', NULL, 1450, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (235, '幽冥牙人', 'npc', '妖狐心肝', '【玄阶妖兽材料】妖狐心肝，取自百年妖狐胸腔。服用：服后心窍通透、修为微涨，会短暂变得嘴甜；炼宝：以此物为器胚可炼成「狐火铃」（玄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '玄阶', 'uncommon', '🐾', NULL, 520, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (236, '幽冥牙人', 'npc', '灵猿脑髓', '【玄阶妖兽材料】灵猿脑髓，取自灵猿颅中髓。服用：服后神识敏锐，参悟功法更快，修为小涨；炼宝：以此物为器胚可炼成「灵猿印」（玄阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '玄阶', 'uncommon', '🐾', NULL, 540, 0, NULL, NULL, '2026-12-22 09:17:40');
INSERT INTO `market_item` VALUES (237, '血衣楼主', 'npc', '玄铁犀甲', '【地阶妖兽材料】玄铁犀甲，只可炼宝，不可服用——硬过精铁，入口先碎牙，丹炉也化不开。取自玄铁犀肩胛上的整块厚甲。炼宝：以此物为器胚可炼成「玄铁犀铠」（地阶法宝），炼成后入储物空间，亦可卖与牙人。', 'material', '地阶', 'rare', '🐾', NULL, 1500, 0, NULL, NULL, '2026-12-22 09:17:40');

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
INSERT INTO `quest` VALUES (1, 'sect', NULL, '清剿血狼坡狼群', '血狼坡狼群近来愈发猖獗，劫掠过往行商。斩狼二十，取狼王左耳为凭。', '斩妖', '普通', '筑基', 10, 300, 20, NULL, '⚔️', 1, 320, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (2, 'sect', NULL, '夜探万剑坟场斩剑灵', '坟场剑灵夜半出鞘伤人。入得进去，斩得剑灵三尊，归来者皆道中之人。', '斩妖', '困难', '金丹', 5, 800, 60, NULL, '🗡️', 1, 150, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (3, 'sect', NULL, '讨伐沉渊魔蛟', '沉渊之底魔蛟苏醒，掀翻渔船七十二。此任务九死一生，性命自负，宗门不收尸。', '斩妖', '地狱', '元婴', 3, 2000, 200, NULL, '🐉', 1, 21, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (4, 'sect', NULL, '幽冥鬼市购破境丹', '鬼市子时开市，丹价一日三涨。替宗主购得破境丹两枚，真伪自辨，吃亏自负。', '夺宝', '普通', '筑基', 8, 350, 30, NULL, '⚗️', 1, 260, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (5, 'sect', NULL, '万剑坟场拾遗残剑', '剑冢边缘偶有残剑浮土而出。拾得三柄有灵残剑，上缴藏经阁即可。', '夺宝', '简单', '炼气', 20, 150, 10, NULL, '⚒️', 1, 410, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (6, 'sect', NULL, '护送丹车队过乱星岭', '炼丹堂三车血参要过乱星岭，岭上散修劫道成风。人货俱全者，赏。', '护送', '普通', '筑基', 6, 400, 25, NULL, '🛡️', 1, 190, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (7, 'sect', NULL, '护送新弟子入宗', '山下接引八名记名弟子入宗。要求：人不丢，心不歪，路上不许讲鬼故事。', '护送', '简单', '炼气', 20, 100, 5, NULL, '🧭', 1, 520, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (8, 'sect', NULL, '为炼丹堂采百年血参', '断魂崖阴面生百年血参七株，须寅时采摘，日头一出便枯。', '炼丹', '简单', '炼气', 15, 120, 8, NULL, '🌿', 1, 480, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (9, 'sect', NULL, '炼制三炉回春丹', '丹房拨药材若干，成丹三炉。炸炉者扣当月例钱，成丹者丹堂记功。', '炼丹', '普通', '筑基', 10, 450, 35, NULL, '🔥', 1, 230, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (10, 'sect', NULL, '寻找失落的化神诀残页', '化神诀下半卷失踪百年，线索只有一句：剑鸣最弱时，向东南坡去。', '寻物', '困难', '金丹', 4, 700, 80, NULL, '📜', 1, 88, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (11, 'sect', NULL, '寻回走失的噬魂兽', '执法堂豢养的噬魂兽趁夜出逃，会学人哭。找回者赏，被吓哭者不赏。', '寻物', '普通', '筑基', 10, 300, 20, NULL, '🐺', 1, 210, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (12, 'sect', NULL, '罚扫藏经阁三月', '自领此任者，须是触犯戒律以功抵过之身。扫帚自备，藏经阁长老验收。', '戒律', '简单', '炼气', 3, 80, 3, NULL, '🧹', 1, 66, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (16, 'personal', '赤炎老祖', '寻九叶凤凰草', '炼一炉自用丹缺一味主药。九叶凤凰草，叶背带火纹者为真。找到即刻交割，一手草一手宝。', '炼丹', '普通', '筑基', 2, 0, 0, '百年血参两株', '🌿', 1, 95, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (17, 'personal', '墨鸦', '取回坠入万蛇窟的佩剑', '执法堂制式魔剑坠崖，剑通灵性，认主不认贼。取得原剑归还者，另有谢礼。', '寻物', '困难', '金丹', 1, 0, 0, '上古剑丸·青蚀', '⚔️', 1, 37, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (18, 'personal', '苏九黎', '心魔幻阵陪练', '卡在第七层三个月了，需要一位道友陪我进幻阵走一遍。要求：道心稳固，见故人不至于当场泪崩。', '其它', '普通', '筑基', 3, 0, 0, '千机堂秘制安神香十支', '🌫️', 1, 120, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (19, 'personal', '千面魔君', '辨认真伪魔宗古图', '得一残图，真伪难辨。持图去鬼市需一位懂古篆的道友随行鉴定。真图者，谢礼从优。', '寻物', '困难', '金丹', 1, 0, 0, '魔宗秘藏古图（若为真）', '🗺️', 1, 42, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (20, 'personal', '玉面罗刹', '血煞堂外哨换防三日', '本堂外哨连值日久，寻三位道友替岗三日。只求尽责，不求勇武。', '护送', '简单', '炼气', 3, 0, 0, '血煞堂护身符一枚', '🛡️', 1, 210, '2026-12-22 09:04:56');
INSERT INTO `quest` VALUES (21, 'personal', '阿蛮', '寻会讲故事的道友', '藏经阁扫地太闷。寻一位会讲志怪故事的道友，每日酉时来扫帚堆边说书半个时辰。', '其它', '简单', '炼气', 1, 0, 0, '阿蛮娘亲手做的酱肘子（管够）', '🍖', 1, 66, '2026-12-22 09:04:56');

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '首页搜索日志表' ROW_FORMAT = Dynamic;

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
INSERT INTO `sect_member` VALUES (1, '血无常', '渡劫', '九劫', '魔尊', '主殿', 9999999, 999999, '😈', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (2, '阎罗娘子', '渡劫', '九劫', '副宗主', '血煞堂', 8800000, 620000, '🌙', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (3, '玄冥太上', '渡劫', '五劫', '太上长老', '主殿', 8200000, 580000, '🌌', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (4, '枯荣太上', '渡劫', '三劫', '太上长老', '主殿', 7900000, 560000, '🍂', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (5, '白骨真人', '渡劫', '七劫', '执法长老', '执法堂', 8500000, 540000, '💀', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (6, '无相太上', '渡劫', '一劫', '太上长老', '主殿', 7500000, 530000, '🫥', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (7, '血河太上', '大乘', '巅峰', '太上长老', '血煞堂', 6800000, 480000, '🩸', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (8, '天枢太上', '大乘', '后期', '太上长老', '千机堂', 6500000, 460000, '⭐', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (9, '千面魔君', '大乘', '后期', '内务长老', '千机堂', 5900000, 410000, '🎭', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (10, '幽冥子', '大乘', '后期', '长老', '幽冥堂', 5200000, 380000, '🌑', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (11, '阴无极', '大乘', '中期', '内门长老', '幽冥堂', 4800000, 350000, '🌑', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (12, '厉青锋', '大乘', '初期', '内门长老', '执法堂', 4500000, 330000, '⚔️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (13, '慕容寒', '合体', '巅峰', '内门长老', '千机堂', 4200000, 310000, '❄️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (14, '姬无夜', '合体', '后期', '内门长老', '血煞堂', 4100000, 300000, '🌃', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (15, '司徒冥', '合体', '后期', '内门长老', '幽冥堂', 4000000, 295000, '👁️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (16, '上官烬', '合体', '中期', '内门长老', '炼丹堂', 3900000, 285000, '🔥', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (17, '东方曜', '合体', '中期', '内门长老', '主殿', 3800000, 280000, '☀️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (18, '南宫影', '合体', '初期', '内门长老', '执法堂', 3700000, 275000, '🌘', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (19, '西门朔', '合体', '初期', '内门长老', '千机堂', 3650000, 270000, '🌪️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (20, '北堂幽', '合体', '初期', '内门长老', '幽冥堂', 3600000, 265000, '🕯️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (21, '玉面罗刹', '合体', '巅峰', '堂主', '血煞堂', 4150000, 260000, '🌺', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (22, '赤炎老祖', '合体', '后期', '丹殿长老', '炼丹堂', 3950000, 245000, '🔥', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (23, '噬魂叟', '炼虚', '圆满', '长老', '幽冥堂', 2100000, 180000, '👁️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (24, '铁面判', '炼虚', '圆满', '外门长老', '执法堂', 1850000, 155000, '🛡️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (25, '鬼手翁', '炼虚', '圆满', '外门长老', '炼丹堂', 1820000, 152000, '🖐️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (26, '墨鸦', '炼虚', '大成', '首席弟子', '执法堂', 1800000, 160000, '🐦', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (27, '枯木禅', '炼虚', '大成', '外门长老', '主殿', 1700000, 150000, '🪵', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (28, '血煞尊', '炼虚', '大成', '外门长老', '血煞堂', 1680000, 148000, '🩸', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (29, '幽鬼婆', '炼虚', '大成', '外门长老', '幽冥堂', 1650000, 145000, '👵', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (30, '燕无归', '炼虚', '小成', '外门长老', '执法堂', 1620000, 142000, '🕊️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (31, '石敢当', '炼虚', '小成', '外门长老', '主殿', 1600000, 140000, '🗿', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (32, '雷震子', '炼虚', '小成', '外门长老', '执法堂', 1580000, 138000, '⚡', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (33, '毒娘子', '炼虚', '小成', '外门长老', '炼丹堂', 1560000, 135000, '☠️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (34, '赵无情', '炼虚', '小成', '外门长老', '血煞堂', 1540000, 132000, '🔪', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (35, '钱通神', '炼虚', '小成', '外门长老', '千机堂', 1520000, 130000, '💰', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (36, '孙大隐', '炼虚', '小成', '外门长老', '幽冥堂', 1500000, 128000, '🕳️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (37, '郑铁山', '炼虚', '小成', '外门长老', '执法堂', 1480000, 125000, '⛰️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (38, '周五邪', '炼虚', '小成', '外门长老', '血煞堂', 1460000, 122000, '🃏', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (39, '吴钩叟', '炼虚', '小成', '外门长老', '千机堂', 1440000, 120000, '🗡️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (40, '凌天骄', '化神', '巅峰', '圣子', '主殿', 980000, 120000, '🔥', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (41, '冷月心', '化神', '巅峰', '圣女', '主殿', 960000, 115000, '🌙', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (42, '苏九黎', '化神', '巅峰', '真传弟子', '千机堂', 900000, 95000, '🦋', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (43, '顾长歌', '化神', '中期', '真传弟子', '千机堂', 880000, 92000, '🎼', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (44, '谢无咎', '化神', '后期', '真传弟子', '血煞堂', 890000, 88000, '⚔️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (45, '沈傲霜', '化神', '初期', '真传弟子', '执法堂', 830000, 90000, '❄️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (46, '白夜行', '元婴', '巅峰', '真传弟子', '幽冥堂', 800000, 85000, '🌑', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (47, '韩立雪', '元婴', '巅峰', '真传弟子', '炼丹堂', 780000, 82000, '❄️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (48, '叶无痕', '元婴', '后期', '真传弟子', '血煞堂', 760000, 80000, '🍃', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (49, '楚天阔', '元婴', '后期', '真传弟子', '千机堂', 740000, 78000, '🌊', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (50, '段惊鸿', '元婴', '中期', '真传弟子', '执法堂', 720000, 75000, '🦅', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (51, '唐不哭', '元婴', '中期', '真传弟子', '血煞堂', 700000, 72000, '😢', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (52, '花非花', '元婴', '初期', '真传弟子', '幽冥堂', 680000, 70000, '🌸', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (53, '秦无焰', '元婴', '初期', '真传弟子', '炼丹堂', 660000, 68000, '🔥', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (54, '林青衣', '金丹', '巅峰', '内门弟子', '千机堂', 420000, 48000, '👕', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (55, '陆斩月', '金丹', '巅峰', '内门弟子', '血煞堂', 400000, 45000, '🌙', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (56, '萧别离', '金丹', '后期', '内门弟子', '执法堂', 380000, 42000, '🚶', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (57, '慕青鸾', '金丹', '后期', '内门弟子', '千机堂', 360000, 40000, '🦅', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (58, '厉飞雨', '金丹', '中期', '内门弟子', '炼丹堂', 340000, 38000, '🌧️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (59, '钟离昧', '金丹', '中期', '内门弟子', '幽冥堂', 320000, 35000, '🔔', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (60, '独孤残', '金丹', '初期', '内门弟子', '血煞堂', 300000, 32000, '🦾', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (61, '南飞雁', '金丹', '初期', '内门弟子', '主殿', 280000, 30000, '🪶', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (62, '雷小斧', '金丹', '初期', '内门弟子', '血煞堂', 270000, 29000, '🪓', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (63, '苏小媚', '金丹', '初期', '内门弟子', '千机堂', 265000, 28500, '🦊', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (64, '阿蛮', '金丹', '中期', '内门弟子', '炼丹堂', 310000, 30000, '🍖', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (65, '铁牛', '筑基', '巅峰', '外门弟子', '血煞堂', 90000, 12000, '🐂', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (66, '王二牛', '筑基', '后期', '外门弟子', '执法堂', 85000, 11000, '🐃', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (67, '张小乙', '筑基', '中期', '外门弟子', '千机堂', 80000, 10000, '📜', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (68, '陈三炮', '筑基', '初期', '外门弟子', '炼丹堂', 75000, 9000, '💥', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (69, '刘四刀', '筑基', '初期', '外门弟子', '血煞堂', 70000, 8500, '🔪', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (70, '赵五毒', '筑基', '初期', '外门弟子', '幽冥堂', 65000, 8000, '☠️', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (71, '孙六指', '筑基', '初期', '外门弟子', '千机堂', 60000, 7500, '✋', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (72, '周七煞', '筑基', '初期', '外门弟子', '执法堂', 55000, 7000, '👿', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (73, '吴小宝', '炼气', '九层', '记名弟子', '主殿', 9000, 1500, '🧒', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (74, '郑大钱', '炼气', '八层', '记名弟子', '千机堂', 8000, 1300, '💰', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (75, '冯二狗', '炼气', '七层', '记名弟子', '血煞堂', 7000, 1100, '🐕', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (76, '陈小花', '炼气', '六层', '记名弟子', '炼丹堂', 6000, 900, '🌷', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (77, '褚小石', '炼气', '五层', '记名弟子', '幽冥堂', 5000, 700, '🪨', '2026-12-22 09:04:56');
INSERT INTO `sect_member` VALUES (78, '卫小刀', '炼气', '三层', '记名弟子', '执法堂', 3000, 400, '🔪', '2026-12-22 09:04:56');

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
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'admin', 'e10adc3949ba59abbe56e057f20f883e', '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `user` VALUES (2, 'test', 'e10adc3949ba59abbe56e057f20f883e', '2026-12-22 09:04:56', '2026-12-22 09:04:56');
INSERT INTO `user` VALUES (3, 'ywh', '99a541b1767705fc56501698fb871e5f', '2026-12-22 09:11:57', '2026-12-22 09:11:57');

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
) ENGINE = InnoDB AUTO_INCREMENT = 263 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户个人副本/收藏表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_content
-- ----------------------------
INSERT INTO `user_content` VALUES (1, 2, 1, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (2, 2, 166, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (3, 2, 167, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (4, 2, 168, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (5, 2, 169, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (6, 2, 170, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (7, 2, 171, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (8, 2, 172, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (9, 2, 173, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (10, 2, 174, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (11, 2, 175, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (12, 2, 248, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (13, 2, 2, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (14, 2, 16, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (15, 2, 17, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (16, 2, 18, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (17, 2, 19, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (18, 2, 20, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (19, 2, 21, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (20, 2, 22, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (21, 2, 23, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (22, 2, 24, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (23, 2, 25, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (24, 2, 26, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (25, 2, 27, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (26, 2, 3, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (27, 2, 4, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (28, 2, 31, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (29, 2, 32, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (30, 2, 33, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (31, 2, 34, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (32, 2, 35, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (33, 2, 36, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (34, 2, 37, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (35, 2, 38, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (36, 2, 39, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (37, 2, 40, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (38, 2, 41, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (39, 2, 42, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (40, 2, 5, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (41, 2, 46, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (42, 2, 47, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (43, 2, 48, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (44, 2, 49, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (45, 2, 50, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (46, 2, 51, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (47, 2, 52, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (48, 2, 53, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (49, 2, 54, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (50, 2, 55, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (51, 2, 56, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (52, 2, 57, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (53, 2, 181, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (54, 2, 182, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (55, 2, 183, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (56, 2, 184, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (57, 2, 185, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (58, 2, 6, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (59, 2, 61, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (60, 2, 62, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (61, 2, 63, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (62, 2, 64, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (63, 2, 65, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (64, 2, 66, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (65, 2, 67, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (66, 2, 68, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (67, 2, 69, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (68, 2, 70, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (69, 2, 71, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (70, 2, 188, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (71, 2, 189, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (72, 2, 190, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (73, 2, 191, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (74, 2, 192, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (75, 2, 193, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (76, 2, 194, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (77, 2, 195, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (78, 2, 196, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (79, 2, 197, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (80, 2, 198, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (81, 2, 199, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (82, 2, 7, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (83, 2, 76, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (84, 2, 77, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (85, 2, 78, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (86, 2, 79, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (87, 2, 80, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (88, 2, 81, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (89, 2, 82, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (90, 2, 83, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (91, 2, 84, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (92, 2, 85, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (93, 2, 86, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (94, 2, 203, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (95, 2, 204, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (96, 2, 205, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (97, 2, 206, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (98, 2, 207, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (99, 2, 208, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (100, 2, 209, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (101, 2, 210, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (102, 2, 211, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (103, 2, 212, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (104, 2, 213, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (105, 2, 8, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (106, 2, 91, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (107, 2, 92, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (108, 2, 93, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (109, 2, 94, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (110, 2, 95, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (111, 2, 96, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (112, 2, 97, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (113, 2, 98, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (114, 2, 99, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (115, 2, 100, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (116, 2, 101, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (117, 2, 218, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (118, 2, 219, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (119, 2, 220, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (120, 2, 221, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (121, 2, 222, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (122, 2, 223, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (123, 2, 224, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (124, 2, 225, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (125, 2, 226, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (126, 2, 227, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (127, 2, 228, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (128, 2, 229, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (129, 2, 9, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (130, 2, 106, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (131, 2, 107, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (132, 2, 108, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (133, 2, 109, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (134, 2, 110, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (135, 2, 111, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (136, 2, 112, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (137, 2, 113, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (138, 2, 114, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (139, 2, 115, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (140, 2, 116, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (141, 2, 233, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (142, 2, 234, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (143, 2, 235, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (144, 2, 236, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (145, 2, 237, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (146, 2, 238, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (147, 2, 239, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (148, 2, 240, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (149, 2, 241, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (150, 2, 242, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (151, 2, 243, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (152, 2, 244, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (153, 2, 10, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (154, 2, 121, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (155, 2, 122, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (156, 2, 123, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (157, 2, 124, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (158, 2, 125, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (159, 2, 126, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (160, 2, 127, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (161, 2, 128, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (162, 2, 129, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (163, 2, 130, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (164, 2, 131, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (165, 2, 11, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (166, 2, 136, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (167, 2, 137, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (168, 2, 138, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (169, 2, 139, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (170, 2, 140, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (171, 2, 141, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (172, 2, 142, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (173, 2, 143, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (174, 2, 144, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (175, 2, 12, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (176, 2, 151, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (177, 2, 152, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (178, 2, 153, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (179, 2, 154, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (180, 2, 155, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (181, 2, 156, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (182, 2, 157, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (183, 2, 158, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (184, 2, 159, '2026-12-22 09:04:56');
INSERT INTO `user_content` VALUES (185, 2, 160, '2026-12-22 09:04:56');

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '用户个人档案表（洞府）' ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '任务阁·弟子接取记录' ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '秘境·弟子破界记录' ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '功法阁·弟子参悟记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user_skill
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;
