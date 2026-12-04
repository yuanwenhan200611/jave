package com.fenglin.springboottest.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.fenglin.springboottest.entity.ForumIncome;
import com.fenglin.springboottest.entity.MarketItem;
import com.fenglin.springboottest.entity.MarketOrder;
import com.fenglin.springboottest.entity.SecretReward;
import com.fenglin.springboottest.entity.UserSkill;
import com.fenglin.springboottest.mapper.ForumIncomeMapper;
import com.fenglin.springboottest.mapper.MarketItemMapper;
import com.fenglin.springboottest.mapper.MarketOrderMapper;
import com.fenglin.springboottest.mapper.SecretRewardMapper;
import com.fenglin.springboottest.mapper.UserSkillMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;

/**
 * 坊市·交易市场服务（灵石经济的第三极：买 / 卖双向流动）。
 *
 * 经济规则（灵石账本与魔功殿共用，靠 forum_income source=market 记账）：
 *   买货：可用灵石 ≥ 售价 → forum_income 记 -price（负入账即支出）
 *         法宝 / 残篇 / 神通 / 妖兽材料 → 入储物空间（secret_reward, status=0）
 *         功法 → 免贡收录（user_skill, cost=0，不含贡献值消耗）
 *         丹药 → 当场服用（cultivationService.settle, methodKey=market）
 *   卖货：储物空间里的法宝 / 残篇 / 神通 / 妖兽材料按品阶估价回购 → forum_income 记 +price
 *         卖出后 secret_reward.status=1，物品从储物空间消失（回购即离手）
 *   材料：妖兽材料分「可服用」与「只可炼宝」两类（MATERIAL_EDIBLE）——
 *         可服用材料二选一：服用（consume）→ 熔为修为（settle, methodKey=market）；
 *                          炼宝（forge）→ 消耗材料，炼出同品阶法器入储物空间；
 *         只可炼宝材料：前端不显示服用按钮、后端 consume 直接拒绝，仅能 forge。
 *
 * 货架维持：在售货品少于 MIN_STOCK 时自动生成 NPC 货源补货，坊市永不冷清。
 * 每件货品的 description 都是完整说明（功效 / 用法 / 入手去向），不是一句空泛吆喝。
 * 价格随品阶放大：黄阶最贱、天阶天价；炼气弟子只买得起黄阶，想买天阶得先发财。
 */
@Service
@RequiredArgsConstructor
public class MarketService {

    /** 在售货品低于此数即自动补货（货架常驻 36 件，琳琅满目） */
    private static final int MIN_STOCK = 36;

    /** 一次最多返回的货品数 */
    private static final int MAX_LIST = 80;

    /** 可寄售 / 可回购的类型（妖兽材料同样可卖给牙人或摆私摊） */
    private static final List<String> TRADEABLE_TYPES =
            List.of("artifact", "fragment", "divine_ability", "material");

    /** 货品模板：名称 + 完整说明（功效 / 用法 / 入手去向） */
    private record Goods(String name, String detail) {}

    /**
     * 妖兽材料模板：名称 + 出处 + 服用功效（null 表示不可服用）+ 炼宝产物 + 不可服用缘由。
     * edible=true  → 可服用（熔为修为），也可炼宝；
     * edible=false → 只可炼宝，服用会出事，前端不显示「服用」按钮、后端直接拒绝。
     */
    private record Material(String name, String source, String effect, String product,
                            boolean edible, String forgeOnlyReason) {}

    private static Goods g(String name, String detail) {
        return new Goods(name, detail);
    }

    /** 可服用 + 可炼宝的材料 */
    private static Material m(String name, String source, String effect, String product) {
        return new Material(name, source, effect, product, true, null);
    }

    /** 只可炼宝的材料：reason 写清为何不能入口 */
    private static Material mf(String name, String source, String reason, String product) {
        return new Material(name, source, null, product, false, reason);
    }

