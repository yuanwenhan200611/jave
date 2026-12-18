package com.fenglin.springboottest.domain;

import com.fenglin.springboottest.entity.GxCommission;

import java.util.*;

/**
 * 鬼域模板目录：每个副本一套场景节点 / 候选规则 / 线索 / 收容物 / 隐藏交易。
 *
 * 线索与规则的一致性约定（重要，改动务必遵守）：
 * - 每条线索的 ruleIdx 指向本模板 rules 里的某一条规则（原始下标，0..n-1），-1 表示中性氛围线索。
 * - 线索正文必须真实支持它所指向的那条规则，不要出现正文与规则语义相反的情况。
 * - 进入副本时随机决定「本局真实规则」是哪一条原始规则（trueOrig），再把候选规则洗牌展示。
 *   搜证时只有 ruleIdx == trueOrig 的线索才被标记为关键线索（gx_clue.key_clue=1），
 *   其余指向别的规则或中性线索一律 keyClue=0。这样玩家顺着标红线索就能推理出真实规则。
 * - 反背攻略：候选规则展示顺序每局洗牌、真实规则随机、规则文本做轻微措辞微调，玩家无法死背答案。
 */
public final class GxDomainTemplates {

    private GxDomainTemplates() {}

    /** 线索：指向某条候选规则（ruleIdx），或为中性线索（-1）。 */
    public static class Clue {
        public String code;
        public String kind;
        public String title;
        public String content;
        public int ruleIdx;

        public Clue(String code, String kind, String title, String content, int ruleIdx) {
            this.code = code; this.kind = kind; this.title = title;
            this.content = content; this.ruleIdx = ruleIdx;
        }
    }

    /** 场景节点：x/y 用于图形化地图布局；type 决定交互。 */
    public static class Scene {
        public String id;
        public String name;
        public String type;      // entrance / normal / danger / trade / relic / exit
        public String icon;
        public String desc;
        public int x;
        public int y;
        public List<Clue> clues = new ArrayList<>();

        public Scene(String id, String name, String type, String icon, String desc, int x, int y) {
            this.id = id; this.name = name; this.type = type; this.icon = icon;
            this.desc = desc; this.x = x; this.y = y;
        }
        public Scene clue(Clue c) { this.clues.add(c); return this; }
    }

    /** 收容物（收容成功后入诡物仓库）。 */
    public static class Relic {
        public String name, ability, element, rules, icon;
        public Relic(String name, String ability, String element, String rules, String icon) {
            this.name = name; this.ability = ability; this.element = element;
            this.rules = rules; this.icon = icon;
        }
    }

    /** 一个完整鬼域模板。 */
    public static class Domain {
        public String key;
        public String ghostName;
        public String intro;
        public List<Scene> scenes = new ArrayList<>();
        public List<String> rules = new ArrayList<>();
        public String relicName, relicAbility, relicElement, relicRules, relicIcon;
        public String tradeName, tradeDesc;

        public Domain(String key, String ghostName, String intro) {
            this.key = key; this.ghostName = ghostName; this.intro = intro;
        }
        public Domain scene(Scene s) { this.scenes.add(s); return this; }
        public Domain rules(String... r) { this.rules.addAll(Arrays.asList(r)); return this; }
        public Domain relic(String n, String a, String e, String rules, String icon) {
            this.relicName = n; this.relicAbility = a; this.relicElement = e;
            this.relicRules = rules; this.relicIcon = icon; return this;
        }
        public Domain trade(String name, String desc) { this.tradeName = name; this.tradeDesc = desc; return this; }
    }

    private static final Map<String, Domain> ALL = new LinkedHashMap<>();

