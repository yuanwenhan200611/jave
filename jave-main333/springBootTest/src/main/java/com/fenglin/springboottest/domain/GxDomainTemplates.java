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

        // 敲门鬼 · 专属副本
        Domain knocker = new Domain("knocker", "敲门鬼",
            "走廊尽头传来不紧不慢的敲门声，一下，两下……每一声都敲在某个房间的门上，而那些房间，本不该有人。");
        knocker.scene(new Scene("s1", "校门门厅", "entrance", "▤", "教学楼铁门锁着，门缝里塞满皱巴巴的请假条。", 0, 0)
            .clue(new Clue("c1a", "纸条", "门卫留言", "「听见敲门声，别数第几下，数了它就记住你了。」", 0)));
        knocker.scene(new Scene("s2", "一层走廊", "normal", "▥", "长廊两侧的教室门都关着，敲门声从最深一间传出。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "门把手水痕", "一串湿手印从门把手延伸向走廊，没有回程。", -1)));
        knocker.scene(new Scene("s3", "三层教室", "danger", "▦", "整层楼的门同时被敲响，玻璃上映出一张没有五官的脸。", 2, 0)
            .clue(new Clue("c3a", "纸条", "课桌刻字", "「敲到第三下之前离开这层楼，晚一步就永远留下。」", 1))
            .clue(new Clue("c3b", "录音", "手机残录", "「它敲的不是门，是你的骨头。别答『谁』。」", 0)));
        knocker.scene(new Scene("s4", "广播室", "normal", "▧", "广播设备自动运转，扬声器里反复播放空教室的朗读。", 0, 1)
            .clue(new Clue("c4a", "纸条", "值班日志", "「越是安静的教室，敲门声越近。别躲进没声音的地方。」", 2)));
        knocker.scene(new Scene("s5", "器材室", "relic", "▨", "旧器材室里立着一面蒙尘的落地镜，镜面敲一下就泛起涟漪。", 1, 1)
            .clue(new Clue("c5a", "物件", "镜框刻字", "「以镜还声，让它在镜中敲，别让它敲你。」", -1)));
        knocker.scene(new Scene("s6", "楼梯出口", "exit", "▩", "通往楼外的台阶就在眼前，敲门声在身后越来越密。", 2, 1));
        knocker.rules(
            "听见敲门声，绝不出声应答，尤其不要问「谁」。",
            "敲门声数到第三下之前，必须离开所在楼层。",
            "不要躲进绝对安静的房间，那里是它锁定你的地方。"
        );
        knocker.relic("回声镜", "把敲门声引入镜中，短暂转移它的锁定", "影", "每转移一次，镜中会多出一个敲门的你。", "🪞");
        knocker.trade("门后的东西", "「替我敲最后一扇门，我就放你走。」");
        ALL.put(knocker.key, knocker);

        // 鬼眼 · 专属副本
        Domain guiyan = new Domain("guiyan", "鬼眼",
            "弘法寺地下的石阶没有尽头，越往下，越觉得有一只眼睛贴在后颈上，你不敢回头。");
        guiyan.scene(new Scene("s1", "地宫入口", "entrance", "▤", "寺庙地宫入口封着一道石门，门缝里渗出冰冷的水汽。", 0, 0)
            .clue(new Clue("c1a", "纸条", "香客留言", "「闭上眼走，别去看那些壁画上的眼睛。」", 0)));
        guiyan.scene(new Scene("s2", "第一层回廊", "normal", "▥", "四壁绘满睁开的眼睛，无论你站到哪里，它们都盯着你。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "地面水迹", "水迹上浮着一层细密的眼睫，像被无数眼睛眨落。", -1)));
        guiyan.scene(new Scene("s3", "第三层甬道", "danger", "▦", "黑暗里悬着一只巨大的眼球，缓缓转向你，被它看住的瞬间四肢发僵。", 2, 0)
            .clue(new Clue("c3a", "纸条", "石壁刻字", "「被它盯住时，数自己的呼吸，数十次它才会移开。」", 1))
            .clue(new Clue("c3b", "录音", "残存录音", "「十层鬼域，每上一层，它看得就更真一分。别爬到第十层。」", 2)));
        guiyan.scene(new Scene("s4", "第七层经室", "normal", "▧", "满室经卷无风自动，翻到的页上全是同一只眼睛。", 0, 1)
            .clue(new Clue("c4a", "纸条", "经卷夹页", "「幻觉里你看见的门是真的，走出去就会上到更高一层。」", 2)));
        guiyan.scene(new Scene("s5", "第九层石窟", "relic", "▨", "石窟深处供着一枚玉石雕成的眼球，触手温热，像活物。", 1, 1)
            .clue(new Clue("c5a", "物件", "石座铭文", "「以眼还眼，借它的视线看一眼第十层。」", -1)));
        guiyan.scene(new Scene("s6", "下行暗道", "exit", "▩", "一条向下的暗道通向地宫外，鬼眼在身后缓缓阖上。", 2, 1));
        guiyan.rules(
            "不要与壁画、经卷上的任何眼睛对视。",
            "被鬼眼盯住、身体冻结时，默数十次呼吸，它自会移开。",
            "永远不要登上第十层鬼域，你在那里看到的都是幻觉。"
        );
        guiyan.relic("玉眼球", "短暂看穿鬼域幻觉，识破真假", "幻", "使用后你会分不清哪只眼睛是自己的。", "👁️");
        guiyan.trade("第十层的自己", "「往下看一眼，我替你记住第十层的样子。」");
        ALL.put(guiyan.key, guiyan);

        // 无头鬼影 · 专属副本
        Domain wutou = new Domain("wutou", "无头鬼影",
            "商场的镜子、地板、玻璃幕墙里，倒影都比真人慢半拍。有一道影子没有头，它正贴着你的影子游过来。");
        wutou.scene(new Scene("s1", "商场中庭", "entrance", "▤", "中庭攒动的人群忽然静止，所有人的影子都朝一个方向倾斜。", 0, 0)
            .clue(new Clue("c1a", "纸条", "保洁留言", "「别踩自己的影子，也别让别人踩到。」", 0)));
        wutou.scene(new Scene("s2", "金铺走廊", "normal", "▥", "光洁地砖映出倒影，其中一道影子没有头，缓缓爬行。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "地板抓痕", "抓痕从一道影子延伸向另一道，像在互相吞噬。", -1)));
        wutou.scene(new Scene("s3", "地下影廊", "danger", "▦", "这一层没有灯，你的影子却越来越浓，浓得几乎要立起来。", 2, 0)
            .clue(new Clue("c3a", "纸条", "墙上涂字", "「影子爬到你身上时，把灯打开，光能把它钉住。」", 1))
            .clue(new Clue("c3b", "录音", "手机残录", "「它吞掉的每一只鬼都成了它的一部分。别让它碰到你的影子。」", 2)));
        wutou.scene(new Scene("s4", "影城放映厅", "normal", "▧", "银幕上放着无声电影，观众的影子却比人多出一排。", 0, 1)
            .clue(new Clue("c4a", "纸条", "座位纸条", "「关灯的地方归它，开灯的地方归你。别搞反。」", 1)));
        wutou.scene(new Scene("s5", "库房", "relic", "▨", "库房角落立着一盏强光探照灯，灯罩上刻着符。", 1, 1)
            .clue(new Clue("c5a", "物件", "灯座刻字", "「以光定影，影不能动，你才能动。」", -1)));
        wutou.scene(new Scene("s6", "消防出口", "exit", "▩", "推开门是街道，阳光刺眼，影子终于老老实实贴在脚下。", 2, 1));
        wutou.rules(
            "不要让任何人的影子与你的影子完全重合。",
            "影子开始独立于身体行动时，立刻打开光源把它钉住。",
            "绝不在全黑环境中停留，那里是它吞噬灵异的领域。"
        );
        wutou.relic("镇影灯", "强光定住脱离的影子，短暂压制无头鬼影", "光", "灯光照到的地方，你也会失去自己的影子。", "🔦");
        wutou.trade("无头的顾客", "「借你的影子一用，我告诉你它吞了几只鬼。」");
        ALL.put(wutou.key, wutou);

        // 鬼差 · 专属副本
        Domain guichai = new Domain("guichai", "鬼差",
            "黄岗村的灵堂昼夜不熄，棺椁里躺着的不是死人。进村的人没有一个走出去，都成了村里的「居民」。");
        guichai.scene(new Scene("s1", "村口牌坊", "entrance", "▤", "村口挂着两串白灯笼，进了牌坊，身后的路就消失了。", 0, 0)
            .clue(new Clue("c1a", "纸条", "村口石碑", "「一个人进村的人，会得到最多的『关照』。」", 0)));
        guichai.scene(new Scene("s2", "主街", "normal", "▥", "街上空无一人，家家户户都摆着灵堂，白幡无风自动。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "地面纸灰", "一整夜的纸灰，脚印却只有进没有出。", -1)));
        guichai.scene(new Scene("s3", "村中灵堂", "danger", "▦", "最大的灵堂里，棺椁自己开合，一只戴着官帽的影子从里面坐起。", 2, 0)
            .clue(new Clue("c3a", "纸条", "灵堂对联", "「它吞的碎片越多，压别的鬼就越狠。别让它数清你身上有几只鬼。」", 1))
            .clue(new Clue("c3b", "录音", "村口广播", "「落单者先被找上。凑够三个人，它就得排着队来。」", 0)));
        guichai.scene(new Scene("s4", "祠堂", "normal", "▧", "祠堂供桌上摆着全村的名册，你的名字已经写在最新一行。", 0, 1)
            .clue(new Clue("c4a", "纸条", "名册夹页", "「把名字从册上划掉，它就一时找不到你。」", 2)));
        guichai.scene(new Scene("s5", "后山义庄", "relic", "▨", "义庄里供着一杆褪色的勾魂幡，幡面冰凉，无风自展。", 1, 1)
            .clue(new Clue("c5a", "物件", "幡杆刻字", "「持幡者，可与它暂作同僚。」", -1)));
        guichai.scene(new Scene("s6", "出村小路", "exit", "▩", "一条小路通向村外的水田，雾里隐约能看见公路。", 2, 1));
        guichai.rules(
            "绝不要单独在村中行动，落单者会被鬼差优先找上。",
            "面对鬼差时，不要让它在心里数清你驾驭了几只厉鬼。",
            "若发现祠堂名册上有自己的名字，立刻划掉，否则它会循名追来。"
        );
        guichai.relic("勾魂幡", "假扮鬼差差役，短暂免于被锁定", "幽", "持幡越久，你越接近一名真正的鬼差。", "🚩");
        guichai.trade("戴官帽的鬼差", "「帮我数完这条街的人，我放你出村。」");
        ALL.put(guichai.key, guichai);

        // 鬼邮局 · 专属副本
        Domain youju = new Domain("youju", "鬼邮局",
            "旧民国邮局的钟停在六点。信使抱着一摞没有收件人的信，在柜台后等你——这里的东西，都要用任务来换。");
        youju.scene(new Scene("s1", "邮局门口", "entrance", "▤", "门楣上的老钟停在六点整，玻璃门内空无一人。", 0, 0)
            .clue(new Clue("c1a", "纸条", "门柱告示", "「六点熄灯，熄灯之后，所有规矩都换了。」", 0)));
        youju.scene(new Scene("s2", "营业大厅", "normal", "▥", "柜台上摊着许多信，信封上的地址会自己变化。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "蜡封碎屑", "每封信的火漆都盖着不同的地名，有的已经不存在了。", -1)));
        youju.scene(new Scene("s3", "分拣室", "danger", "▦", "信使们低头分信，其中一位缓缓抬头，露出没有眼睛的脸。", 2, 0)
            .clue(new Clue("c3a", "纸条", "分拣台便签", "「寄信要写清地址，写错地址，信就送到你身上。」", 1))
            .clue(new Clue("c3b", "录音", "柜台录音", "「这里只认信，不认人。你要线索，先替它送一封信。」", 2)));
        youju.scene(new Scene("s4", "档案库房", "normal", "▧", "成排的信架通往黑暗，每一格都贴着一张契约。", 0, 1)
            .clue(new Clue("c4a", "纸条", "契约残页", "「代价越大，信里的东西越真。天下没有白来的线索。」", 2)));
        youju.scene(new Scene("s5", "局长室", "relic", "▨", "局长桌上摊着一支蘸满黑墨的钢笔，墨里像有东西在游。", 1, 1)
            .clue(new Clue("c5a", "物件", "钢笔铭牌", "「用它写的信，收件人必须应约。」", -1)));
        youju.scene(new Scene("s6", "后门", "exit", "▩", "后门外是一条没有信箱的老街，钟声在身后敲了一下。", 2, 1));
        youju.rules(
            "六点熄灯之后，立刻停止交易并离开柜台区域。",
            "写信、寄信务必写清地址，错误的地址会把信送到你自己身上。",
            "想换取线索，必须先完成邮局派发的送信任务，代价与价值对等。"
        );
        youju.relic("黑墨钢笔", "写一封必定送达的契约信，交换线索", "契", "每封信都会让一个你认识的人忘记你。", "🖋️");
        youju.trade("无脸信使", "「替我送最后一封信，我给你想要的线索。」");
        ALL.put(youju.key, youju);

        // 鬼画 · 专属副本
        Domain guihua = new Domain("guihua", "鬼画",
            "桃源古宅的正厅挂着一幅未干的水墨画，画里的庭院和你站的地方一模一样——只是画里多了几个人。");
        guihua.scene(new Scene("s1", "古宅大门", "entrance", "▤", "朱漆大门虚掩，院里静得连虫鸣都没有。", 0, 0)
            .clue(new Clue("c1a", "纸条", "门房留言", "「别盯着画看太久，看久了，你就进画里了。」", 0)));
        guihua.scene(new Scene("s2", "正厅", "normal", "▥", "画中庭院青石铺地，几名傀儡模样的人在廊下缓步。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "画框水痕", "画框边缘渗出水珠，像画里的世界正在往外漫。", -1)));
        guihua.scene(new Scene("s3", "画前", "danger", "▦", "你伸手触到画纸，指尖一凉，整个人被吸进了画里的庭院。", 2, 0)
            .clue(new Clue("c3a", "纸条", "画角题字", "「画里的时间比外面快，待够一炷香，外面就过了一整天。」", 1))
            .clue(new Clue("c3b", "录音", "画外残声", "「画会把你做成傀儡，别让画里的『你』走到你面前。」", 2)));
        guihua.scene(new Scene("s4", "画中回廊", "normal", "▧", "回廊尽头的房间里，摆着一张你熟悉的脸。", 0, 1)
            .clue(new Clue("c4a", "纸条", "桌案字迹", "「毁掉画里的自己，你才能出去，但代价是忘掉一段记忆。」", 2)));
        guihua.scene(new Scene("s5", "画中书斋", "relic", "▨", "书斋里搁着一支画笔，笔尖沾着会流动的墨。", 1, 1)
            .clue(new Clue("c5a", "物件", "笔杆刻字", "「以笔画画，可改画中事，亦可改画外人。」", -1)));
        guihua.scene(new Scene("s6", "画外正厅", "exit", "▩", "跌出画外，画卷上的庭院重新空无一人。", 2, 1));
        guihua.rules(
            "不要长时间凝视画作，视线接触越久，越容易被拉入画中。",
            "一旦入画，务必在一炷香内找到出口，画中时间远比外界飞快。",
            "切勿让画中的「你」与自己碰面，否则你会被取代成傀儡。"
        );
        guihua.relic("流墨画笔", "修改画中事物，间接改写现实的一小部分", "幻", "每改一笔，画里就多出一个你，少一个真实的你。", "🖌️");
        guihua.trade("画中的旧识", "「进来陪我坐坐，我替你在画外留个位置。」");
        ALL.put(guihua.key, guihua);

        // 鬼湖 · 专属副本
        Domain guihu = new Domain("guihu", "鬼湖",
            "黑水湖平静得像一面死镜，湖底沉着一口棺椁。岸上的人越来越多，却没有人记得自己是怎么走到水边的。");
        guihu.scene(new Scene("s1", "湖岸入口", "entrance", "▤", "湖面不反射天光，只映出你的后脑。", 0, 0)
            .clue(new Clue("c1a", "纸条", "岸边木牌", "「别看水里自己的倒影，那不是你。」", 0)));
        guihu.scene(new Scene("s2", "环湖小径", "normal", "▥", "小径湿滑，脚印一路通向水里，没有回头的痕迹。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "岸边鞋印", "一排鞋印整齐地停在湖边，人却不见了。", -1)));
        guihu.scene(new Scene("s3", "浅滩", "danger", "▦", "湖水没过脚踝，一股力量温柔地往下拽，水底棺椁若隐若现。", 2, 0)
            .clue(new Clue("c3a", "纸条", "浮木刻字", "「水会封存灵异，也会封存你。水位过膝就往回走。」", 1))
            .clue(new Clue("c3b", "录音", "落水者遗言", "「它拽你的时候别挣扎，越挣扎沉得越快……屏住呼吸数到二十。」", 2)));
        guihu.scene(new Scene("s4", "湖心亭", "normal", "▧", "亭子漂在水上，亭里的棋盘摆着残局，对手的座位是湿的。", 0, 1)
            .clue(new Clue("c4a", "纸条", "棋盘边字", "「湖水隔离一切灵异，在这亭里，你身上的鬼暂时安静。」", 1)));
        guihu.scene(new Scene("s5", "湖神龛", "relic", "▨", "岸边小龛里供着一枚防水的骨笛，吹响时湖面会平静。", 1, 1)
            .clue(new Clue("c5a", "物件", "龛底刻字", "「以笛镇水，水下的东西会睡一会儿。」", -1)));
        guihu.scene(new Scene("s6", "离湖山路", "exit", "▩", "一条上山的路，湖水在身后重新归于死寂。", 2, 1));
        guihu.rules(
            "绝不凝视湖水中的倒影，水里的「你」不属于你。",
            "涉水时水位一旦没过膝盖，立即折返，越深越难脱身。",
            "被湖水拖拽时不要挣扎，屏息数到二十，力量会暂时松开。"
        );
        guihu.relic("镇水骨笛", "短暂封存周围灵异，压住湖水的拖拽", "雾", "每吹一次，你会带走一段不属于你的记忆。", "🦴");
        guihu.trade("湖底的棺中人", "「替我上一炷香，我告诉你湖底埋着什么。」");
        ALL.put(guihu.key, guihu);

        // 饿死鬼 · 专属副本
        Domain esi = new Domain("esi", "饿死鬼",
            "大昌市被黑色阴霾吞没，细碎的咀嚼声从四面八方传来。它记住了你的脚步声，正在黑暗里朝你靠近。");
        esi.scene(new Scene("s1", "阴霾边界", "entrance", "▤", "天空是污浊的黑，街灯勉强亮着，却照不远。", 0, 0)
            .clue(new Clue("c1a", "纸条", "避难留言", "「它靠声音找人。能不出声，就别出声。」", 0)));
        esi.scene(new Scene("s2", "空街", "normal", "▥", "街道空旷，店铺里堆着吃了一半的食物，人却不见了。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "满地牙印", "桌椅、门框、墙上，全是密密麻麻的牙印。", -1)));
        esi.scene(new Scene("s3", "阴霾深处", "danger", "▦", "黑暗里传来咀嚼声，你每走一步，那声音就近一分，像在数你的脚步。", 2, 0)
            .clue(new Clue("c3a", "纸条", "广播残句", "「它记住声音就会追杀你。捂住嘴，用写字代替说话。」", 0))
            .clue(new Clue("c3b", "录音", "幸存者遗言", "「它成型后能吞掉别的灵异，罩住整座城。别让它吃够。」", 2)));
        esi.scene(new Scene("s4", "地下车库", "normal", "▧", "车库里回声很大，一点点脚步都会放大成许多人的声音。", 0, 1)
            .clue(new Clue("c4a", "纸条", "立柱涂鸦", "「回声会骗它，多造几个声音，它就找不到真的你。」", 1)));
        esi.scene(new Scene("s5", "医院废墟", "relic", "▨", "废墟药房里剩下一卷消音绷带，缠上喉咙，声音就传不远。", 1, 1)
            .clue(new Clue("c5a", "物件", "绷带标签", "「勒住声音，也勒住呼吸。别缠太久。」", -1)));
        esi.scene(new Scene("s6", "出城关卡", "exit", "▩", "一道关卡通向城外，阴霾在身后翻涌。", 2, 1));
        esi.rules(
            "尽量保持安静，它被声音标记后会沿声追杀。",
            "进入回声强的区域时，制造多个假声混淆它的判断。",
            "绝不能让它吞噬足够的灵异完全成型，否则整座城都会被笼罩。"
        );
        esi.relic("消音绷带", "缠住喉咙，短暂消除脚步与话语声", "雾", "缠得越久，你越接近失声，也越接近它。", "🧣");
        esi.trade("阴霾中的食客", "「借我一段声音，我让你安静地走出这座城。」");
        ALL.put(esi.key, esi);

        // 鬼公交 · 专属副本
        Domain guijiao = new Domain("guijiao", "鬼公交",
            "一辆没有站牌的公交停在路边，车门开着，里面坐满低头的人。它穿梭在现实与鬼域之间，上车就得守车上的规矩。");
        guijiao.scene(new Scene("s1", "路边站台", "entrance", "▤", "深夜路边立着一块空白站牌，公交的车灯照得人睁不开眼。", 0, 0)
            .clue(new Clue("c1a", "纸条", "站牌背面", "「上车容易下车难。先看清楚车里坐着的是不是人。」", 0)));
        guijiao.scene(new Scene("s2", "车厢前部", "normal", "▥", "乘客都低着头，票价箱里堆着冥币，投币口却亮着。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "座位划痕", "每个座位都被指甲划满道道，像在数第几站。", -1)));
        guijiao.scene(new Scene("s3", "车厢中部", "danger", "▦", "车门缓缓合上，广播报出一串不存在的站名，有人开始报站。", 2, 0)
            .clue(new Clue("c3a", "纸条", "车窗水雾", "「它问你到哪一站，你就说哪一站，答错就永远坐下去。」", 1))
            .clue(new Clue("c3b", "录音", "车内广播", "「别在车上睡着，也别看窗外——窗外没有路。」", 2)));
        guijiao.scene(new Scene("s4", "车厢后部", "normal", "▧", "后排坐着一位捧着手机的乘客，屏幕的光照着他没有表情的脸。", 0, 1)
            .clue(new Clue("c4a", "纸条", "座椅贴纸", "「它每过一站就少一个人。数着点，别成为少的那个。」", 1)));
        guijiao.scene(new Scene("s5", "司机台", "relic", "▨", "司机位空着，方向盘旁挂着一枚旧车票，票面冰凉。", 1, 1)
            .clue(new Clue("c5a", "物件", "车票背面", "「持此票可提前下一站，代价是记住一站不该记的站名。」", -1)));
        guijiao.scene(new Scene("s6", "下车门", "exit", "▩", "车门终于开启，外面是一条陌生的街，天快亮了。", 2, 1));
        guijiao.rules(
            "上车前先看清车内乘客，若都不像活人，宁可不上。",
            "车上有人问你到哪一站，必须报出站名，答不上就会被留下。",
            "绝不在车上睡着，也绝不看向车窗外，窗外不是现实。"
        );
        guijiao.relic("旧车票", "凭票在鬼公交上提前下车，逃离一次鬼域", "时", "每用一次，你会永远记住一个不该存在的站名。", "🎫");
        guijiao.trade("查票员", "「补一张票，我告诉你这趟车开往哪一站。」");
        ALL.put(guijiao.key, guijiao);

        // 半面尸 · 专属副本
        Domain banmian = new Domain("banmian", "半面尸",
            "陈家庄的半面尸只露出半张脸，被它照过面的人，能力被削去一半，驾驭的厉鬼也成了撑不住真身的虚假幻象。");
        banmian.scene(new Scene("s1", "村口", "entrance", "▤", "陈家庄静得反常，家家户户的门都只开半扇。", 0, 0)
            .clue(new Clue("c1a", "纸条", "村口留言", "「别和它照全脸。看见半张脸，就立刻转头。」", 0)));
        banmian.scene(new Scene("s2", "村中巷道", "normal", "▥", "巷道墙上贴满残缺的黑白照片，每张脸都被削去一半。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "地面拖痕", "一道拖痕延伸进祠堂，痕迹只有半边。", -1)));
        banmian.scene(new Scene("s3", "祠堂前", "danger", "▦", "半面尸从阴影里探出半张脸，你看向它的瞬间，体内的厉鬼忽然变得虚幻。", 2, 0)
            .clue(new Clue("c3a", "纸条", "祠堂木牌", "「被它照面，能力减半，驾驭的鬼只剩外形。别硬拼，退。」", 1))
            .clue(new Clue("c3b", "录音", "前人笔记", "「诡异无法消灭，它只遵循自己的规则。找它的规则，别跟它讲道理。」", 2)));
        banmian.scene(new Scene("s4", "老宅厢房", "normal", "▧", "厢房里供着半面镜子，镜中人只有半张脸。", 0, 1)
            .clue(new Clue("c4a", "纸条", "镜台字迹", "「它只削一半。另一半，藏在你不敢看的地方。」", 2)));
        banmian.scene(new Scene("s5", "后院水井", "relic", "▨", "井沿搁着半块玉佩，另一半不知去向，握在手里发凉。", 1, 1)
            .clue(new Clue("c5a", "物件", "玉佩刻字", "「以半补半，可暂时拼回被削去的一半。」", -1)));
        banmian.scene(new Scene("s6", "出村山道", "exit", "▩", "一条山道通向村外，回头望时，半张脸正停在村口。", 2, 1));
        banmian.rules(
            "绝不与半面尸照全脸，一旦对视，立刻转头避开。",
            "被它照面后能力会减半、驾驭的厉鬼化为空壳，此时应立即撤离而非硬拼。",
            "诡异无法被消灭，它只遵循自身规则；找到规则，远胜于正面抗衡。"
        );
        banmian.relic("半块玉佩", "暂时拼回被半面尸削去的一半能力", "血", "拼回的只是暂时的，一旦松手，一半会永久失去。", "🔮");
        banmian.trade("半张脸的旧人", "「借我看你另外半张脸，我告诉你它的规则。」");
        ALL.put(banmian.key, banmian);
        // ============================================================
        //  —— 2026-12-22 原著/同人事件（16 个新副本）——
        //  依据《神秘复苏》原著及同人设定：可探索鬼域 8 个（低中危可契约收服）、
        //  委托页事件 8 个（调查收容类，不关联 gx_realm，不进探索页）。
        // ============================================================

        // ⑰ 西郊仓库 · 鬼绳（可探索）
        Domain guisheng = new Domain("guisheng", "鬼绳",
            "仓库深处的绳垛自己动了。一根打了死结的草绳垂在梁上，慢慢打着圈，像在等谁的脖子。");
        guisheng.scene(new Scene("s1", "仓库铁门", "entrance", "▤", "铁门半开，水泥地上拖着一道湿痕，像被浸了水的草绳一路拖过。", 0, 0)
            .clue(new Clue("c1a", "纸条", "门卫留言", "「听见绳子拖地的声音千万别抬头，贴着地往外爬。」", 0))
            .clue(new Clue("c1b", "痕迹", "地上的水痕", "水痕宽约一指，笔直拖向仓库深处，没有回头的痕迹。", -1)));
        guisheng.scene(new Scene("s2", "纱锭堆", "normal", "▥", "成排的旧纱锭落满灰，墙角盘着一卷湿漉漉的草绳。", 1, 0)
            .clue(new Clue("c2a", "纸条", "压在线轴下的便签", "「绳圈垂到头顶之前，滚出去三米远——它够不着。」", 1)));
        guisheng.scene(new Scene("s3", "横梁下", "danger", "▦", "头顶的横梁垂下一截麻绳，绳端打了个活结，正缓缓打转。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "墙上的指甲刻痕", "「它勒上来的时候别挣，屏住气装死，绳子自己会松。」", 2))
            .clue(new Clue("c3b", "录音", "旧值班录音带", "「……又是谁在梁上打了死结……」", -1)));
        guisheng.scene(new Scene("s4", "值班室", "normal", "▧", "值班簿摊在桌上，最后一页被人用力划满横线。", 0, 1)
            .clue(new Clue("c4a", "纸条", "值班簿末页", "「它套人得先把圈垂下来，趁它还没垂到头顶，滚出去。」", 1)));
        guisheng.scene(new Scene("s5", "成品间", "relic", "▨", "一只落灰的木箱里放着一截缠了金箔的麻绳，沉得不像绳子。", 1, 1)
            .clue(new Clue("c5a", "物件", "金箔上的刻字", "「黄金不受鬼力侵扰，缠金之绳可封绳。」", -1)));
        guisheng.scene(new Scene("s6", "仓库后门", "exit", "▩", "后门通向厂区外的小路，身后的拖地声渐渐远了。", 2, 1));
        guisheng.rules(
            "听到绳索拖地的声音时不要抬头，立刻向仓库外撤离。",
            "绳圈垂到头顶之前，必须滚出三米开外。",
            "被草绳勒住时不可挣扎，屏住呼吸装死，等它自己松开。"
        );
        guisheng.relic("金箔绳结", "以黄金裹住草绳，暂时封住鬼绳的索命", "血", "每用一次，颈上会多出一道浅红勒痕。", "🪢");
        guisheng.trade("梁上吊影", "「把你的影子借我挂一挂，我告诉你绳子什么时候松开。」");
        ALL.put(guisheng.key, guisheng);

        // ⑱ 航班 · 鬼手（可探索）
        Domain guishou = new Domain("guishou", "鬼手",
            "机舱灯暗了下来。过道阴影里，有什么东西正沿着座椅扶手慢慢往前摸，一双手的轮廓若隐若现。");
        guishou.scene(new Scene("s1", "登机廊桥", "entrance", "▤", "廊桥空无一人，垃圾桶里塞着几张被撕碎的登机牌。", 0, 0)
            .clue(new Clue("c1a", "纸条", "清洁工留言", "「机舱里若有人掐脖子，先低头护住喉咙，千万别仰头。」", 0)));
        guishou.scene(new Scene("s2", "客舱前部", "normal", "▥", "餐车停在过道中央，后面座位上一名乘客双手死死掐着自己的脖子。", 1, 0)
            .clue(new Clue("c2a", "纸条", "座椅背袋里的安全须知", "「听见耳边有人低低数数，立刻起身离开座位，别等它数到三。」", 1)));
        guishou.scene(new Scene("s3", "客舱中部", "danger", "▦", "灯光忽明忽暗，扶手上一只青灰色的手正沿着阴影往前摸。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "扶手上的指痕", "「鬼手只在灯暗时摸人——灯亮着的时候别和任何人换座。」", 2))
            .clue(new Clue("c3b", "录音", "黑匣子残响", "「……数到三……就掐紧了……」", -1)));
        guishou.scene(new Scene("s4", "行李架", "normal", "▧", "头顶行李架舱门半开，一只行李箱里露出一截苍白的指节。", 0, 1)
            .clue(new Clue("c4a", "纸条", "行李箱夹层字条", "「它贴着阴影走，灯亮起就不会动——站着别换座。」", 2)));
        guishou.scene(new Scene("s5", "机尾洗手间", "relic", "▨", "洗手台上放着一只铜扣，内壁刻满细密的指痕。", 1, 1)
            .clue(new Clue("c5a", "物件", "铜扣刻字", "「扣于腕上，可暂锁那只手。」", -1)));
        guishou.scene(new Scene("s6", "紧急出口", "exit", "▩", "舱门打开，夜风灌进来，身后传来椅子空响。", 2, 1));
        guishou.rules(
            "脖颈发紧时立刻低头护住喉咙。",
            "听见耳边有人低低数数，立刻起身离开座位。",
            "灯亮时不要与任何人换座——鬼手只在阴影里摸人。"
        );
        guishou.relic("封手铜扣", "扣住鬼手的手腕，暂缓它的索命", "影", "扣上后自己的手腕会留下一圈青紫指印。", "✋");
        guishou.trade("无脸乘客", "「把座位让给我，我告诉你它数到几时动手。」");
        ALL.put(guishou.key, guishou);

        // ⑲ 九栋 301 室 · 人偶娃娃（可探索）
        Domain renou = new Domain("renou", "人偶娃娃",
            "九栋 301 室的衣柜门虚掩着，一只掉了漆的人偶娃娃端坐在里面，眼珠却跟着你转。");
        renou.scene(new Scene("s1", "九栋楼下", "entrance", "▤", "楼道口贴着招租告示，301 室那一行被人用红笔圈了又圈。", 0, 0)
            .clue(new Clue("c1a", "纸条", "告示边角的字", "「别碰屋里像人的东西，那不是给小孩玩的。」", 0)));
        renou.scene(new Scene("s2", "301 门口", "normal", "▥", "301 的门虚掩着，门内传来轻微的木头碰撞声，一下，又一下。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "门框抓痕", "「衣柜锁上以后别再开——听见什么都别开。」", 1)));
        renou.scene(new Scene("s3", "客厅", "danger", "▦", "碎布片散了一地，衣柜门缝里露出一只玻璃眼珠。", 2, 0)
            .clue(new Clue("c3a", "纸条", "茶几上的日记", "「我把它锁进柜子了，可它还在里面敲。别开门，求你别开门。」", 1))
            .clue(new Clue("c3b", "录音", "儿童录音机", "「……拉大锯，扯大锯……」", -1)));
        renou.scene(new Scene("s4", "卧室衣柜前", "normal", "▧", "柜门缝里透出童谣声，门把手上缠着一缕假发。", 0, 1)
            .clue(new Clue("c4a", "纸条", "衣柜内侧字迹", "「童谣一响就得走，它是在哄你留下。」", 2)));
        renou.scene(new Scene("s5", "阳台杂物柜", "relic", "▨", "杂物柜里放着一只木钉，钉尖磨得发亮，旁边压着半张画。", 1, 1)
            .clue(new Clue("c5a", "物件", "画背面的字", "「触媒是它的辫子，离远点。」", -1)));
        renou.scene(new Scene("s6", "楼梯口", "exit", "▩", "下到楼梯转角，身后的童谣声忽然停了。", 2, 1));
        renou.rules(
            "不要触碰人偶娃娃的头发与衣物。",
            "把娃娃锁进柜子后，无论里面发出什么声音都不要再开门。",
            "听见柜里传出童谣，立刻离开房间。"
        );
        renou.relic("镇偶木钉", "钉住人偶关节，暂时封住它的视线", "梦", "每次使用，都会梦见娃娃在背后唱童谣。", "🎎");
        renou.trade("缺眼的娃娃", "「陪我玩一局，赢了我就告诉你触媒在哪。」");
        ALL.put(renou.key, renou);

        // ⑳ 民国旧宅 · 鬼镜（可探索）
        Domain guijing = new Domain("guijing", "镜中鬼",
            "地窖深处立着一面等身大镜。镜里的房间比现实多了一扇门，门后似乎站着人。");
        guijing.scene(new Scene("s1", "宅门", "entrance", "▤", "门楣旧匾掉漆，院里杂草齐腰，地窖入口在正屋后面。", 0, 0)
            .clue(new Clue("c1a", "纸条", "门房手记", "「镜中倒影若比你先动，立刻背过身去，别和它对视。」", 0)));
        guijing.scene(new Scene("s2", "正屋", "normal", "▥", "正屋墙上挂满覆着白布的相框，一块白布滑落，照片里的脸被人刮掉了。", 1, 0)
            .clue(new Clue("c2a", "纸条", "相框背面的字", "「镜中比现实多出一个人，就别再数第二遍，闭眼走开。」", 1)));
        guijing.scene(new Scene("s3", "地窖入口", "danger", "▦", "石阶往下，镜面映出微光——你还没下去，镜里却已经有人站在楼梯上。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "石壁刻痕", "「别把手贴上镜面——它会顺着掌心把你换过去。」", 2))
            .clue(new Clue("c3b", "录音", "旧留声机的残响", "「……留个影，就能回来……代价是放一只出去……」", -1)));
        guijing.scene(new Scene("s4", "收藏室", "normal", "▧", "木架上摆着许多碎裂的小镜，每一块里都有一个模糊的人影。", 0, 1)
            .clue(new Clue("c4a", "纸条", "架上便签", "「倒影先动，就转身；和它照面久了，你会分不清前后。」", 0)));
        guijing.scene(new Scene("s5", "镜台暗格", "relic", "▨", "镜台下方暗格里躺着一块磨制镜片，凑近能照出人皮下的东西。", 1, 1)
            .clue(new Clue("c5a", "物件", "镜片边缘刻字", "「照骨不照魂。」", -1)));
        guijing.scene(new Scene("s6", "后院小门", "exit", "▩", "后院的月洞门通向外巷，镜中的那扇门没有跟出来。", 2, 1));
        guijing.rules(
            "镜中的倒影比你先动时，立刻背过身去。",
            "镜中的人数与现实不一致时，不可再看第二眼。",
            "绝不可把手贴到镜面上。"
        );
        guijing.relic("照骨镜片", "照出伪装成人的诡异真身", "梦", "每照一次，镜中会多出一个自己的倒影。", "🪞");
        guijing.trade("镜中的住户", "「放我出去，我就告诉你从镜里换回一个人的法子。」");
        ALL.put(guijing.key, guijing);

        // ㉑ 大京市酒店 · 报纸鬼（可探索）
        Domain baozhi = new Domain("baozhi", "报纸鬼",
            "档案室的铁柜半夜传来翻页声。一份旧报纸摊开在桌上，铅字正一粒粒自己挪动。");
        baozhi.scene(new Scene("s1", "酒店后门", "entrance", "▤", "员工通道的灯一闪一闪，楼梯间墙上贴着楼层索引，八层写着档案室。", 0, 0)
            .clue(new Clue("c1a", "纸条", "保安留言", "「别读报纸上的寻人启事，读满三行就会忘了自己叫啥。」", 0)));
        baozhi.scene(new Scene("s2", "八层过道", "normal", "▥", "墙皮剥落，地上散落着几份发黄的旧报纸，日期全是同一天。", 1, 0)
            .clue(new Clue("c2a", "纸条", "夹在门缝的便签", "「千万别在报纸空白处签名——名字一上去，脸就不是你的了。」", 1)));
        baozhi.scene(new Scene("s3", "档案室", "danger", "▦", "铁皮档案柜自己弹开，一份染血的旧报纸摊在桌面，版面上的人脸正缓慢重排。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "报头手写批注", "「报纸自己翻页的时候，把版面扣下去就走。」", 2))
            .clue(new Clue("c3b", "录音", "值夜录音", "「……它在找一张脸……别让它看见你的……」", -1)));
        baozhi.scene(new Scene("s4", "打字间", "normal", "▧", "老式打字机上的纸打了一半，只剩一行反复出现的字：姓名、年龄、籍贯……", 0, 1)
            .clue(new Clue("c4a", "物件", "未打完的稿纸", "「姓名栏是空的，它在等人自己写上。」", 1)));
        baozhi.scene(new Scene("s5", "铁柜底层", "relic", "▨", "铁柜底层压着半版没被拓过的旧报纸，纸面冰凉。", 1, 1)
            .clue(new Clue("c5a", "物件", "报纸边角", "「空白的地方，千万别落笔。」", -1)));
        baozhi.scene(new Scene("s6", "消防梯", "exit", "▩", "消防梯通向酒店后巷，翻页声在铁门合上后停了。", 2, 1));
        baozhi.rules(
            "不要阅读报纸上的寻人启事。",
            "绝不可在报纸空白处签下自己的名字。",
            "报纸自己翻页时，把版面朝下扣住并立刻离开。"
        );
        baozhi.relic("半版旧报纸", "拓下目标神情，短暂遮住他的脸", "影", "每次使用，都会有一个熟人的名字从你记忆里消失。", "📰");
        baozhi.trade("编辑室里的人", "「把脸借我上一版，我替你换回被改掉的记忆。」");
        ALL.put(baozhi.key, baozhi);

        // ㉒ 中山市 · 人头气球（可探索）
        Domain qiqiu = new Domain("qiqiu", "人头气球",
            "夜色里成百上千只红气球浮在半空，每只气球下都垂着一根细线，线那头连着听不清的呼吸声。");
        qiqiu.scene(new Scene("s1", "老城广场", "entrance", "▤", "广场上的人低着头快步走，没人敢往天上看。空中飘着一只落单的红气球。", 0, 0)
            .clue(new Clue("c1a", "纸条", "广场告示", "「别抬头看气球下面吊着的东西，看了就当你愿意被带走。」", 0)));
        qiqiu.scene(new Scene("s2", "商业街", "normal", "▥", "街边店铺全关了门，路灯下系着几只红气球，绳端空荡荡地晃。", 1, 0)
            .clue(new Clue("c2a", "纸条", "卷帘门上的粉笔字", "「身上带灵异的人会被它当成厉鬼——把鬼气收起来，装成普通人。」", 1)));
        qiqiu.scene(new Scene("s3", "居民楼天台", "danger", "▦", "天台上空飘满红气球，细线垂到手边，其中一根正慢慢往你手腕上缠。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "天台护栏刻字", "「线缠上手腕别扯，屏住气站着，等它自己松。」", 2))
            .clue(new Clue("c3b", "录音", "旧手机里的语音", "「……它会挑身上有味儿的……把味儿收了就看不见你……」", -1)));
        qiqiu.scene(new Scene("s4", "老巷", "normal", "▧", "巷子上空的气球排成长队往一个方向飘，像被什么牵着走。", 0, 1)
            .clue(new Clue("c4a", "纸条", "墙上的寻人单", "「别看气球下的东西，那不是人也不是鬼，是被吊起来压着的。」", 0)));
        qiqiu.scene(new Scene("s5", "旧货摊", "relic", "▨", "旧货摊上摆着一只褪色的红气球，摊主早就跑了。", 1, 1)
            .clue(new Clue("c5a", "物件", "气球系牌", "「把厉鬼系上去，飞得越高，压得越稳。」", -1)));
        qiqiu.scene(new Scene("s6", "地铁口", "exit", "▩", "地铁口的灯亮得刺眼，头顶的气球声远了。", 2, 1));
        qiqiu.rules(
            "不要抬头直视红气球下方吊着的东西。",
            "被气球盯上时，收敛身上所有灵异气息，装作普通人。",
            "细线缠上手腕时绝不可拉扯，屏息站定等它松开。"
        );
        qiqiu.relic("褪色红气球", "把一只厉鬼系在气球上吊离地面，暂时压住它的复苏", "时", "每用一次，就有一只气球从此跟着你。", "🎈");
        qiqiu.trade("牵线人", "「帮我数到第一百只，我告诉你它们从哪儿来。」");
        ALL.put(qiqiu.key, qiqiu);

        // ㉓ 小春市荒岭 · 哭坟鬼（可探索）
        Domain kufen = new Domain("kufen", "哭坟鬼",
            "荒岭坟场尽头跪着个穿孝衣的身影，白布遮着脸，哭声一起，整片坟场都跟着嗡嗡回响。");
        kufen.scene(new Scene("s1", "荒岭入口", "entrance", "▤", "山道口立着块歪斜的石碑，风里飘着纸钱灰，远处隐约传来哭声。", 0, 0)
            .clue(new Clue("c1a", "纸条", "石碑下的纸条", "「听见哭声立刻背离声源走，别停、别回头张望。」", 0)));
        kufen.scene(new Scene("s2", "乱葬岗", "normal", "▥", "土坟歪歪斜斜，几具薄棺露了角，哭声忽远忽近，像贴在耳边。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "棺盖上的划痕", "「千万别跟着哭，眼泪一掉，命就没了。」", 1)));
        kufen.scene(new Scene("s3", "坟场中央", "danger", "▦", "一座新坟前跪着白布遮脸的身影，它哭一声，周围便有人跟着抽噎。", 2, 0)
            .clue(new Clue("c3a", "纸条", "供碗下的黄纸", "「它先杀离它最近的，别站在哭得最响的人旁边。」", 2))
            .clue(new Clue("c3b", "录音", "遗落的录音笔", "「……别哭……别哭出声……」", -1)));
        kufen.scene(new Scene("s4", "守坟棚", "normal", "▧", "破草棚里挂着件没烧完的孝衣，白布上隐约透出五官的轮廓。", 0, 1)
            .clue(new Clue("c4a", "纸条", "草席下的字条", "「离哭得最响的远一点，它会先找离自己最近的。」", 2)));
        kufen.scene(new Scene("s5", "老坟头", "relic", "▨", "坟头压着一块叠好的白布，布面绣着半张笑脸。", 1, 1)
            .clue(new Clue("c5a", "物件", "白布边角", "「遮住脸，它便认不出是谁在哭。」", -1)));
        kufen.scene(new Scene("s6", "山道出口", "exit", "▩", "翻过山道，哭声渐渐被风吹散。", 2, 1));
        kufen.rules(
            "听见哭声立刻背离声源离开，绝不停留张望。",
            "无论如何不能落泪。",
            "远离哭得最响的人——它会先杀离它最近的活人。"
        );
        kufen.relic("遮脸白布", "蒙住目标口鼻，使其短暂无法发声呼吸", "雾", "每次使用，自己都会忍不住想哭。", "🕯️");
        kufen.trade("坟前孝子", "「陪我哭一场，我告诉你它在哭给谁听。」");
        ALL.put(kufen.key, kufen);

        // ㉔ 老城区寿衣铺 · 鬼衣（可探索）
        Domain shouyi = new Domain("shouyi", "鬼衣",
            "寿衣铺的橱窗里立着一套玄色寿衣，没有人穿它，袖口却在夜里缓缓动了一下。");
        shouyi.scene(new Scene("s1", "寿衣铺门面", "entrance", "▤", "铺门半开着，纸扎的童男童女立在两侧，橱窗里挂着一套玄色旧寿衣。", 0, 0)
            .clue(new Clue("c1a", "纸条", "柜台便签", "「铺里的旧寿衣不能试穿，一件都不行。」", 0)));
        shouyi.scene(new Scene("s2", "裁衣间", "normal", "▥", "案板上摊着量了一半的寿衣纸样，量尺自己从桌边滑了下去。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "墙上的粉笔字", "「已经穿上的别硬扒，先找它的衣扣解开，扣子在左襟第三颗。」", 1)));
        shouyi.scene(new Scene("s3", "试衣间", "danger", "▦", "试衣镜前站着一位试穿的客人，脸色像纸扎，动作僵硬，正缓缓转头看你。", 2, 0)
            .clue(new Clue("c3a", "纸条", "镜边贴纸", "「别听人夸合身——夸你合身，就是要收你。」", 2))
            .clue(new Clue("c3b", "录音", "缝纫机旁的录音", "「……衣在人在，衣脱人亡……」", -1)));
        shouyi.scene(new Scene("s4", "库房", "normal", "▧", "木架上码着成套寿衣，每一套领口都绣着不同人的名字。", 0, 1)
            .clue(new Clue("c4a", "物件", "寿衣领口绣字", "「左襟第三颗扣，是它留的活口。」", 1)));
        shouyi.scene(new Scene("s5", "暗柜", "relic", "▨", "暗柜最深处叠着一件崭新的旧寿衣，摸上去像冰。", 1, 1)
            .clue(new Clue("c5a", "物件", "柜底纸条", "「披上它刀枪不入，代价是它开始收你。」", -1)));
        shouyi.scene(new Scene("s6", "后巷", "exit", "▩", "后巷的风吹得人发冷，橱窗里的寿衣还立在原地。", 2, 1));
        shouyi.rules(
            "绝不可试穿铺里的旧寿衣。",
            "一旦穿上，不要硬扯，先解开左襟第三颗衣扣。",
            "听见有人夸「合身」，立刻离开寿衣铺。"
        );
        shouyi.relic("旧寿衣", "披上后刀枪不入、水火不侵，挡住一次致命攻击", "血", "每穿一次，身体冷一分僵一分，穿久了便脱不下来。", "🥻");
        shouyi.trade("纸扎匠", "「让我量一量你的肩，给你做一身合身的。」");
        ALL.put(shouyi.key, shouyi);

        // ㉕ 城东网吧 · 敲门录音（委托页事件）
        Domain knockrec = new Domain("knockrec", "敲门录音",
            "网吧的机箱嗡嗡作响，28 号机位的屏幕停在一条七秒的语音上——咚、咚、咚三声，一片漆黑。");
        knockrec.scene(new Scene("s1", "网吧大厅", "entrance", "▤", "凌晨三点，大厅只剩几台机器亮着，音响里循环着一段敲门声。", 0, 0)
            .clue(new Clue("c1a", "纸条", "收银台便签", "「别外放，也别戴耳机听超过一秒——听到敲门声就会被标记。」", 0)));
        knockrec.scene(new Scene("s2", "28 号机位", "normal", "▥", "屏幕上还开着群聊窗口，那条语音被转发了上百次，下面全是起哄的表情。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "业主群聊天记录", "「已经听过的人，当晚一定得开灯、有人陪着，别一个人待着。」", 1)));
        knockrec.scene(new Scene("s3", "小区楼道", "danger", "▦", "声控灯亮起，402 的门前站着一道没有脚步声的影子，正抬手——咚、咚、咚。", 2, 0)
            .clue(new Clue("c3a", "纸条", "塞在门缝的纸条", "「删干净所有源文件之前，别给任何人转发，转发就是递刀。」", 2))
            .clue(new Clue("c3b", "录音", "手机残留音频", "「咚……咚……咚……」", -1)));
        knockrec.scene(new Scene("s4", "物业机房", "normal", "▧", "监控屏幕里，几个楼道的画面同时出现敲门的人形轮廓，时间都定格在凌晨三点。", 0, 1)
            .clue(new Clue("c4a", "痕迹", "监控值班记录", "「听过录音的当晚必须开灯、有人作伴——它专挑独处的人上门。」", 1)));
        knockrec.scene(new Scene("s5", "网管储物柜", "relic", "▨", "柜子里压着一副降噪耳机，耳机盒上贴着静音标志。", 1, 1)
            .clue(new Clue("c5a", "物件", "耳机盒内字条", "「听不见，就不会被选中。」", -1)));
        knockrec.scene(new Scene("s6", "网吧后门", "exit", "▩", "后门通向小巷，身后的敲门声终于停了。", 2, 1));
        knockrec.rules(
            "不要把录音外放，也不要戴耳机听超过一秒。",
            "听过录音的人当晚必须开灯、有人作伴，不能独处。",
            "删除全部源文件之前，不要给任何人转发。"
        );
        knockrec.relic("静音耳机", "隔绝声音类诅咒的标记", "时", "戴久了，耳朵里会残留敲门声。", "🎧");
        knockrec.trade("上传录音的人", "「点开听一遍，我就告诉你还剩几个源文件。」");
        ALL.put(knockrec.key, knockrec);

        // ㉖ 妇幼保健院 · 鬼婴（委托页事件）
        Domain guiying = new Domain("guiying", "鬼婴",
            "旧产房的灯管嗡嗡响。过道尽头，一团青黑色的影子正贴着地面慢慢爬。");
        guiying.scene(new Scene("s1", "门诊大厅", "entrance", "▤", "导诊台空着，墙上的科室指示牌指向早已停用的旧产房。", 0, 0)
            .clue(new Clue("c1a", "纸条", "导诊台便签", "「别跟它对视，它会记住第一双看向它的眼睛。」", 0)));
        guiying.scene(new Scene("s2", "旧产房", "normal", "▥", "产床上的白布鼓起一小团，白布下传出细弱的啼哭。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "地上的爬痕", "「它现在只能碰到你——别让它的皮肤挨到你。」", 1)));
        guiying.scene(new Scene("s3", "婴儿室", "danger", "▦", "一排空摇篮自己轻轻晃着，青黑色的婴儿伏在窗边，正转头看过来。", 2, 0)
            .clue(new Clue("c3a", "纸条", "保温箱上的字条", "「听到哭声别循声去找，退到亮灯的地方去。」", 2))
            .clue(new Clue("c3b", "录音", "值班录音", "「……它还没听见……趁现在……」", -1)));
        guiying.scene(new Scene("s4", "值班室", "normal", "▧", "值班表上的护士名字被划掉了一串，最后一行写着：别应它的哭声。", 0, 1)
            .clue(new Clue("c4a", "纸条", "值班日志", "「它一哭，整条过道的人都跟着哭——这不是巧合，是它在听。」", 2)));
        guiying.scene(new Scene("s5", "护士站", "relic", "▨", "抽屉里放着一只婴儿手环，上面什么都没写。", 1, 1)
            .clue(new Clue("c5a", "物件", "手环内侧刻字", "「戴上它，能早些知道它爬到哪了。」", -1)));
        guiying.scene(new Scene("s6", "安全通道", "exit", "▩", "安全通道的绿光就在前面，啼哭声被门挡在了身后。", 2, 1));
        guiying.rules(
            "不要与鬼婴对视。",
            "不要让它碰到你的皮肤。",
            "听到婴儿啼哭不要循声去找，退到有光的地方。"
        );
        guiying.relic("婴儿手环", "提前感知鬼婴靠近的方位", "血", "戴久了，会听见婴儿贴在耳边笑。", "🍼");
        guiying.trade("夜班护士", "「帮我把‘它’抱回去，我就告诉你它长到第几步了。」");
        ALL.put(guiying.key, guiying);

        // ㉗ 民国古宅 · 鬼橱（委托页事件）
        Domain guichu = new Domain("guichu", "鬼橱",
            "西厢第二间房里立着一只漆皮剥落的古董木橱，两扇橱门关不严，总像刚被人拉开过。");
        guichu.scene(new Scene("s1", "拆迁工地", "entrance", "▤", "瓦砾堆里露出一段青砖旧墙，挂着施工危险的红牌。", 0, 0)
            .clue(new Clue("c1a", "纸条", "工头留言", "「别看那木橱的漆面——你越看，越觉得自己想要点什么。」", 0)));
        guichu.scene(new Scene("s2", "天井", "normal", "▥", "天井里的青苔滑腻，正屋门楣上还留着半块匾。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "墙上炭笔字", "「它开条件的时候，先看清要你拿什么换。」", 1)));
        guichu.scene(new Scene("s3", "西厢第二间", "danger", "▦", "古董木橱的橱门缝里透出一点暖光，里面摆着一只空碗、一双筷子、一枚金戒指。", 2, 0)
            .clue(new Clue("c3a", "纸条", "压在碗下的字条", "「愿望给了就别再回头——回头再许，就得拿命补第二个条件。」", 2))
            .clue(new Clue("c3b", "录音", "旧磁带", "「……两个条件，换你一个愿望……」", -1)));
        guichu.scene(new Scene("s4", "堂屋", "normal", "▧", "供桌上摆着落了灰的牌位，烛台里的蜡油淌了一桌。", 0, 1)
            .clue(new Clue("c4a", "纸条", "牌位后的字条", "「做它给的事，做完它就给你想要的——可它从不白给。」", 1)));
        guichu.scene(new Scene("s5", "橱底暗格", "relic", "▨", "橱底有只上了锁的暗格，锁孔里插着一枚旧铜钥匙的影子。", 1, 1)
            .clue(new Clue("c5a", "物件", "暗格边缘刻字", "「开一格，取回一件被它扣下的东西。」", -1)));
        guichu.scene(new Scene("s6", "院门", "exit", "▩", "院门歪在一边，跨出去便是工地围挡。", 2, 1));
        guichu.rules(
            "不要对着鬼橱说出自己想要什么。",
            "鬼橱开出的条件不可贸然答应，先看清代价。",
            "愿望实现后立刻离开，不要回头再提第二个愿望。"
        );
        guichu.relic("铜钥匙", "打开鬼橱暗格，取回一件被它扣下的东西", "梦", "每用一次，会忘掉一个曾经拥有过的人。", "🗝️");
        guichu.trade("橱里的东西", "「两个条件，换你一个愿望。很公道。」");
        ALL.put(guichu.key, guichu);

        // ㉘ 凯撒大酒店 · 十三号房（委托页事件）
        Domain kaisa = new Domain("kaisa", "柴刀鬼",
            "酒店大堂的水晶灯早就不亮了，只剩消防通道的绿灯映着过道尽头——那里传来一下一下的劈柴声。");
        kaisa.scene(new Scene("s1", "酒店大堂", "entrance", "▤", "前台落满灰，客房门牌歪歪扭扭，升降梯停运，只剩下安全通道的绿灯亮着。", 0, 0)
            .clue(new Clue("c1a", "纸条", "前台登记簿", "「过道里听见劈柴声别回头，先退进亮绿灯的客房。」", 0)));
        kaisa.scene(new Scene("s2", "十三号房", "danger", "▦", "铁炉里的火是绿的，舔着炉膛却不烫手，炉边靠着一柄卷了刃的柴刀。", 1, 0)
            .clue(new Clue("c2a", "纸条", "房门后的注意事项", "「那炉火能烧掉身上的灵异，千万别用手去摸。」", 1))
            .clue(new Clue("c2b", "物件", "炉边柴刀", "刀口卷刃，木柄被磨得发亮。", -1)));
        kaisa.scene(new Scene("s3", "过道", "normal", "▥", "过道尽头的壁纸被熏得发黑，劈柴声忽近忽远，地毯上有拖过重物的痕迹。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "地毯上的划痕", "「别在过道里跑——脚步声会把它引来。」", 2)));
        kaisa.scene(new Scene("s4", "锅炉间", "normal", "▧", "废弃锅炉旁的墙上钉着一张楼层平面图，十三号房和三十一号房被红笔连在一起。", 0, 1)
            .clue(new Clue("c4a", "纸条", "平面图边角", "「炉火越绿它越饿——炉边的东西一件都别碰。」", 1)));
        kaisa.scene(new Scene("s5", "三十一号房", "relic", "▨", "房间中央的铁炉早已冷却，炉膛里堆着几块不灭的绿火余烬。", 1, 1)
            .clue(new Clue("c5a", "物件", "炉沿刻字", "「以炉火灼鬼，以余烬压身。」", -1)));
        kaisa.scene(new Scene("s6", "消防通道", "exit", "▩", "消防通道的绿灯亮着，门外天光发白。", 2, 1));
        kaisa.rules(
            "过道里听见劈柴声时，不要回头，先退进亮绿灯的房间。",
            "不要触碰燃烧的绿色炉火。",
            "不要在酒店过道里奔跑。"
        );
        kaisa.relic("绿炉余烬", "以炉火灼烧体内诡异，暂时压制复苏", "火", "每携一次，掌心都会留下烧不掉的绿痕。", "🔥");
        kaisa.trade("门房老周", "「住店还是住人？先签个名。」");
        ALL.put(kaisa.key, kaisa);

        // ㉙ 凯撒大酒店 · 停不下的八音盒（委托页事件）
        Domain musicbox = new Domain("musicbox", "鬼钢琴",
            "音乐厅中央那架黑色钢琴没人弹，琴键却一枚一枚自己沉下去，曲子轻得像哄人入睡。");
        musicbox.scene(new Scene("s1", "音乐厅大门", "entrance", "▤", "门厅的水晶灯只剩一盏亮着，检票台上搁着一只上满发条的八音盒。", 0, 0)
            .clue(new Clue("c1a", "纸条", "检票台便签", "「音乐停下之前，必须找到下一只八音盒——停了就完了。」", 0)));
        musicbox.scene(new Scene("s2", "观众席", "normal", "▥", "红丝绒座椅上散落着几副耳机，耳机里传出同一段钢琴曲。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "座椅扶手刻字", "「别碰琴键，也别靠近那架琴——它正弹到兴头上。」", 1)));
        musicbox.scene(new Scene("s3", "舞台钢琴", "danger", "▦", "琴盖敞着，黑白键此起彼伏，琴凳上没有人，只有一件叠好的旧礼服。", 2, 0)
            .clue(new Clue("c3a", "纸条", "琴谱夹层", "「曲子里要是混进掌声，捂上耳朵就走，别听完。」", 2))
            .clue(new Clue("c3b", "录音", "琴房残留", "「……听完这一首，就轮到你……」", -1)));
        musicbox.scene(new Scene("s4", "后台更衣室", "normal", "▧", "化妆镜上贴着一张张便签，都是同一句话：别让音乐停。", 0, 1)
            .clue(new Clue("c4a", "纸条", "化妆镜便签", "「音乐不停，人就死不了——曲子快完了，快找下一只八音盒。」", 0)));
        musicbox.scene(new Scene("s5", "乐器储藏间", "relic", "▨", "架子上摆着一只旧八音盒，发条还能拧，盒盖内侧刻着一行小字。", 1, 1)
            .clue(new Clue("c5a", "物件", "八音盒内盖刻字", "「保你三日不死，曲终则索命。」", -1)));
        musicbox.scene(new Scene("s6", "员工通道", "exit", "▩", "员工通道尽头透出街灯的光，琴声在背后断了一拍。", 2, 1));
        musicbox.rules(
            "不要让音乐停下，在曲子结束前找到下一只八音盒。",
            "演奏中途不要靠近钢琴，更不要碰琴键。",
            "曲子中响起掌声时，立刻捂住耳朵离开音乐厅。"
        );
        musicbox.relic("八音盒", "播放时短暂压住体内复苏的诡异", "时", "发条只能拧一次，曲终之前你必须告别。", "🎵");
        musicbox.trade("调音师", "「听完这一首，我保你三天不死。」");
        ALL.put(musicbox.key, musicbox);

        // ㉚ 荒岭鬼宅 · 干尸新娘（委托页事件）
        Domain xinniang = new Domain("xinniang", "干尸新娘",
            "荒岭深处的木宅终年挂着两盏红灯笼，正堂点着红烛，喜床上端坐着凤冠霞帔的新娘——盖头下是一具干尸。");
        xinniang.scene(new Scene("s1", "山道", "entrance", "▤", "山道尽头隐约挂着两点红光，风里飘着唢呐声，喜气里透着股纸灰味。", 0, 0)
            .clue(new Clue("c1a", "纸条", "路边草席下的红纸", "「宅里有人喊你名字，千万别应，应了就是应了这门亲。」", 0)));
        xinniang.scene(new Scene("s2", "院门", "normal", "▥", "两盏红灯笼悬在门楣上，灯笼纸上各贴着一张褪色的双喜。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "门板上的指痕", "「灯笼灭了就别进正堂——它正挑人拜堂。」", 1)));
        xinniang.scene(new Scene("s3", "正堂", "danger", "▦", "红烛淌了一桌，喜床上端坐着新娘，盖头下露出干枯的下颌，正一下一下地点着头。", 2, 0)
            .clue(new Clue("c3a", "纸条", "喜床床沿的纸条", "「别掀盖头，也别碰红烛——那是它的眼睛。」", 2))
            .clue(new Clue("c3b", "录音", "喜堂里的留声机", "「……一拜天地……」", -1)));
        xinniang.scene(new Scene("s4", "厢房", "normal", "▧", "厢房摆着十几套叠好的新郎喜服，每一套胸口都别着张写了名字的红签。", 0, 1)
            .clue(new Clue("c4a", "纸条", "喜服胸口红签", "「它喊名字一声比一声亲，喊到第三声就别应了。」", 0)));
        xinniang.scene(new Scene("s5", "喜房", "relic", "▨", "喜房柜子里压着一方红盖头，绣着并蒂莲，摸上去却是干的。", 1, 1)
            .clue(new Clue("c5a", "物件", "盖头内衬字迹", "「盖上它，鬼物认不出你的脸。」", -1)));
        xinniang.scene(new Scene("s6", "后山小路", "exit", "▩", "后山小路通向岭外，身后的唢呐声渐渐低了下去。", 2, 1));
        xinniang.rules(
            "听到宅内有人唤你的名字，绝不可应声。",
            "红灯笼熄灭后，不要再踏进正堂。",
            "不要掀开新娘的盖头，也不要碰喜床上的红烛。"
        );
        xinniang.relic("红盖头", "盖上后鬼物认不出你的脸，暂时避开招魂", "血", "每盖一次，会梦见自己坐在喜床上。", "🏮");
        xinniang.trade("喜婆", "「拜个堂，你就是这家的人了。」");
        ALL.put(xinniang.key, xinniang);

        // ㉛ 东海 · 幽灵船（委托页事件）
        Domain youling = new Domain("youling", "幽灵船船长",
            "海雾浓得化不开，一艘没有灯火的旧船静静浮在海面，甲板上传来皮鞋踩过湿木板的声响。");
        youling.scene(new Scene("s1", "码头", "entrance", "▤", "废弃码头的铁链锈死，海雾里浮着一点船影，航海图在口袋里微微发烫。", 0, 0)
            .clue(new Clue("c1a", "纸条", "系在缆桩上的油纸", "「船浮现只有五分钟，图上坐标一淡，就必须撤。」", 2)));
        youling.scene(new Scene("s2", "甲板", "normal", "▥", "甲板湿滑，缆绳盘得整整齐齐，船舷边站着一个背对你的身影，望着雾里。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "甲板上的鞋印", "「雾笛一响就离船舷远点，别往雾里看。」", 1)));
        youling.scene(new Scene("s3", "驾驶舱", "danger", "▦", "驾驶舱的门开着，舵盘自己慢慢转着，一个披着旧大衣的船长背对着你，手边放着一只空茶杯。", 2, 0)
            .clue(new Clue("c3a", "纸条", "舵盘旁的纸条", "「别接他的舵——接了，你就得替他开到雾散不了的地方。」", 0))
            .clue(new Clue("c3b", "录音", "电台杂音", "「……船长换了一个又一个……」", -1)));
        youling.scene(new Scene("s4", "货舱", "normal", "▧", "货舱里堆着不同年代的旧物：怀表、铜钱、船票，全是一个日期。", 0, 1)
            .clue(new Clue("c4a", "纸条", "货箱标签", "「他每问一次几点了，雾就浓一分——别答，也别碰船舵。」", 0)));
        youling.scene(new Scene("s5", "船长室", "relic", "▨", "船长室的抽屉里压着一张泛黄的航海图，墨迹自己会流动。", 1, 1)
            .clue(new Clue("c5a", "物件", "海图边角", "「图显船踪，提前五分钟。」", -1)));
        youling.scene(new Scene("s6", "救生艇", "exit", "▩", "救生艇落进海里，雾里那艘船安静地沉回了水下。", 2, 1));
        youling.rules(
            "不要接过船长递来的船舵。",
            "听见雾笛声时，立刻远离船舷，不要往雾里看。",
            "在船浮现后五分钟内按航海图坐标撤离，过时不要再登船。"
        );
        youling.relic("幽灵航海图", "标记幽灵船下次浮现的坐标，提前五分钟", "雾", "每看一次，图上会多出一条你走过的航线。", "🗺️");
        youling.trade("大副", "「船长累了，你来替他一会儿？」");
        ALL.put(youling.key, youling);

        // ㉜ 老城区夜路 · 鬼喊人（委托页事件）
        Domain hanren = new Domain("hanren", "鬼喊人",
            "背街小巷的路灯忽明忽暗。身后忽然有人喊了一声你的小名，那声音熟得像家里人的。");
        hanren.scene(new Scene("s1", "巷口", "entrance", "▤", "巷口的路灯坏了一盏，昏黄的光只照到路中间，两侧墙根黑得看不见底。", 0, 0)
            .clue(new Clue("c1a", "纸条", "小广告背面的字", "「听见身后有人喊你的名字，千万别回头。」", 0)));
        hanren.scene(new Scene("s2", "夜宵摊", "normal", "▥", "摊子还开着，老板却不见了，锅里还温着半锅汤，塑料凳上搭着一件外套。", 1, 0)
            .clue(new Clue("c2a", "纸条", "凳腿下的字条", "「别应声，也别停下脚步——它数着你的步子。」", 1)));
        hanren.scene(new Scene("s3", "窄巷", "danger", "▦", "身后传来熟悉的呼唤，一声比一声近，尾音里带着笑。", 2, 0)
            .clue(new Clue("c3a", "痕迹", "墙上的粉笔字", "「用镜子照身后，别回头——先走到有路灯的地方再照。」", 2))
            .clue(new Clue("c3b", "录音", "掉在地上的手机", "「……回头……让我看看你……」", -1)));
        hanren.scene(new Scene("s4", "老居民楼下", "normal", "▧", "楼下几户人家窗户全黑着，只有一户的窗帘缝里漏出手机屏幕的光。", 0, 1)
            .clue(new Clue("c4a", "纸条", "塞在门把上的外卖小票", "「停下来接电话的，第二天就不见了——脚不能停。」", 1)));
        hanren.scene(new Scene("s5", "杂货铺", "relic", "▨", "杂货铺柜台上摆着一面巴掌大的小圆镜，镜面磨得发亮。", 1, 1)
            .clue(new Clue("c5a", "物件", "镜背刻字", "「借镜来看身后，不必回头。」", -1)));
        hanren.scene(new Scene("s6", "主路", "exit", "▩", "主路的路灯还亮着，身后的呼喊终于听不见了。", 2, 1));
        hanren.rules(
            "听见身后有人喊你的名字，绝不可回头。",
            "不要应声，也不要停下脚步。",
            "要确认身后动静，先用镜子照——且必须站在有路灯的地方。"
        );
        hanren.relic("随身小镜", "借镜面看清身后的动静，不必回头", "影", "每照一次，镜中身后会多站一个人。", "🪞");
        hanren.trade("巷口熟人", "「转过来让我看看你，喊你名字咋不应？」");
        ALL.put(hanren.key, hanren);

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
        // —— 2026-12-22 原著/同人事件（16 个新副本，优先匹配）——
        if (s.contains("鬼绳")) return "guisheng";
        if (s.contains("鬼手") || s.contains("鬼掐人")) return "guishou";
        if (s.contains("人偶娃娃") || s.contains("301")) return "renou";
        if (s.contains("鬼镜")) return "guijing";
        if (s.contains("报纸鬼") || s.contains("旧报纸")) return "baozhi";
        if (s.contains("人头气球") || s.contains("红气球") || s.contains("红色气球")) return "qiqiu";
        if (s.contains("哭坟鬼") || s.contains("哭坟")) return "kufen";
        if (s.contains("鬼衣") || s.contains("寿衣")) return "shouyi";
        if (s.contains("敲门录音")) return "knockrec";
        if (s.contains("鬼婴")) return "guiying";
        if (s.contains("鬼橱")) return "guichu";
        if (s.contains("八音盒") || s.contains("钢琴") || s.contains("音乐厅")) return "musicbox";
        if (s.contains("凯撒") || s.contains("柴刀")) return "kaisa";
        if (s.contains("干尸新娘") || s.contains("鬼新娘") || s.contains("荒岭鬼宅")) return "xinniang";
        if (s.contains("幽灵船") || s.contains("航海图")) return "youling";
        if (s.contains("鬼喊人")) return "hanren";
        // 10 个具名厉鬼专属副本（优先匹配，避免落入通用关键词）
        if (s.contains("敲门鬼")) return "knocker";
        if (s.contains("鬼眼")) return "guiyan";
        if (s.contains("无头鬼影")) return "wutou";
        if (s.contains("鬼差")) return "guichai";
        if (s.contains("鬼邮局")) return "youju";
        if (s.contains("鬼画")) return "guihua";
        if (s.contains("鬼湖")) return "guihu";
        if (s.contains("饿死鬼")) return "esi";
        if (s.contains("鬼公交")) return "guijiao";
        if (s.contains("半面尸")) return "banmian";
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