    /** 丹药 / 神通 / 功法 / 法宝 / 残篇的扩展目录，说明写清楚功效与用法 */
    private static final Map<String, List<Goods>> GOODS_POOL = Map.of(
            "artifact", List.of(
                    g("噬魂幡", "三百冤魂缠幡，抖开阴风扑面；认主后可招魂护身。购得即入储物空间，也能卖回坊市牙人换灵石。"),
                    g("血煞铃", "摇铃摄魄，声急时血光如潮。适合夜行与破阵；认主前勿近身，免得被煞气反噬。"),
                    g("幽冥骨爪", "万年阴骨打磨而成，爪出如鬼手抓心。近身搏杀的法宝，存入储物袋后可随时取用。"),
                    g("玄阴镜", "镜面照人心魔，照妖时显原形。修士用以辨伪镇邪；镜中人偶尔比你先笑。"),
                    g("赤炎珠", "地火凝珠，握之暖手，催动可喷烈焰。炼丹时可当火种，切记别揣在怀里入睡。"),
                    g("枯荣笛", "吹一声草木枯，再吹一声枯木荣。可扰敌心神，亦能疗伤，魔修用起来尤其顺手。"),
                    g("万魂血幡", "万魂织幡，血光冲天。摆开时阴风呼啸，胆小者勿近；认主后是难得的护身重宝。"),
                    g("九幽冥王鼎", "冥铁铸鼎，可炼丹亦可炼魂。炉火越盛，鼎中冤鸣越轻；得之者多能镇住心魔。"),
                    g("锁魂链", "链节刻满镇魂符，专锁元神出窍之敌。收束时寒气刺骨，是擒拿逃遁修士的利器。"),
                    g("摄魄葫芦", "葫芦口一开，魄影自投。赶路时挂在腰间可避邪祟，坊市估价常年坚挺。"),
                    g("血玉镯", "血玉沁入腕骨，催动时血气如雾。可护体，也能让敌人误判你的伤势。"),
                    g("阴雷印", "一方黑印，捏诀引阴雷劈敌。雷落无声，修为低者慎用，容易先震到自己。"),
                    g("镇魂钉", "七枚一套，钉入地面可锁住一片地脉，邪祟寸步难行。适合守洞府与闭关。"),
                    g("阴阳双鱼佩", "一阴一阳两片玉佩，合则生雾护主，分则可传讯。走散时各持一片最好使。"),
                    g("幽罗伞", "撑开伞面阴气垂落，人在伞下气息全无。逃命与埋伏都合用，就是有点沉。"),
                    g("血纹鼎", "鼎身血纹会随炉火明灭，炼丹时成色更稳。炼废了也别怪鼎，多半是火候问题。")),
            "fragment", List.of(
                    g("残卷·血煞引", "上半卷血道引气诀，缺了下卷仍可修出煞气。参悟可开血煞法门，缺口处常有魔气外溢。"),
                    g("残卷·幽冥骨典", "记幽冥炼骨法，缺页被水浸烂。照着练能强筋骨，练岔了半夜会有敲窗声。"),
                    g("残卷·焚天诀", "火法残篇，只余三式。引火焚敌尚可，想练到焚天还差半卷机缘。"),
                    g("残卷·噬灵篇", "专讲吞噬灵气之道，纸边生满霉斑。残篇入手即入储物袋，牙人常年收购。"),
                    g("残卷·枯骨禅", "以枯骨坐禅悟死生，缺页疑被人撕去。参悟时心境易沉，魔修倒是合用。"),
                    g("残卷·血河图", "绘血河流转路线，缺了收势一页。练成可借血气遁走，但收不住时会滚进泥里。"),
                    g("残卷·万魂幡图", "只画了幡骨与三道符纹，缺了聚魂的法诀。照着扎出来的幡不咬人，但挺吓人。"),
                    g("残卷·阴雷谱", "记引雷的起手式，收雷那半页被烧焦了。练之前先备好避雷的物件。"),
                    g("残卷·血月诀", "血月当空时运功最灵，可惜缺了月缺时的补法。每月能用几天，凑合练。")),
            "divine_ability", List.of(
                    g("鬼目透视", "刺破迷雾与幻术，视物三分透。购得后录入储物袋，可在洞府翻看神通奥义。"),
                    g("血遁千里", "以精血为引瞬息遁出百里，逃命神通。入门需承受血气反噬，存于储物袋可随时参详。"),
                    g("噬灵之瞳", "瞳生黑芒，可吞敌方灵气补己身。此术阴损，正道修士见了要喊打。"),
                    g("阴风耳", "耳听八方阴风，能辨百丈内动静。夜战与追踪的实用神通，已录入储物袋。"),
                    g("腐骨毒息", "一息毒入骨髓，中者筋骨尽软。用毒需谨慎，勿在自家洞府试药。"),
                    g("血影分光", "身化血影三分，真假难辨。对敌时最善脱身，残影散去会带走一层皮。"),
                    g("幽冥鬼手", "隔空摄物如鬼手探囊，取人性命于无形。神通留档储物袋，牙人估价颇高。"),
                    g("万毒归一", "百毒炼为一息，中者无药可医。携带时记得封住气息，别毒到自己人。"),
                    g("天眼窥魂", "开天眼观人魂魄强弱，识破夺舍与伪装。窥魂过度会伤己目，适可而止。"),
                    g("血河遁法", "血河一卷裹身遁走，水陆皆通。魔宗弟子跑路必备，已有前辈验证过可靠性。"),
                    g("噬魂啸", "一声长啸撕魂魄，修为低者当场昏厥。音波神通，修炼时最好找空旷山谷。"),
                    g("阴骨再生", "断骨可再生，代价是阴寒入体。魔修炼体常用，储物袋留档后可按图修行。"),
                    g("缩地成寸", "一步跨出，咫尺天涯。赶路与脱身皆宜，就是落地容易撞墙。"),
                    g("鬼影重重", "身化数道鬼影，影影皆能动手。人多时最好用，人少时容易把自己绕晕。"),
                    g("心血来潮", "杀机将至时心口先跳，可提前半息察觉偷袭。半息够干很多事了。"),
                    g("万法不侵", "短瞬息内诸法难伤，护身神通。持续不过三息，别拿它硬扛天劫。")),
            "pill", List.of(
                    g("淬体血丹", "妖血炼成，服后血气沸涌，修为小涨。体弱者需先调息，否则容易血脉贲张。"),
                    g("九转噬魂丹", "九转炉火炼就，药力霸道，服后修为大增。偶尔看见故人幻影，别搭话。"),
                    g("蚀骨散", "黑粉末入口即化，骨头发痒才见药效。药性偏阴，服用后宜静坐半刻。"),
                    g("续命黑丹", "吊命用的黑丹，药力温吞却稳。修为将尽时服一枚，能保住最后一口气。"),
                    g("凝血丸", "止血生肌的小丸，魔修打架常备。服后修为略涨，伤口愈合时会发痒。"),
                    g("血参丹", "血参为主药，补气血兼增修为。服用后浑身发热，一夜不需加盖被子。"),
                    g("噬心丹", "药性烈如噬心，痛过之后修为见长。心脏不好者千万别贪多。"),
                    g("幽冥还魂丹", "幽冥草炼成，服后魂魄稳固、修为上涨。药味极苦，含片陈皮可缓。"),
                    g("赤炎火丹", "火灵入丹，服后丹田如火炉。体质阴寒者最宜，火修服用需防走火。"),
                    g("枯荣回春丹", "枯荣草提炼，回气养脉，药效温和。适合长期打坐前服用。"),
                    g("百毒清心丸", "以毒攻毒，清心明目。服后修为微涨，舌根会苦上半天。"),
                    g("魔骨壮体丹", "骨粉与魔气凝丹，服后筋骨强健、修为增长。修炼魔体者视若珍宝。"),
                    g("血月凝魂丹", "月圆夜采血炼制，凝魂魄、涨修为。服用后梦里常见血月当空。"),
                    g("玄阴补气散", "阴寒药材研磨成散，补气平稳。适合玄阴体质弟子，服用时忌热茶。"),
                    g("天罡淬体丹", "借天罡淬体，药力刚猛。炼体弟子抢着要，体弱者服用会吐血三升。"),
                    g("九幽大还丹", "九幽地脉药材入炉，药力绵长。一枚下肚，半日之内修为稳步攀升。"),
                    g("洗髓丹", "洗经伐髓，服后经脉如新、修为稳步增长。初次服用浑身发痒，属正常。"),
                    g("聚气散", "低阶补气散，药力温和，打坐前服一包最合适。穷弟子的日常口粮。"),
                    g("玄冰丹", "寒玉炼丹，服后心静如水，最宜压住走火入魔的火气。火修忌服。"),
                    g("血莲丹", "血池红莲结丹，服后血气如莲绽开，修为大涨。服药当夜别照镜子。"),
                    g("养魂丸", "安抚魂魄的小丸，服后夜梦安稳、修为微涨。常被拿来当安神药吃。"),
                    g("破障丹", "专破瓶颈，境界卡住时服一枚最灵。没卡住时吃等于浪费灵石。"),
                    g("腐心丸", "药性阴毒，服后心口发凉、修为增长，但会短暂记不起熟人的名字。"),
                    g("灵髓丹", "妖兽骨髓炼成的丹，服后骨髓发热，修为可观。炼体弟子常备。"),
                    g("九阴还阳丹", "阴极生阳，服后先冷后热，修为稳步攀升。体虚者需有人守着。"),
                    g("焚经丹", "火毒入经，服后经脉灼痛、修为猛涨。火修服用容易烧过头。"),
                    g("清心辟谷丹", "辟谷清心，一月不饿，闭关必备，服后修为略涨。出关记得先喝水。"),
                    g("玄黄补天丹", "玄黄二气凝丹，服后气脉充盈，老修士最爱。年轻弟子吃了容易上火。"),
                    g("噬血魔丹", "以自身精血为引，服后修为暴涨，代价是三日气血亏虚。别连着吃。"),
                    g("定魂丹", "神识动摇时服，魂魄归位、修为小涨。夺舍之后尤其需要。"),
                    g("化瘀生肌散", "外伤药散，服后伤口收口，修为微涨。打架前吃一包心里踏实。"),
                    g("六阳火枣丹", "六阳火枣炼制，服后浑身滚烫，寒体弟子最适合。夏日慎用。"),
                    g("幽泉丹", "幽泉水炼丹，药性至阴，服后气息变沉、修为缓涨。夜里练功更配。"),
                    g("万蛊蚀骨丸", "蛊毒入骨，服后骨头发麻，以毒淬体换修为。心志不坚者勿试。"),
                    g("太乙清气丸", "清气凝丸，服后神清目明，适合熬夜抄经的弟子，修为微涨。"),
                    g("血煞筑基丹", "筑基期专用，服后丹田如压千斤，修为猛进。炼气弟子吃了会撑坏。"),
                    g("凝婴丹", "元婴境温养元婴之丹，服后元婴安稳、修为大涨。低境界吃了纯浪费。"),
                    g("渡厄丹", "渡劫时含一枚，雷劫之下多一线生机；平日服也有修为进账。"),
                    g("醒神散", "提神醒脑，服后三夜不困、修为微涨。赶功课的弟子最爱囤。"),
                    g("化毒丹", "解百毒兼补气，服后舌根回甘、修为小涨。用毒前先备一枚。"),
                    g("龙涎香丹", "蛟龙涎炼丹，服后气息绵长，修为稳步增长。药香三日不散。"),
                    g("枯木回魂丹", "取枯木逢春之意，濒死服之可续命并涨修为。贵，但值。"),
                    g("玄霜丸", "玄霜凝丸，入口即化，凉气直冲识海，修为小涨。夏天卖得最好。"),
                    g("赤髓丹", "赤兽骨髓炼制，服后面色赤红、修为见长。吃完别立刻运火功。"),
                    g("百草还元散", "百草熬膏晒干成散，药性最平，日日服也不伤身，修为缓慢累积。"),
                    g("血雾凝丹", "血雾凝成的软丹，含在舌下慢慢化，修为涨得比吞服稳。")),
            "technique", List.of(
                    g("血煞炼骨术", "以煞气淬骨的功法，越练越耐打。购入即免贡收录功法阁，可自行参悟。"),
                    g("幽冥引气诀", "引幽冥之气入经脉，夜练事半功倍。功法阁收录后可反复温养。"),
                    g("噬魂大法", "吞噬残魂以壮己身，魔宗旧籍。练时需寻无人之处，免得被正道撞见。"),
                    g("枯骨禅", "坐枯骨而悟死生，心境沉如古井。参悟进度慢，但成后心魔难侵。"),
                    g("血河真经", "以血为河、以气为舟，运转时血光流转。功法阁已有残本，完整版更值钱。"),
                    g("阴符经", "以阴符引动地脉，布阵困敌的入门功法。字句晦涩，适合有耐心的弟子。"),
                    g("万魔归宗诀", "统摄魔气归一，魔修根基功法。购入免贡收录，参悟后气息更凝练。"),
                    g("血影身法", "身法如血影飘忽，擅长闪避与脱身。练成后走路都带残影，容易引起围观。"),
                    g("玄阴凝气功", "凝玄阴之气成盾，守御见长。适合体弱弟子，做功课时不易走火。"),
                    g("九幽裂魂篇", "专攻神识的狠辣功法，练至深处可裂敌魂魄。参悟需谨慎，反噬也狠。"),
                    g("赤火焚天诀", "火道功法，引地火淬炼经脉。体内火气重者宜练，练成后不怕冷。"),
                    g("枯木逢春诀", "以死生转为根本，疗伤续航的功法。打坐时草木会往你身边长，属正常现象。"),
                    g("玄阴真解", "玄阴一脉的注解本，把晦涩口诀拆开讲。适合自学，购入即免贡收录功法阁。"),
                    g("血神变", "以血凝神、化身为血神的秘法。威力大，代价是每次收功都得补血。"),
                    g("幽冥九转", "九转炼气，每一转都要熬一夜。练成后气息沉得吓人，魔宗旧籍之一。"),
                    g("魔骨经", "专讲如何把一身骨头炼成法器。功法阁收录后可反复参详，练岔了会缺钙。")));