    static {
        // ① 深夜写字楼 · 异常回声
        Domain office = new Domain("office", "打字者",
            "17 层的灯又亮了。电梯停在 16 与 17 之间，门缝里漏出规律的键盘声。");
        office.scene(new Scene("s1", "楼层大厅", "entrance", "▤", "前台空无一人，监控屏雪花闪烁。电梯按钮只有 1 与 17 亮着。", 0, 0)
            .clue(new Clue("c1a", "纸条", "前台登记本", "「凡听见打字声，请立刻乘电梯下楼，不要在 17 层逗留。」", 0))
            .clue(new Clue("c1b", "痕迹", "地面水印", "一串湿脚印从电梯口延伸向走廊，没有回程。", -1)));
        office.scene(new Scene("s2", "东走廊", "normal", "▥", "日光灯管发出细微嗡鸣，尽头的安全出口指示牌忽明忽暗。", 1, 0)
            .clue(new Clue("c2a", "录音", "手机残存录音", "「它敲一下、两下……必须在第三下之前走出去。」", 1)));
        office.scene(new Scene("s3", "17 层办公区", "danger", "▦", "整层工位整齐排列，每台显示器都亮着同一份空白文档。键盘声从最深处传来。", 2, 0)
            .clue(new Clue("c3a", "纸条", "贴在水杯上的便利贴", "「别跟着它数数，敲到第三下就来不及了。」", 1))
            .clue(new Clue("c3b", "物件", "倒扣的相框", "照片里所有人的脸都被裁掉了。", -1)));
        office.scene(new Scene("s4", "打印间", "normal", "▧", "打印机吞吐着空白纸，每张纸角落都印着一个相同的时刻。", 0, 1)
            .clue(new Clue("c4a", "纸条", "卡纸背面", "「键盘停下来的那一秒，才是动手封印的时机。」", 2)));
        office.scene(new Scene("s5", "楼梯间", "relic", "▨", "消防通道里摆着一只旧烛台，烛火没有温度，却照得清阴影里的东西。", 1, 1)
            .clue(new Clue("c5a", "物件", "烛台底座刻字", "「以光噬影，影亦噬人。」", -1)));
        office.scene(new Scene("s6", "电梯厅", "exit", "▩", "电梯门反复开合。这里是离开的唯一通道。", 2, 1));
        office.rules(
            "打字声响起时，立刻离开该楼层。",
            "键盘声敲到第 3 下之前，必须离开办公区。",
            "打字声停止的瞬间，才是收容的窗口。"
        );
        office.relic("残焰烛台", "驱散低阶诡异，短暂照亮阴影", "火", "每用一次体温下降 0.2℃，不可连续超过两次。", "🕯️");
        office.trade("没有影子的人", "它说：「给我一段记忆，我告诉你它什么时候停下。」");
        ALL.put(office.key, office);

        // ② 午夜电梯 · 负一层
        Domain lift = new Domain("lift", "镜中人",
            "3:33，电梯在无人呼叫的情况下停靠。镜面里，多出一个没有影子的人。");
        lift.scene(new Scene("s1", "公寓门厅", "entrance", "▤", "信箱塞满无人认领的信。电梯显示屏定格在 3:33。", 0, 0)
            .clue(new Clue("c1a", "纸条", "物业告示", "「3:33 之后电梯停运，任何呼救都不是人发出的。」", 2)));
        lift.scene(new Scene("s2", "电梯轿厢", "danger", "▥", "四面皆是镜面。你看见自己的倒影，慢了半拍才抬手。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "镜面指纹", "指纹从内侧向外：「别盯着镜子，等门开再抬头。」", 1))
            .clue(new Clue("c2b", "录音", "轿厢内残留声", "「它若先抬手，你就闭眼数到十，别看它。」", 0)));
        lift.scene(new Scene("s3", "镜面走廊", "normal", "▦", "走廊两侧全是镜子，映出无穷多个自己。", 2, 0)
            .clue(new Clue("c3a", "纸条", "镜缝里的纸片", "「倒影先动的时候，闭上眼睛才安全。」", 0)));
        lift.scene(new Scene("s4", "监控室", "normal", "▧", "老式监控循环播放着电梯空转的画面。", 0, 1)
            .clue(new Clue("c4a", "录音", "值班录音", "「负一层没有楼层按钮，3:33 那趟电梯谁都不许上。」", 2)));
        lift.scene(new Scene("s5", "设备间", "relic", "▨", "一只倒走的怀表静静躺在配电箱上，秒针逆行。", 1, 1)
            .clue(new Clue("c5a", "物件", "怀表背面", "「倒转三分钟，代价是一段真实。」", -1)));
        lift.scene(new Scene("s6", "负一层", "exit", "▩", "门开时，一片漆黑。这里本不该存在。", 2, 1));
        lift.rules(
            "镜中的倒影比你先动时，立刻闭眼数到十。",
            "进入轿厢后不要看镜子，直到门完全打开。",
            "3:33 之后绝不踏入电梯，无论谁在呼喊。"
        );
        lift.relic("逆行怀表", "回溯三分钟内的记忆窗口", "时", "每次回溯随机遗忘一段真实记忆，禁止连续使用。", "⏱️");
        lift.trade("镜中的你", "「借我你的影子，我替你走出这层楼。」");
        ALL.put(lift.key, lift);

        // ③ 红衣站台 · 末班车
        Domain station = new Domain("station", "红衣客",
            "末班车总点停一站。站台上站满穿红衣的人，他们从不说话，只是看着你。");
        station.scene(new Scene("s1", "检票口", "entrance", "▤", "闸机全部打开，票箱里堆满红色的车票。", 0, 0)
            .clue(new Clue("c1a", "纸条", "废弃车票背面", "「他们问什么，你都别答，答了就留下。」", 0)));
        station.scene(new Scene("s2", "站台", "danger", "▥", "红衣人整齐地站在黄线外。风很冷，他们却冒着一白汽。", 1, 0)
            .clue(new Clue("c2b", "录音", "广播杂音", "「若有人问时间，把表拨慢三分钟再答。」", 2))
            .clue(new Clue("c2a", "痕迹", "地面水渍", "水渍在黄线内侧戛然而止，没有一个人越线。", -1)));
        station.scene(new Scene("s3", "长椅区", "normal", "▦", "长椅上坐着一位红衣人，手里攥着一张纸条。", 2, 0)
            .clue(new Clue("c3a", "纸条", "红衣人手里", "「答错时间的人，会留下来作伴。」", 2)));
        station.scene(new Scene("s4", "广播室", "normal", "▧", "控制台亮着，麦克风里传出自己的呼吸声。", 0, 1)
            .clue(new Clue("c4a", "录音", "广播底稿", "「念到名字时蹲下数到十，千万别应声。」", 1)));
        station.scene(new Scene("s5", "信号房", "relic", "▨", "一台信号屏蔽器搁在桌上，指示灯还亮着。", 1, 1)
            .clue(new Clue("c5a", "物件", "设备标签", "「隔绝指引，也隔绝求救。」", -1)));
        station.scene(new Scene("s6", "末节车厢", "exit", "▩", "车门敞开着，车厢里空无一人，却坐满了红。", 2, 1));
        station.rules(
            "无论红衣人问什么，都不要回答。",
            "广播念到你名字时，蹲下数到十，切勿应声。",
            "有人问时间时，把手表拨慢三分钟再回答。"
        );
        station.relic("断讯器", "屏蔽诡异的声波与感应指引", "雾", "使用后短时间内也无法向外求援。", "📡");
        station.trade("红衣领路人", "「跟我上车，我带你去没有站台的地方。」");
        ALL.put(station.key, station);

        // ④ 回声教室 · 笔录收集
        Domain school = new Domain("school", "朗读者",
            "空教室里传来齐声朗读，桌椅上空无一人。声音念着一本不存在的教材。");
        school.scene(new Scene("s1", "教学楼门厅", "entrance", "▤", "公告栏贴着一张泛黄的值日表，名字全被划掉。", 0, 0)
            .clue(new Clue("c1a", "纸条", "值日表背面", "「朗读停下来的空档，赶紧把规则记下来，别出声。」", 2)));
        school.scene(new Scene("s2", "走廊", "normal", "▥", "走廊尽头的教室亮着灯，朗读声从那里溢出。", 1, 0)
            .clue(new Clue("c2a", "录音", "录音笔", "「……请翻开第八间教室的课本。」", -1)));
        school.scene(new Scene("s3", "三层教室", "danger", "▦", "讲台空着，课的朗读声整齐划一，像在等谁接话。", 2, 0)
            .clue(new Clue("c3a", "纸条", "课桌刻字", "「点到名字就捂住耳朵，千万别应。」", 0))
            .clue(new Clue("c3b", "痕迹", "粉笔灰脚印", "脚印只进不出。", -1)));
        school.scene(new Scene("s4", "储物柜区", "normal", "▧", "一排储物柜，其中一扇虚掩着。", 0, 1)
            .clue(new Clue("c4a", "纸条", "柜内笔记本", "「朗读没结束前，眼睛别往讲台上看。」", 1)));
        school.scene(new Scene("s5", "讲台暗格", "relic", "▨", "暗格里藏着手写笔记，纸页会自己翻动。", 1, 1)
            .clue(new Clue("c5a", "物件", "笔记封面", "「记下规则的人，暂时不会被记住。」", -1)));
        school.scene(new Scene("s6", "楼梯口", "exit", "▩", "下楼就是安全区，朗读声在身后渐弱。", 2, 1));
        school.rules(
            "听到朗读叫到名字，立刻堵住耳朵，切勿回应。",
            "进入教室后不要看向讲台，直到朗读结束。",
            "朗读停顿时迅速记录规则，不要出声。"
        );
        school.relic("自翻笔记", "记录诡异规则，提升破译效率", "梦", "纸页会自行翻动，使用者逐渐分不清是谁在书写。", "📖");
        school.trade("班主任", "「把你的名字借我，这节课就不点你了。」");
        ALL.put(school.key, school);

        // ⑤ 井底来客 · 高危
        Domain well = new Domain("well", "井底来客",
            "枯井深处传来叫你名字的声音。井水一个月内上涨了十米，却没有人打过水。");
        well.scene(new Scene("s1", "村口", "entrance", "▤", "村子空无一人，狗都不叫。井台在最深处。", 0, 0)
            .clue(new Clue("c1a", "纸条", "村口告示", "「探井勿超过三秒，久视必被它记住。」", 0)));
        well.scene(new Scene("s2", "井台", "danger", "▥", "井口结着薄霜，向下望去是一片不反光的黑。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "井沿抓痕", "「它每喊一声名字，水就涨一米，第三次前必须走。」", 1))
            .clue(new Clue("c2b", "录音", "井内回声", "「别回话，一应答就成了邀约。」", 2)));
        well.scene(new Scene("s3", "老屋", "normal", "▦", "屋里摆着一碗还温的水，桌上留着第七副碗筷。", 2, 0)
            .clue(new Clue("c3a", "纸条", "墙上刻痕", "「叫到第三声时，井水就漫到井口了。」", 1)));
        well.scene(new Scene("s4", "井壁", "normal", "▧", "下到半途，井壁上密密麻麻刻满名字。", 0, 1)
            .clue(new Clue("c4a", "纸条", "最新刻痕", "「应过声的人，名字都被划掉了。」", 2)));
        well.scene(new Scene("s5", "供奉龛", "relic", "▨", "龛里供着一盏人皮灯笼，光照亮了本不存在的东西。", 1, 1)
            .clue(new Clue("c5a", "物件", "龛底刻字", "「显形之物，亦会显形你。」", -1)));
        well.scene(new Scene("s6", "山路出口", "exit", "▩", "通往山外的路。井里的声音在身后越来越轻。", 2, 1));
        well.rules(
            "绝不向井内张望超过三秒。",
            "它每叫一次名字就上涨一米，务必在第三次前离开。",
            "任何应答都会被视为邀约，全程保持沉默。"
        );
        well.relic("人皮灯", "显形高阶诡异的轮廓", "血", "持有者逐渐分不清自己与灯，需锚点稳定。", "🏮");
        well.trade("井中人", "「下来吧，下面很暖和。」");
        ALL.put(well.key, well);

        // ⑥ 走廊尽头的门 · 多出的门
        Domain corridor = new Domain("corridor", "门后客",
            "每层楼的走廊尽头都会多出一扇门，门牌号正好是房间号的两倍。");
        corridor.scene(new Scene("s1", "居民楼门厅", "entrance", "▤", "信箱锈迹斑斑，墙上的楼层示意图少画了一扇门。", 0, 0)
            .clue(new Clue("c1a", "纸条", "住户须知", "「门牌号是房号两倍的门，一律不得开启。」", 0)));
        corridor.scene(new Scene("s2", "长廊", "normal", "▥", "声控灯一盏盏亮起，尽头那扇门没有灯照到它。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "墙上涂鸦", "「听见有人报门牌号，别应，也别回头。」", 2)));
        corridor.scene(new Scene("s3", "尽头门前", "danger", "▦", "门缝里透出不属于任何房间的暖光，门把手是温的。", 2, 0)
            .clue(new Clue("c3a", "纸条", "门缝塞着的纸条", "「如果它自己开了，退到楼梯口，别看里面。」", 1))
            .clue(new Clue("c3b", "痕迹", "猫眼的反光", "从门内看出去的猫眼，被贴上了胶布。", -1)));
        corridor.scene(new Scene("s4", "值班室", "normal", "▧", "旧式值班表摊开着，某一行的门牌号被人反复涂改。", 0, 1)
            .clue(new Clue("c4a", "纸条", "值班记录", "「404 对应的那扇门编号是 808，谁开谁失踪。」", 0)));
        corridor.scene(new Scene("s5", "配电间", "relic", "▨", "配电箱上钉着一排封门铜钉，钉尖朝着门的方向。", 1, 1)
            .clue(new Clue("c5a", "物件", "铜钉说明", "「把钉子楔进门缝，它就认不出这是谁家。」", -1)));
        corridor.scene(new Scene("s6", "安全楼梯", "exit", "▩", "楼梯间的安全灯是冷绿色的，这里才是真正的出口。", 2, 1));
        corridor.rules(
            "不要打开门牌号是自己房间号两倍的门。",
            "若门自己开了，立刻远离并报告，不要靠近查看。",
            "走廊里听到有人喊门牌号，不要回应也不要回头。"
        );
        corridor.relic("封门铜钉", "楔入门缝，阻断异常之门的开启", "影", "每楔一次会忘记一个熟人的门牌号。", "📌");
        corridor.trade("门后的邻居", "「开一条缝，我告诉你它数到几就会敲门。」");
        ALL.put(corridor.key, corridor);

        // ⑦ 地铁十三号线 · 空车
        Domain subway = new Domain("subway", "空车乘员",
            "13 号线在无乘客时段自行运行，车厢里坐满低着头的人，却没有一张票。");
        subway.scene(new Scene("s1", "进站闸机", "entrance", "▤", "闸机全部开放，显示屏上的末班车时间是空白。", 0, 0)
            .clue(new Clue("c1a", "纸条", "时刻表背面", "「报出表上没有的站名时，闭眼数到十，别看窗外。」", 2)));
        subway.scene(new Scene("s2", "站台", "normal", "▥", "站台空旷，广播却一遍遍提示列车进站。", 1, 0)
            .clue(new Clue("c2a", "纸条", "站务便签", "「满车人都不抬头，那趟车别上；上了也要下一站就下。」", 1)));
        subway.scene(new Scene("s3", "车厢", "danger", "▦", "车厢里坐满了低头的人，有人缓缓转过头来看你。", 2, 0)
            .clue(new Clue("c3a", "纸条", "车厢广告贴纸", "「别回答任何问时间的人，也别看他们的脸。」", 0))
            .clue(new Clue("c3b", "痕迹", "座位上的折痕", "每个座位都压出一个人的形状，却没有一个起身。", -1)));
        subway.scene(new Scene("s4", "调度室", "normal", "▧", "监控画面里，列车在两站之间消失了三分钟。", 0, 1)
            .clue(new Clue("c4a", "录音", "调度日志", "「空车报站会多出一个站名，数到十它才过去。」", 2)));
        subway.scene(new Scene("s5", "检修间", "relic", "▨", "工具柜里一副静音耳塞，戴着它听不见任何报站。", 1, 1)
            .clue(new Clue("c5a", "物件", "耳塞标签", "「听不见它也看不见窗外的站台。」", -1)));
        subway.scene(new Scene("s6", "出站口", "exit", "▩", "闸机尽头是地面出口，冷风从外面灌进来。", 2, 1));
        subway.rules(
            "车厢里有人问时间，不要回答也不要对视。",
            "坐满人的车厢若没有一名乘客抬头，立刻在下一站下车。",
            "听到广播报出不在时刻表上的站名，闭眼数到十再睁眼。"
        );
        subway.relic("静音耳塞", "屏蔽诡异的报站与呼唤", "雾", "戴上后连同伴的呼喊也听不见。", "🎧");
        subway.trade("无票车长", "「补一张票，我让这趟车不在你的站停。」");
        ALL.put(subway.key, subway);

        // ⑧ 长明公寓 · 404 不灭灯
        Domain apartment = new Domain("apartment", "窥灯者",
            "404 的灯从搬入那晚起就没灭过，搬走的人都说「它还在看着我」。");
        apartment.scene(new Scene("s1", "公寓大堂", "entrance", "▤", "信箱上 404 的锁孔是新的，其余都锈死了。", 0, 0)
            .clue(new Clue("c1a", "纸条", "物业留言", "「屋里叫你名字的，别答，那不是住户。」", 2)));
        apartment.scene(new Scene("s2", "四楼走廊", "normal", "▥", "整条走廊只有 404 透出灯光，门缝下没有影子。", 1, 0)
            .clue(new Clue("c2a", "纸条", "邻居提醒", "「404 的门自己开缝时，别往里瞧，转身就走。」", 0)));
        apartment.scene(new Scene("s3", "404 门口", "danger", "▦", "门开了一条缝，灯光从里面铺出来，却没有光源。", 2, 0)
            .clue(new Clue("c3a", "纸条", "门垫下的纸条", "「灯灭了就闭眼数到二十，千万别睁眼摸黑。」", 1))
            .clue(new Clue("c3b", "痕迹", "门内的脚印", "脚印从屋里延伸出来，却没有踩过门缝的灯线。", -1)));
        apartment.scene(new Scene("s4", "电工房", "normal", "▧", "电闸上贴着三次停电的日期，每次都写着同一个名字。", 0, 1)
            .clue(new Clue("c4a", "纸条", "检修记录", "「404 的灯灭过三次，每次睁眼的人都没再下楼。」", 1)));
        apartment.scene(new Scene("s5", "储物间", "relic", "▨", "一块厚重遮光布压在纸箱下，摸上去是冷的。", 1, 1)
            .clue(new Clue("c5a", "物件", "布角刺绣", "「遮住光，它便看不见你。」", -1)));
        apartment.scene(new Scene("s6", "楼梯口", "exit", "▩", "楼梯间的灯是声控的，跺脚才亮，这里通向一楼。", 2, 1));
        apartment.rules(
            "404 的门若自己开了一条缝，不要往里看，直接离开。",
            "屋里的灯一旦熄灭，立刻闭眼数到二十，等灯亮再睁眼。",
            "听见屋内有人喊你的名字，不要应答，那不是住户。"
        );
        apartment.relic("遮光布", "遮蔽诡异的视线感应", "影", "盖住自己的同时也盖住了出口的方向。", "🪟");
        apartment.trade("隔壁的租客", "「借我你的影子，404 的灯就替你亮着。」");
        ALL.put(apartment.key, apartment);

        // ⑨ 深夜电台 · 点歌人
        Domain radio = new Domain("radio", "点歌人",
            "深夜电台总会接到一个没有号码的来电，点播的歌，是唱给活人的。");
        radio.scene(new Scene("s1", "电台门口", "entrance", "▤", "门牌掉漆，值班表上只有你一个人的名字。", 0, 0)
            .clue(new Clue("c1a", "纸条", "台长手谕", "「深夜来电问你点什么歌，一律挂断，别答。」", 1)));
        radio.scene(new Scene("s2", "导播间", "normal", "▥", "指示灯一闪一闪，录音机的磁带自己转了起来。", 1, 0)
            .clue(new Clue("c2a", "纸条", "导播便签", "「主持人念到你的名字，马上关掉收音机。」", 0)));
        radio.scene(new Scene("s3", "直播室", "danger", "▦", "麦克风前摆着一杯冒热气的水，座椅还是温的。", 2, 0)
            .clue(new Clue("c3a", "纸条", "麦克风旁的字条", "「听见自己的声音从喇叭里传出来，捂耳朵走出房间。」", 2))
            .clue(new Clue("c3b", "录音", "磁带底噪", "底噪里有一个和你一模一样的呼吸节奏。", -1)));
        radio.scene(new Scene("s4", "资料库", "normal", "▧", "一整墙录音带，标签上全是听众的名字。", 0, 1)
            .clue(new Clue("c4a", "纸条", "旧录音带标签", "「被点名的听众，再也没有来过第二次。」", 0)));
        radio.scene(new Scene("s5", "设备间", "relic", "▨", "一只断频器，接通后所有波段只剩白噪音。", 1, 1)
            .clue(new Clue("c5a", "物件", "设备铭牌", "「切断频率，也切断求救。」", -1)));
        radio.scene(new Scene("s6", "后门", "exit", "▩", "后门通向夜里的街道，收音机的声音越来越远。", 2, 1));
        radio.rules(
            "电台里点歌人报出你的名字时，立刻关掉收音机。",
            "若主持人问你点什么歌，不要回答，挂断电话。",
            "听到自己过去的声音从电台里传出，捂住耳朵离开房间。"
        );
        radio.relic("断频器", "切断诡异的声波感应", "雾", "使用后无法接收任何外界讯号。", "📻");
        radio.trade("深夜主持人", "「点一首歌，我帮你把名字从名单上划掉。」");
        ALL.put(radio.key, radio);

        // ⑩ 殡仪馆 · 第七具
        Domain morgue = new Domain("morgue", "守夜人",
            "殡仪馆的冷藏柜有七个，第六格永远空着，第七具却每晚自己回来。");
        morgue.scene(new Scene("s1", "殡仪馆大门", "entrance", "▤", "大厅灯只开了一半，花圈上的挽联没有名字。", 0, 0)
            .clue(new Clue("c1a", "纸条", "值班须知", "「第六格冷藏柜严禁开启，无论里面有什么响动。」", 0)));
        morgue.scene(new Scene("s2", "告别厅", "normal", "▥", "灵台空着，播放机循环放着一段没有唱词的哀乐。", 1, 0)
            .clue(new Clue("c2a", "纸条", "清洁工留言", "「柜子里敲得很急也别答，走过去就行。」", 1)));
        morgue.scene(new Scene("s3", "冷藏间", "danger", "▦", "冷气凝成白雾，第六格柜门的把手在轻轻震动。", 2, 0)
            .clue(new Clue("c3a", "纸条", "柜门贴纸", "「多出来的那一具，别看脸，转身报告。」", 2))
            .clue(new Clue("c3b", "痕迹", "地面水痕", "一具遗体该有的位置，水痕却从柜脚延伸向门口。", -1)));
        morgue.scene(new Scene("s4", "值班室", "normal", "▧", "交接簿上每天都是六具，末尾一页被撕掉了。", 0, 1)
            .clue(new Clue("c4a", "纸条", "交接记录", "「多的那一具不算活人，也进不了册子。」", 2)));
        morgue.scene(new Scene("s5", "器材室", "relic", "▨", "一方冷玉镇纸压着封条，触手刺骨。", 1, 1)
            .clue(new Clue("c5a", "物件", "封条背面", "「压住它，它就不会自己走出来。」", -1)));
        morgue.scene(new Scene("s6", "侧门", "exit", "▩", "侧门外是停尸房的后巷，夜风带着消毒水味。", 2, 1));
        morgue.rules(
            "不要打开第六格冷藏柜，里面本不该有东西。",
            "听见冷藏柜里有敲击声，不要回应，也不要停下脚步。",
            "若看见多出来的第七具遗体，不要看它的脸，离开并报告。"
        );
        morgue.relic("冷玉镇纸", "镇住低阶诡异的形体", "血", "握久了手指会失去知觉。", "🧊");
        morgue.trade("守夜人", "「替我数一晚上，第七具就不算你的。」");
        ALL.put(morgue.key, morgue);

        // 通用兜底
        Domain generic = new Domain("generic", "无名诡异", "空气里弥漫着说不出的寒意。这里的规则尚未被记录。");
        generic.scene(new Scene("s1", "入口", "entrance", "▤", "你踏入了这个地方。", 0, 0)
            .clue(new Clue("c1a", "纸条", "残缺笔记", "「它数到三，你就走不掉了，快离开。」", 0)));
        generic.scene(new Scene("s2", "深处", "danger", "▥", "越往里，声音越不像自己的。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "墙上抓痕", "「别应答，任何回答都算你同意。」", 1)));
        generic.scene(new Scene("s3", "侧室", "normal", "▦", "一处可以喘息的角落。", 2, 0)
            .clue(new Clue("c3a", "录音", "最后录音", "「别看它的眼睛，看一眼就归它了。」", 2)));
        generic.scene(new Scene("s4", "封存处", "relic", "▨", "一件被遗弃的诡物。", 0, 1));
        generic.scene(new Scene("s5", "出口", "exit", "▩", "离开的方向。", 1, 1));
        generic.rules(
            "在它数到三之前离开。",
            "不要回应任何呼唤。",
            "不要直视它的眼睛。"
        );
        generic.relic("无名烛台", "在黑暗中提供微光", "火", "火焰会记住使用者的体温。", "🕯️");
        generic.trade("低语", "「交易吗？代价是你会忘记的一件事。」");
        ALL.put(generic.key, generic);
    }

    /** 按委托标题/地点/简报推断使用哪套鬼域模板（越具体的关键词越靠前）。 */
    public static String keyForCommission(GxCommission c) {
        String s = (c.getTitle() == null ? "" : c.getTitle()) + " " +
                   (c.getLocation() == null ? "" : c.getLocation()) + " " +
                   (c.getBriefing() == null ? "" : c.getBriefing());
        if (s.contains("404") || s.contains("长明") || s.contains("不灭")) return "apartment";
        if (s.contains("地铁") || s.contains("13号线") || s.contains("空车")) return "subway";
        if (s.contains("电台") || s.contains("点歌") || s.contains("频率")) return "radio";
        if (s.contains("停尸") || s.contains("殡仪") || s.contains("冷藏") || s.contains("第七具")) return "morgue";
        if (s.contains("走廊") || s.contains("门牌") || s.contains("多出的门")) return "corridor";
        if (s.contains("写字楼") || s.contains("金融") || s.contains("打字")) return "office";
        if (s.contains("电梯") || s.contains("公寓") || s.contains("负一层")) return "lift";
        if (s.contains("站台") || s.contains("红衣") || s.contains("火车")) return "station";
        if (s.contains("教室") || s.contains("中学") || s.contains("回声")) return "school";
        if (s.contains("枯井") || s.contains("古井") || s.contains("荒村")) return "well";
        return "generic";
    }

    public static Domain get(String key) {
        Domain d = ALL.get(key);
        return d == null ? ALL.get("generic") : d;
    }

    public static boolean adjacent(Scene a, Scene b) {
        return Math.abs(a.x - b.x) + Math.abs(a.y - b.y) == 1;
    }
}