    /**
     * 妖兽材料目录：m() 为「可服用 + 可炼宝」，mf() 为「只可炼宝」。
     * 说明里会写清能否入口、服用效果、炼宝产物；前端据此只给可服用的显示「服用」按钮。
     */
    private static final List<Material> MATERIALS = List.of(
            // ---- 可服用，也可炼宝 ----
            m("妖兽内丹", "千年妖兽腹中", "药力霸道，熔为修为时丹田发暖", "噬灵珠"),
            m("赤鳞兽甲片", "赤鳞兽蜕下的甲片，坚硬胜铁", "服用能壮筋骨、小增修为", "赤鳞甲"),
            m("玄骨", "幽冥玄兽的腿骨，敲之有声", "服后骨缝发寒，修为缓涨", "玄骨枪"),
            m("血角", "血角兽头顶独角，角尖带血纹", "磨粉服下，血气翻涌增修为", "血角刃"),
            m("妖筋", "妖兽脊筋，韧性极强", "炖汤服用可强筋脉，修为小幅上涨", "缚妖索"),
            m("幽冥毒囊", "毒蟒腹中取下的毒囊", "以毒攻毒可增修为，服后舌尖发麻", "腐骨毒珠"),
            m("兽魂晶", "妖兽魂魄凝成的晶体", "吞下可稳魂增修为，梦里多是兽吼", "兽魂印"),
            m("玄羽", "玄羽雕翅上拔下的翎羽", "服用后身轻，修为微长", "玄羽扇"),
            m("血玉髓", "血玉兽骨髓，色如凝脂", "服后血气充盈，修为可观", "血玉镯"),
            m("妖犀角", "妖犀额角，可破瘴气", "锉粉服用能开窍增修为", "破瘴角簪"),
            m("阴蟒鳞", "阴蟒蜕下的鳞片，泛冷光", "阴气入脉，修为缓增", "阴蟒鳞甲"),
            m("妖丹残渣", "妖兽内丹炼余的碎渣", "药性杂但便宜，能凑些修为", "碎丹炉"),
            m("火狼肝", "火狼体内妖核旁的肝叶", "服后丹田发热，修为上涨", "赤炎火珠"),
            m("玄龟壳", "玄龟背甲一片，纹如卦象", "药力晦涩，能稳气增修为", "玄龟盾"),
            m("血蝠翼膜", "血蝠翼膜，薄如蝉翼", "服后身法轻灵，修为微涨", "血蝠翼"),
            m("万毒蜂巢", "毒蜂巢脾，蜜中带毒", "以毒入药，服后修为增长但需忍麻", "万毒蛊匣"),
            m("妖狐心肝", "百年妖狐胸腔", "服后心窍通透、修为微涨，会短暂变得嘴甜", "狐火铃"),
            m("青鳞蛇胆", "青鳞蛇的苦胆", "服后明目，夜里视物如昼，修为小涨", "蛇胆珠"),
            m("灵鹿角茸", "灵鹿初生的角茸", "服后气血充盈，修为稳步增长", "鹿角杖"),
            m("蛟龙心头血", "蛟龙心口一缕残血", "服后血气如龙吟，修为大涨", "蛟血刃"),
            m("灵犀角髓", "灵犀角内凝出的髓", "服后开窍增修为，能听懂几句兽语", "灵犀簪"),
            m("妖蚌珠", "妖蚌壳内养出的珠子", "服后气息圆润，修为缓涨", "蚌珠灯"),
            m("妖蜂王浆", "妖蜂巢里最稠的一勺", "服后精力充沛、三日不困，修为微涨", "蜂王针"),
            m("妖熊苦胆", "妖熊胆囊", "服后胆气壮、修为见长，敢一个人走夜路", "熊胆鼓"),
            m("巨蟒肝叶", "巨蟒肝上一叶", "服后丹田温热，修为上涨", "蟒鳞盾"),
            m("妖鹤顶髓", "妖鹤顶上一点红髓", "带微毒，以毒淬体后修为微涨", "鹤顶簪"),
            m("灵猿脑髓", "灵猿颅中髓", "服后神识敏锐，参悟功法更快，修为小涨", "灵猿印"),
            // ---- 只可炼宝，绝不可服用 ----
            mf("玄铁犀甲", "玄铁犀肩胛上的整块厚甲", "硬过精铁，入口先碎牙，丹炉也化不开", "玄铁犀铠"),
            mf("寒螭鳞", "寒螭腹下鳞片，触之结霜", "至寒刺骨，服之经脉冻结", "寒螭鳞甲"),
            mf("雷鹏羽", "雷鹏翅上蓄雷的翎羽", "羽中残雷未散，吞之当场遭雷殛", "雷鹏扇"),
            mf("毒蝎尾针", "毒蝎尾端那根毒针", "剧毒无解，沾唇即封喉", "蝎尾毒针"),
            mf("石鳞", "石鳞兽身上石化的鳞片", "咬不动、煮不烂，服之积在丹田里", "石鳞盾"),
            mf("骨蛟脊刺", "骨蛟脊背倒生的骨刺", "骨刺如刃，服之穿肠破肚", "蛟骨枪"),
            mf("血蝠獠牙", "血蝠口中毒牙", "牙里带血咒，服之咒反噬己身", "血牙匕"),
            mf("冰蚕丝", "冰蚕吐出的韧丝", "丝韧如筋，服之缠喉难解", "冰蚕索"),
            mf("噬金蚁壳", "噬金蚁吞金不化留下的壳", "壳比金还沉，服之伤胃滞气", "噬金匣"),
            mf("幽狼爪", "幽狼前爪，爪缝泛幽绿", "爪带幽毒，服之伤身损气血", "幽狼爪套"),
            mf("火蜥皮", "火蜥背上残火未熄的皮", "皮上余火不灭，入口即焚", "火蜥披风"),
            mf("魇兽角", "魇兽额角，角纹如梦", "角中藏魇，服之入梦不醒", "魇角灯"),
            mf("铁背蜈蚣甲", "铁背蜈蚣的背甲", "甲含铁毒，服之气血凝滞", "蜈蚣甲铠"),
            mf("沉水兽骨", "沉水兽肋骨，入水即沉", "骨重如铅，服之气沉丹田不起", "沉水骨锤"),
            mf("幻蝶翅粉", "幻蝶翅上刮下的细粉", "粉能致幻，服之神智迷乱", "幻蝶披帛"));

    /** 材料名 → 炼宝产物名（与货架说明一一对应，不靠解析文案） */
    private static final Map<String, String> FORGE_PRODUCTS = new LinkedHashMap<>();

    /** 材料名 → 是否可服用（false 即只可炼宝，前后端共用同一口径） */
    private static final Map<String, Boolean> MATERIAL_EDIBLE = new LinkedHashMap<>();

    /** 只可炼宝材料 → 不可服用的缘由（用于拒绝服用时的提示） */
    private static final Map<String, String> FORGE_ONLY_REASON = new LinkedHashMap<>();

    static {
        for (Material material : MATERIALS) {
            FORGE_PRODUCTS.put(material.name(), material.product());
            MATERIAL_EDIBLE.put(material.name(), material.edible());
            if (!material.edible()) {
                FORGE_ONLY_REASON.put(material.name(), material.forgeOnlyReason());
            }
        }
    }

    private final MarketItemMapper marketItemMapper;
    private final MarketOrderMapper marketOrderMapper;
    private final SecretRewardMapper secretRewardMapper;
    private final UserSkillMapper userSkillMapper;
    private final ForumIncomeMapper forumIncomeMapper;
    private final CultivationService cultivationService;

    // ==========================================================
    // 一、货架与行情
    // ==========================================================

    /**
     * 坊市总览：灵石余额 + 在售货品（NPC 摊 + 道友私摊）+ 我的摊位 + 可寄售藏品 + 分类统计。
     *
     * @param category 货品类型过滤（artifact/fragment/technique/divine_ability/pill/material），null 或 all 为全部
     * @param sortBy   排序：default / price_asc / price_desc / rarity_desc / newest
     * @param keyword  关键词（匹配货品名称与说明），null 或空为不过滤
     */
    @Transactional
    public Map<String, Object> list(String username, String category, String sortBy, String keyword) {
        String name = requireUsername(username);
        restock();
        drifterVisit(); // 游方散修偶来捡漏，替玩家私摊制造成交

        LambdaQueryWrapper<MarketItem> qw = new LambdaQueryWrapper<MarketItem>()
                .eq(MarketItem::getStatus, 0);
        if (category != null && !category.isBlank() && !"all".equalsIgnoreCase(category.trim())) {
            qw.eq(MarketItem::getItemType, category.trim()); // 残篇 fragment 已独立成摊，不再并入法宝
        }
        if (keyword != null && !keyword.isBlank()) {
            String kw = keyword.trim();
            qw.and(w -> w.like(MarketItem::getTitle, kw)
                    .or().like(MarketItem::getDescription, kw));
        }
        List<MarketItem> items = marketItemMapper.selectList(qw);
        if (items == null) {
            items = new ArrayList<>();
        }
        sortItems(items, sortBy); // 内存排序，稀有度按传说→天→地→玄→黄自定义顺序
        if (items.size() > MAX_LIST) {
            items = new ArrayList<>(items.subList(0, MAX_LIST));
        }

        List<Map<String, Object>> cards = new ArrayList<>();
        for (MarketItem it : items) {
            cards.add(itemCard(it, name));
        }

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("stonesAvailable", cultivationService.stonesBalance(name));
        data.put("items", cards);
        data.put("myListings", myListings(name));
        data.put("categories", categoriesWithCount());
        data.put("sellable", sellableCards(name));
        return data;
    }

    /** 货架排序：价格升/降、稀有度降、最新上架，默认价格升序+新货在前 */
    private void sortItems(List<MarketItem> items, String sortBy) {
        String sort = sortBy == null ? "default" : sortBy.trim();
        items.sort((a, b) -> {
            long pa = a.getPrice() == null ? 0L : a.getPrice();
            long pb = b.getPrice() == null ? 0L : b.getPrice();
            long ia = a.getId() == null ? 0L : a.getId();
            long ib = b.getId() == null ? 0L : b.getId();
            return switch (sort) {
                case "price_desc" -> cmpLong(pb, pa, ia, ib);
                case "rarity_desc" -> {
                    int c = Integer.compare(rarityRank(b.getRarity()), rarityRank(a.getRarity()));
                    yield c != 0 ? c : cmpLong(pb, pa, ia, ib);
                }
                case "newest" -> Long.compare(ib, ia);
                default -> cmpLong(pa, pb, ib, ia); // 价格升序，同价新货在前
            };
        });
    }

    private int cmpLong(long a, long b, long tieA, long tieB) {
        int c = Long.compare(a, b);
        return c != 0 ? c : Long.compare(tieA, tieB);
    }

    /** 稀有度权重：传说 > 极品(天) > 珍品(地) > 精品(玄) > 凡品(黄) */
    private int rarityRank(String rarity) {
        return switch (String.valueOf(rarity == null ? "" : rarity)) {
            case "legendary" -> 5;
            case "epic" -> 4;
            case "rare" -> 3;
            case "uncommon" -> 2;
            default -> 1;
        };
    }

    /** 货品卡片视图：补「是否自家摊位」标记，供前端禁买 / 撤单 */
    private Map<String, Object> itemCard(MarketItem it, String viewer) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", it.getId());
        m.put("seller", it.getSeller());
        m.put("sellerType", it.getSellerType());
        m.put("title", it.getTitle());
        m.put("description", it.getDescription());
        m.put("itemType", it.getItemType());
        m.put("grade", it.getGrade());
        m.put("rarity", it.getRarity());
        m.put("icon", it.getIcon());
        m.put("price", it.getPrice());
        m.put("mine", viewer != null && viewer.equals(it.getSeller())
                && "user".equals(it.getSellerType()));
        if ("material".equals(it.getItemType())) {
            m.put("edible", isEdible(it.getTitle(), it.getDescription()));
        }
        return m;
    }

    /** 我的摊位：本人仍在售的私摊 */
    private List<Map<String, Object>> myListings(String name) {
        List<MarketItem> list = marketItemMapper.selectList(
                new LambdaQueryWrapper<MarketItem>()
                        .eq(MarketItem::getSeller, name)
                        .eq(MarketItem::getSellerType, "user")
                        .eq(MarketItem::getStatus, 0)
                        .orderByDesc(MarketItem::getId)
                        .last("LIMIT 30"));
        List<Map<String, Object>> out = new ArrayList<>();
        if (list == null) {
            return out;
        }
        for (MarketItem it : list) {
            Map<String, Object> m = itemCard(it, name);
            m.put("estimate", appraise(it.getRarity(), it.getItemType()));
            out.add(m);
        }
        return out;
    }

    /** 分类统计（用于 tab 角标） */
    private List<Map<String, Object>> categoriesWithCount() {
        List<MarketItem> all = marketItemMapper.selectList(
                new LambdaQueryWrapper<MarketItem>().eq(MarketItem::getStatus, 0));
        Map<String, Long> counts = new LinkedHashMap<>();
        if (all != null) {
            for (MarketItem it : all) {
                String key = it.getItemType() == null ? "artifact" : it.getItemType();
                counts.merge(key, 1L, Long::sum); // 残篇 fragment 独立计数，不再并入法宝
            }
        }
        List<Map<String, Object>> out = new ArrayList<>();
        out.add(categoryCard("all", "全部货架", "🏮", counts.values().stream().mapToLong(Long::longValue).sum()));
        for (String key : List.of("artifact", "fragment", "technique", "divine_ability", "pill", "material")) {
            out.add(categoryCard(key, typeLabel(key), typeIcon(key), counts.getOrDefault(key, 0L)));
        }
        return out;
    }

    private Map<String, Object> categoryCard(String key, String label, String icon, long count) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("key", key);
        m.put("label", label);
        m.put("icon", icon);
        m.put("count", count);
        return m;
    }

    // ==========================================================
    // 二、买货
    // ==========================================================

    /**
     * 买入一件货品：扣灵石 → 货入储物空间 / 功法收录 / 丹药当场服用。
     */
    @Transactional
    public Map<String, Object> buy(String username, Long itemId) {
        String name = requireUsername(username);
        if (itemId == null || itemId < 1) {
            throw new IllegalArgumentException("货品编号不合法");
        }
        MarketItem item = marketItemMapper.selectById(itemId);
        if (item == null) {
            throw new IllegalArgumentException("此货已被搬空，摊主不认账");
        }
        if (item.getStatus() != null && item.getStatus() != 0) {
            throw new IllegalArgumentException("手慢了 —— 「" + item.getTitle() + "」已被别的道友买走");
        }
        String seller = item.getSeller();
        boolean privateStall = "user".equals(item.getSellerType()) && seller != null;
        if (privateStall && seller.equals(name)) {
            throw new IllegalArgumentException("自家的摊位，不必自买自卖；想收回就撤单");
        }
        long price = item.getPrice() == null ? 0L : item.getPrice();
        long balance = cultivationService.stonesBalance(name);
        if (balance < price) {
            throw new IllegalArgumentException("灵石不够：「" + item.getTitle() + "」开价 " + price
                    + "，你囊中仅有 " + balance + "。去任务阁交差或者卖掉点存货吧。");
        }

        // 抢占货品（status 仍为 0 才成交，防并发重复购买）
        int updated = marketItemMapper.update(null, new UpdateWrapper<MarketItem>()
                .set("status", 1)
                .set("buyer", name)
                .set("buy_time", LocalDateTime.now())
                .eq("id", itemId)
                .eq("status", 0));
        if (updated == 0) {
            throw new IllegalArgumentException("手慢了 —— 「" + item.getTitle() + "」刚被买走");
        }

        // 灵石支出：forum_income 记负入账（stonesBalance / 洞府余额口径自动扣减）
        ForumIncome income = new ForumIncome();
        income.setUsername(name);
        income.setStones(-price);
        income.setContribution(0L);
        income.setSource("market");
        income.setCreateTime(LocalDateTime.now());
        forumIncomeMapper.insert(income);

        String type = item.getItemType() == null ? "artifact" : item.getItemType();
        Map<String, Object> effect;
        if (privateStall) {
            // 道友私摊：卖家得灵石、原物离手，买家得一件同源藏品
            credit(seller, price);
            saveOrder(seller, "sell", item.getTitle(), type, item.getRarity(), price, name);
            if (item.getRewardId() != null) {
                secretRewardMapper.update(null, new UpdateWrapper<SecretReward>()
                        .set("status", 1)
                        .eq("id", item.getRewardId()));
            }
            effect = deliverPrivate(name, item, type);
        } else {
            effect = deliver(name, item, type);
        }
        saveOrder(name, "buy", item.getTitle(), type, item.getRarity(), price, seller);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("title", item.getTitle());
        data.put("itemType", type);
        data.put("price", price);
        data.put("privateStall", privateStall);
        data.put("effect", effect);
        data.put("message", effect.get("message"));
        data.put("stonesBalance", cultivationService.stonesBalance(name));
        return data;
    }

    /** 私摊成交：把卖家藏品复制一份给买家（原物归卖家、已标售出）
     *  摊主吆喝一并带过去，妖兽材料的两种用法不会在转手后丢失 */
    private Map<String, Object> deliverPrivate(String buyer, MarketItem item, String type) {
        Map<String, Object> effect = new LinkedHashMap<>();
        SecretReward origin = item.getRewardId() == null ? null
                : secretRewardMapper.selectById(item.getRewardId());
        String name = origin == null ? item.getTitle() : origin.getRewardName();
        String rarity = origin == null ? item.getRarity() : origin.getRarity();
        String sourceDetail = origin == null || origin.getDetail() == null
                ? item.getDescription() : origin.getDetail();
        String detail = sourceDetail == null || sourceDetail.isBlank()
                ? "自「" + item.getSeller() + "」的私摊购得「" + item.getTitle() + "」。"
                : clamp(sourceDetail, 240);

        SecretReward r = new SecretReward();
        r.setUsername(buyer);
        r.setItemId(item.getId());
        r.setRewardType(type);
        r.setRewardName(name);
        r.setRarity(rarity);
        r.setAmount(0L);
        r.setStatus(0);
        r.setDetail("自道友「" + item.getSeller() + "」私摊购得此物。 " + detail);
        r.setCreateTime(LocalDateTime.now());
        secretRewardMapper.insert(r);

        effect.put("into", "storage");
        effect.put("message", "「" + name + "」已从「" + item.getSeller() + "」私摊收入储物空间");
        return effect;
    }

    /** 灵石入账（卖出 / 私摊成交给卖家，正入账） */
    private void credit(String username, long amount) {
        ForumIncome income = new ForumIncome();
        income.setUsername(username);
        income.setStones(amount);
        income.setContribution(0L);
        income.setSource("market");
        income.setCreateTime(LocalDateTime.now());
        forumIncomeMapper.insert(income);
    }

    /** 发货：按货品类型分别入账，返回给前端的展示信息 */
    private Map<String, Object> deliver(String name, MarketItem item, String type) {
        Map<String, Object> effect = new LinkedHashMap<>();
        String title = item.getTitle();
        switch (type) {
            case "technique" -> {
                boolean learned = userSkillMapper.selectCount(
                        new LambdaQueryWrapper<UserSkill>().eq(UserSkill::getUsername, name)
                                .eq(UserSkill::getTitle, title)) == 0;
                if (learned) {
                    UserSkill skill = new UserSkill();
                    skill.setUsername(name);
                    // 坊市货品与 content_item 是两套 id，这里用 0 作哨兵，
                    // 避免 id 撞号导致功法阁把某本册子误判为「已参悟」
                    skill.setItemId(0L);
                    skill.setCost(0L); // 灵石已在坊市付讫，不再记贡献值消耗
                    skill.setTitle(title);
                    skill.setGrade(item.getGrade());
                    skill.setIcon(item.getIcon());
                    userSkillMapper.insert(skill);
                }
                saveReward(name, item, "technique", title, item.getRarity(),
                        "坊市淘得功法「" + title + "」，灵气一激自行认主，可去功法阁参悟温养。");
                effect.put("into", "skill");
                effect.put("message", "功法「" + title + "」已收录，去功法阁即可参悟");
            }
            case "pill" -> {
                long gain = pillGain(item.getGrade());
                cultivationService.settle(name, "market", "坊市丹药", "good", gain, 0, 0,
                        "你在坊市吞下「" + title + "」，药力霸道直冲丹田。疼得眼前发黑，但修为 +" + gain + "。");
                effect.put("into", "cultivation");
                effect.put("gain", gain);
                effect.put("message", "丹药入腹，「" + title + "」药力化开，修为 +" + gain);
            }
            case "material" -> {
                saveReward(name, item, "material", title, item.getRarity(),
                        item.getDescription() == null ? "妖兽材料，可服用或炼宝。"
                                : item.getDescription());
                effect.put("into", "storage");
                effect.put("message", "「" + title + "」已收入储物空间，可在坊市的寄售货栈选择服用或炼宝");
            }
            default -> {
                saveReward(name, item, type, title, item.getRarity(),
                        "自坊市购得「" + title + "」，摊主" + item.getSeller() + "交货时笑得意味深长。已收入储物空间。");
                effect.put("into", "storage");
                effect.put("message", "「" + title + "」已收入储物空间");
            }
        }
        return effect;
    }

    /** 丹药修为收益：按品阶 */
    private long pillGain(String grade) {
        String g = String.valueOf(grade == null ? "" : grade);
        ThreadLocalRandom rnd = ThreadLocalRandom.current();
        if (g.contains("天")) {
            return rnd.nextLong(1800, 3801);
        }
        if (g.contains("地")) {
            return rnd.nextLong(800, 1801);
        }
        if (g.contains("玄")) {
            return rnd.nextLong(350, 801);
        }
        return rnd.nextLong(120, 351);
    }

    // ==========================================================
    // 二·五、妖兽材料：服用增修为 / 炼宝成法器
    // ==========================================================

    /**
     * 处理储物空间里的妖兽材料：
     *   consume → 熔炼药力，修为按品阶增长（落 cultivation_log，methodKey=market）；
     *   forge   → 以材料为器胚炼成同品阶法器，转入储物空间的 artifact 藏品。
     * 两种用法都会消耗材料（secret_reward.status=1），不可重复使用。
     */
    @Transactional
    public Map<String, Object> useMaterial(String username, Long rewardId, String action) {
        String name = requireUsername(username);
        if (rewardId == null || rewardId < 1) {
            throw new IllegalArgumentException("材料编号不合法");
        }
        String mode = action == null ? "" : action.trim().toLowerCase();
        if (!"consume".equals(mode) && !"forge".equals(mode)) {
            throw new IllegalArgumentException("只可服用或炼宝，别拿材料当灵石花");
        }
        SecretReward reward = secretRewardMapper.selectById(rewardId);
        if (reward == null || !name.equals(reward.getUsername())) {
            throw new IllegalArgumentException("此物不在你的储物袋里");
        }
        if (!"material".equals(reward.getRewardType())) {
            throw new IllegalArgumentException("这不是妖兽材料，服下去会出人命");
        }
        if (reward.getStatus() != null && reward.getStatus() != 0) {
            throw new IllegalArgumentException(reward.getStatus() == 2
                    ? "材料正摆在私摊上，先撤单才能用"
                    : "此物已经用掉或卖出，不能再使第二回");
        }
        if ("consume".equals(mode) && !isEdible(reward.getRewardName(), reward.getDetail())) {
            String reason = FORGE_ONLY_REASON.get(reward.getRewardName());
            throw new IllegalArgumentException("「" + reward.getRewardName() + "」只可炼宝，不可服用"
                    + (reason == null ? "" : "——" + reason) + "。换个「炼宝」吧，别拿命试药。");
        }

        // 先抢占材料，再结算；任何失败都由事务回滚
        int updated = secretRewardMapper.update(null, new UpdateWrapper<SecretReward>()
                .set("status", 1)
                .eq("id", rewardId)
                .eq("status", 0));
        if (updated == 0) {
            throw new IllegalArgumentException("手慢了，此物刚被用掉");
        }

        String title = reward.getRewardName();
        String grade = gradeOf(reward.getRarity());
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("title", title);
        data.put("action", mode);
        if ("consume".equals(mode)) {
            long gain = materialGain(grade);
            Map<String, Object> settled = cultivationService.settle(name, "market", "坊市·服用妖兽材料",
                    "good", gain, 0, 0,
                    "你将「" + title + "」投入丹炉炼化，药力顺喉而下，修为 +" + gain + "。");
            data.put("gain", gain);
            data.put("cultivation", settled.get("cultivation"));
            data.put("breakthrough", settled.get("breakthrough"));
            data.put("message", "「" + title + "」药力化开，修为 +" + gain);
        } else {
            String product = FORGE_PRODUCTS.getOrDefault(title, "兽骨法器");
            String artifactName = grade + "·" + product;
            SecretReward forged = new SecretReward();
            forged.setUsername(name);
            forged.setItemId(reward.getItemId());
            forged.setRewardType("artifact");
            forged.setRewardName(artifactName);
            forged.setRarity(reward.getRarity());
            forged.setAmount(0L);
            forged.setStatus(0);
            forged.setDetail("以坊市购得的「" + title + "」为器胚，借魔火炼成「" + artifactName
                    + "」。材料已耗尽，法器已入储物空间，可再卖与坊市牙人。");
            forged.setCreateTime(LocalDateTime.now());
            secretRewardMapper.insert(forged);
            data.put("artifact", artifactName);
            data.put("message", "魔火炼宝，「" + title + "」化作了「" + artifactName + "」，已入储物空间");
        }
        return data;
    }

    /** 品阶：稀有度 → 货架文字品阶（材料没有独立 grade 字段，按稀有度折算） */
    private String gradeOf(String rarity) {
        return switch (String.valueOf(rarity == null ? "" : rarity)) {
            case "legendary", "epic" -> "天阶";
            case "rare" -> "地阶";
            case "uncommon" -> "玄阶";
            default -> "黄阶";
        };
    }

    /** 妖兽材料服用收益：约为同阶丹药的八成，品阶越高药力越猛 */
    private long materialGain(String grade) {
        ThreadLocalRandom rnd = ThreadLocalRandom.current();
        return switch (grade) {
            case "传说" -> rnd.nextLong(3000, 6001);
            case "天阶" -> rnd.nextLong(1200, 3001);
            case "地阶" -> rnd.nextLong(500, 1401);
            case "玄阶" -> rnd.nextLong(200, 601);
            default -> rnd.nextLong(70, 241);
        };
    }

    /** 文案截断，避免超过 description 字段长度 */
    private String clamp(String text, int max) {
        return text.length() <= max ? text : text.substring(0, max);
    }

    // ==========================================================
    // 三、卖货（坊市回购）
    // ==========================================================

    /**
     * 寄售回购：把储物空间里的法宝 / 残篇 / 神通 / 妖兽材料卖给坊市牙人，按品阶估价换灵石。
     * 卖出后物品从储物空间消失（status=1），不可再卖。
     */
    @Transactional
    public Map<String, Object> sell(String username, Long rewardId) {
        String name = requireUsername(username);
        if (rewardId == null || rewardId < 1) {
            throw new IllegalArgumentException("藏品编号不合法");
        }
        SecretReward reward = secretRewardMapper.selectById(rewardId);
        if (reward == null || !name.equals(reward.getUsername())) {
            throw new IllegalArgumentException("此物不在你的储物袋里");
        }
        String type = reward.getRewardType() == null ? "" : reward.getRewardType();
        if (!TRADEABLE_TYPES.contains(type)) {
            throw new IllegalArgumentException("坊市牙人只收法宝、残篇、神通与妖兽材料");
        }
        if (reward.getStatus() != null && reward.getStatus() != 0) {
            throw new IllegalArgumentException(reward.getStatus() == 2
                    ? "此物正在你的私摊上寄售，先撤单才能卖给牙人"
                    : "此物已离手，牙人不收第二回");
        }

        long price = appraise(reward.getRarity(), type);
        int updated = secretRewardMapper.update(null, new UpdateWrapper<SecretReward>()
                .set("status", 1)
                .eq("id", rewardId)
                .eq("status", 0));
        if (updated == 0) {
            throw new IllegalArgumentException("此物刚被卖出，手慢了");
        }

        credit(name, price);

        saveOrder(name, "sell", reward.getRewardName(), type, reward.getRarity(), price, "坊市牙人");

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("title", reward.getRewardName());
        data.put("price", price);
        data.put("message", "牙人捏着「" + reward.getRewardName() + "」端详半晌，丢了 " + price + " 块灵石给你");
        data.put("stonesBalance", cultivationService.stonesBalance(name));
        return data;
    }

    // ==========================================================
    // 三·五、玩家私摊（自由标价 / 撤单 / 散修捡漏）
    // ==========================================================

    /**
     * 自行挂单：把储物空间里的藏品摆上私摊，价格由玩家定（限估价 0.5~3 倍）。
     * 挂单期间藏品状态 = 2（寄售中），不在储物空间、也不能再卖给牙人；
     * 撤单后物归原主，售出后双向结算灵石。
     */
    @Transactional
    public Map<String, Object> listItem(String username, Long rewardId, Long price) {
        String name = requireUsername(username);
        if (rewardId == null || rewardId < 1) {
            throw new IllegalArgumentException("藏品编号不合法");
        }
        SecretReward reward = secretRewardMapper.selectById(rewardId);
        if (reward == null || !name.equals(reward.getUsername())) {
            throw new IllegalArgumentException("此物不在你的储物袋里");
        }
        String type = reward.getRewardType() == null ? "" : reward.getRewardType();
        if (!TRADEABLE_TYPES.contains(type)) {
            throw new IllegalArgumentException("私摊只寄售法宝、残篇、神通与妖兽材料");
        }
        if (reward.getStatus() != null && reward.getStatus() != 0) {
            throw new IllegalArgumentException(reward.getStatus() == 2
                    ? "此物已在私摊寄售，先撤单再改价"
                    : "此物已离手，不能再摆摊");
        }
        if (price == null || price < 1) {
            throw new IllegalArgumentException("请报个价，白送可不是魔宗作风");
        }

        long estimate = appraise(reward.getRarity(), type);
        long min = Math.max(10L, Math.round(estimate * 0.5));
        long max = Math.round(estimate * 3.0);
        if (price < min || price > max) {
            throw new IllegalArgumentException("标价越界：牙人估价 " + estimate
                    + " 灵石，本坊只准标 " + min + " ~ " + max + " 灵石（漫天要价没人接）");
        }

        int updated = secretRewardMapper.update(null, new UpdateWrapper<SecretReward>()
                .set("status", 2)
                .eq("id", rewardId)
                .eq("status", 0));
        if (updated == 0) {
            throw new IllegalArgumentException("此物刚被摆上摊，手慢了");
        }

        MarketItem stall = new MarketItem();
        stall.setSeller(name);
        stall.setSellerType("user");
        stall.setTitle(reward.getRewardName());
        String detail = reward.getDetail() == null || reward.getDetail().isBlank()
                ? "售出不退。" : clamp(reward.getDetail(), 260);
        stall.setDescription(clamp("道友私摊 · " + detail + " 标价 " + price + " 灵石，议价免谈。", 290));
        stall.setItemType(type);
        stall.setGrade(null);
        stall.setRarity(reward.getRarity() == null ? "common" : reward.getRarity());
        stall.setIcon(rewardIcon(type));
        stall.setRewardId(rewardId);
        stall.setPrice(price);
        stall.setStatus(0);
        stall.setCreateTime(LocalDateTime.now());
        marketItemMapper.insert(stall);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("itemId", stall.getId());
        data.put("price", price);
        data.put("estimate", estimate);
        data.put("message", "「" + reward.getRewardName() + "」已摆上私摊，开价 " + price + " 灵石，待人识货");
        return data;
    }

    /** 撤单：未售出的私摊货收回储物空间 */
    @Transactional
    public Map<String, Object> cancel(String username, Long itemId) {
        String name = requireUsername(username);
        if (itemId == null || itemId < 1) {
            throw new IllegalArgumentException("货品编号不合法");
        }
        MarketItem item = marketItemMapper.selectById(itemId);
        if (item == null || !"user".equals(item.getSellerType()) || !name.equals(item.getSeller())) {
            throw new IllegalArgumentException("这不是你的私摊");
        }
        if (item.getStatus() != null && item.getStatus() != 0) {
            throw new IllegalArgumentException(item.getStatus() == 1
                    ? "此货已成交，撤不了了" : "此单已撤过");
        }
        int updated = marketItemMapper.update(null, new UpdateWrapper<MarketItem>()
                .set("status", 2)
                .eq("id", itemId)
                .eq("status", 0));
        if (updated == 0) {
            throw new IllegalArgumentException("手慢了 —— 此货刚被买走");
        }
        if (item.getRewardId() != null) {
            secretRewardMapper.update(null, new UpdateWrapper<SecretReward>()
                    .set("status", 0)
                    .eq("id", item.getRewardId()));
        }

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("title", item.getTitle());
        data.put("message", "「" + item.getTitle() + "」已收回储物空间，摊位撤了");
        return data;
    }

    /**
     * 游方散修逛坊市：每次刷新有 18% 概率挑一件「价格合理」的玩家私摊买走，
     * 让单人玩家也有成交机会。价格 ≤ 牙人估价 × 1.5 才算合理（漫天要价的摊子没人接）。
     */
    private void drifterVisit() {
        if (ThreadLocalRandom.current().nextInt(100) >= 18) {
            return;
        }
        List<MarketItem> stalls = marketItemMapper.selectList(
                new LambdaQueryWrapper<MarketItem>()
                        .eq(MarketItem::getStatus, 0)
                        .eq(MarketItem::getSellerType, "user")
                        .orderByAsc(MarketItem::getPrice)
                        .last("LIMIT 20"));
        if (stalls == null || stalls.isEmpty()) {
            return;
        }
        for (MarketItem stall : stalls) {
            long estimate = appraise(stall.getRarity(), stall.getItemType());
            if (stall.getPrice() == null || stall.getPrice() > estimate * 1.5) {
                continue; // 太贵，散修绕着走
            }
            String seller = stall.getSeller();
            if (seller == null) {
                continue;
            }
            int updated = marketItemMapper.update(null, new UpdateWrapper<MarketItem>()
                    .set("status", 1)
                    .set("buyer", "游方散修")
                    .set("buy_time", LocalDateTime.now())
                    .eq("id", stall.getId())
                    .eq("status", 0));
            if (updated == 0) {
                continue;
            }
            credit(seller, stall.getPrice());
            saveOrder(seller, "sell", stall.getTitle(), stall.getItemType(),
                    stall.getRarity(), stall.getPrice(), "游方散修");
            if (stall.getRewardId() != null) {
                secretRewardMapper.update(null, new UpdateWrapper<SecretReward>()
                        .set("status", 1)
                        .eq("id", stall.getRewardId()));
            }
            return; // 一位散修一次只收一件
        }
    }

    private String rewardIcon(String type) {
        return switch (type) {
            case "fragment" -> "📜";
            case "divine_ability" -> "✨";
            case "material" -> "🐾";
            default -> "🏺";
        };
    }

    /**
     * 牙人估价：稀有度基准价 × 类型系数（确定性，保证前端展示与后端校验一致，
     * 玩家填的标价不会因每次重算浮动而被误判越界）。
     */
    private long appraise(String rarity, String type) {
        long base = switch (String.valueOf(rarity == null ? "" : rarity)) {
            case "legendary" -> 2400L;
            case "epic" -> 900L;
            case "rare" -> 340L;
            case "uncommon" -> 130L;
            default -> 45L;
        };
        double factor = switch (type) {
            case "divine_ability" -> 1.3;
            case "fragment" -> 0.8;
            case "material" -> 0.85;
            default -> 1.0;
        };
        return Math.max(10L, Math.round(base * factor));
    }

    /** 可寄售列表（含估价），供前端「寄售回购」面板渲染 */
    private List<Map<String, Object>> sellableCards(String name) {
        List<SecretReward> list;
        try {
            list = secretRewardMapper.selectList(new LambdaQueryWrapper<SecretReward>()
                    .eq(SecretReward::getUsername, name)
                    .eq(SecretReward::getStatus, 0)
                    .in(SecretReward::getRewardType, TRADEABLE_TYPES.toArray(String[]::new))
                    .orderByDesc(SecretReward::getCreateTime)
                    .orderByDesc(SecretReward::getId)
                    .last("LIMIT 40"));
        } catch (Exception e) {
            return new ArrayList<>();
        }
        List<Map<String, Object>> out = new ArrayList<>();
        if (list == null) {
            return out;
        }
        for (SecretReward r : list) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", r.getId());
            m.put("name", r.getRewardName());
            m.put("rewardType", r.getRewardType());
            m.put("typeLabel", switch (r.getRewardType() == null ? "" : r.getRewardType()) {
                case "artifact" -> "法宝";
                case "fragment" -> "上古残篇";
                case "divine_ability" -> "天赋神通";
                case "material" -> "妖兽材料";
                default -> "奇物";
            });
            m.put("icon", switch (r.getRewardType() == null ? "" : r.getRewardType()) {
                case "artifact" -> "🏺";
                case "fragment" -> "📜";
                case "divine_ability" -> "✨";
                case "material" -> "🐾";
                default -> "📦";
            });
            m.put("rarity", r.getRarity() == null ? "common" : r.getRarity());
            m.put("estimate", appraise(r.getRarity(), r.getRewardType()));
            if ("material".equals(r.getRewardType())) {
                m.put("edible", isEdible(r.getRewardName(), r.getDetail()));
            }
            out.add(m);
        }
        return out;
    }

    // ==========================================================
    // 四、交易手札 & 自动补货
    // ==========================================================

    /** 我的交易手札：最近 20 条买卖流水，时间倒序 */
    public List<MarketOrder> orders(String username, int limit) {
        String name = requireUsername(username);
        List<MarketOrder> list = marketOrderMapper.selectList(
                new LambdaQueryWrapper<MarketOrder>().eq(MarketOrder::getUsername, name)
                        .orderByDesc(MarketOrder::getCreateTime)
                        .orderByDesc(MarketOrder::getId)
                        .last("LIMIT " + Math.min(Math.max(limit, 1), 50)));
        return list == null ? new ArrayList<>() : list;
    }

    /** 自动补货：NPC 在售货品不足 MIN_STOCK 时补货（玩家私摊不计入，不占摊位额度） */
    private void restock() {
        Long onSale = marketItemMapper.selectCount(
                new LambdaQueryWrapper<MarketItem>()
                        .eq(MarketItem::getStatus, 0)
                        .eq(MarketItem::getSellerType, "npc"));
        long need = MIN_STOCK - (onSale == null ? 0 : onSale);
        for (long i = 0; i < need; i++) {
            marketItemMapper.insert(randomGoods());
        }
    }

    /** NPC 摊主名池 */
    private static final String[] NPC_SELLERS = {
            "噬魂老魔", "白骨夫人", "赤炎老祖", "玄阴子", "鬼手药王", "幽冥牙人", "血衣楼主"
    };

    /** 随机生成一件 NPC 货品（品阶权重：黄 50% / 玄 30% / 地 15% / 天 5%） */
    private MarketItem randomGoods() {
        ThreadLocalRandom rnd = ThreadLocalRandom.current();
        // 20 席：丹药 5 / 妖兽材料 7 为主力，货架不再被法宝刷屏
        String[] types = {
                "artifact", "artifact", "artifact",
                "technique", "technique",
                "divine_ability", "divine_ability",
                "pill", "pill", "pill", "pill", "pill",
                "fragment",
                "material", "material", "material", "material", "material", "material", "material"
        };
        String type = types[rnd.nextInt(types.length)];

        int roll = rnd.nextInt(100);
        String grade;
        String rarity;
        long base;
        if (roll < 50) {
            grade = "黄阶"; rarity = "common";   base = rnd.nextLong(120, 321);
        } else if (roll < 80) {
            grade = "玄阶"; rarity = "uncommon"; base = rnd.nextLong(380, 901);
        } else if (roll < 95) {
            grade = "地阶"; rarity = "rare";     base = rnd.nextLong(1200, 2801);
        } else if (roll < 99) {
            grade = "天阶"; rarity = "epic";     base = rnd.nextLong(2600, 6501);
        } else {
            grade = "传说"; rarity = "legendary"; base = rnd.nextLong(7000, 15001); // 传说：货架稀客，金光闪闪
        }
        double factor = switch (type) {
            case "technique" -> 1.1;
            case "divine_ability" -> 1.3;
            case "pill" -> 0.5;
            case "fragment" -> 0.7;
            case "material" -> 0.9;
            default -> 1.0;
        };

        String title;
        String description;
        if ("material".equals(type)) {
            Material material = MATERIALS.get(rnd.nextInt(MATERIALS.size()));
            title = material.name();
            description = materialDetail(material, grade);
        } else {
            List<Goods> pool = GOODS_POOL.getOrDefault(type, GOODS_POOL.get("artifact"));
            Goods goods = pool.get(rnd.nextInt(pool.size()));
            title = goods.name();
            description = clamp("【" + grade + "】" + goods.detail(), 290);
        }

        MarketItem item = new MarketItem();
        item.setSeller(NPC_SELLERS[rnd.nextInt(NPC_SELLERS.length)]);
        item.setSellerType("npc");
        item.setTitle(title);
        item.setDescription(description);
        item.setItemType(type);
        item.setGrade(grade);
        item.setRarity(rarity);
        item.setIcon(typeIcon(type));
        item.setPrice(Math.max(20L, Math.round(base * factor)));
        item.setStatus(0);
        item.setCreateTime(LocalDateTime.now());
        return item;
    }

    /** 妖兽材料说明：写清出处、能否服用、炼宝产物，玩家买前就知道能怎么用 */
    private String materialDetail(Material material, String grade) {
        String head = "【" + grade + "妖兽材料】" + material.name();
        String forge = "；炼宝：以此物为器胚可炼成「" + material.product() + "」（" + grade
                + "法宝），炼成后入储物空间，亦可卖与牙人。";
        if (!material.edible()) {
            // 「只可炼宝」写在最前，即便 detail 被截断也仍可据此判定用途
            return clamp(head + "，只可炼宝，不可服用——" + material.forgeOnlyReason()
                    + "。取自" + material.source() + "。" + forge.substring(1), 290);
        }
        return clamp(head + "，取自" + material.source() + "。服用：" + material.effect() + forge, 290);
    }

    /**
     * 材料能否服用：先按目录精确判定，老数据（名称不在目录里）退回按 detail 里的「服用：」文案判定。
     * 供货架卡片、寄售列表、服用校验共用，避免前后端口径不一致。
     */
    private boolean isEdible(String title, String detail) {
        Boolean edible = title == null ? null : MATERIAL_EDIBLE.get(title);
        if (edible != null) {
            return edible;
        }
        return detail == null || detail.contains("服用：");
    }

    private String typeIcon(String type) {
        return switch (type) {
            case "technique" -> "📕";
            case "divine_ability" -> "👁️";
            case "pill" -> "💊";
            case "fragment" -> "📜";
            case "material" -> "🐾";
            default -> "⚔️";
        };
    }

    private String typeLabel(String key) {
        return switch (key) {
            case "fragment" -> "残篇";
            case "technique" -> "功法";
            case "divine_ability" -> "神通";
            case "pill" -> "丹药";
            case "material" -> "妖兽材料";
            default -> "法宝";
        };
    }

    // ----------------------------------------------------------
    // 落库辅助
    // ----------------------------------------------------------

    /** 落一条交易流水 */
    private void saveOrder(String username, String tradeType, String title, String itemType,
                           String rarity, long price, String counterparty) {
        MarketOrder order = new MarketOrder();
        order.setUsername(username);
        order.setTradeType(tradeType);
        order.setTitle(title);
        order.setItemType(itemType);
        order.setRarity(rarity);
        order.setPrice(price);
        order.setCounterparty(counterparty);
        order.setCreateTime(LocalDateTime.now());
        marketOrderMapper.insert(order);
    }

    /** 货入储物空间（法宝 / 残篇 / 神通 / 妖兽材料 / 功法留档） */
    private void saveReward(String username, MarketItem item, String rewardType,
                            String rewardName, String rarity, String detail) {
        SecretReward r = new SecretReward();
        r.setUsername(username);
        r.setItemId(item.getId()); // 坊市货品 id（item_id 仅作溯源）
        r.setRewardType(rewardType);
        r.setRewardName(rewardName);
        r.setRarity(rarity);
        r.setAmount(0L);
        r.setStatus(0);
        r.setDetail(detail);
        r.setCreateTime(LocalDateTime.now());
        secretRewardMapper.insert(r);
    }

    private String requireUsername(String username) {
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("用户名不能为空");
        }
        return username.trim();
    }
}
