package com.fenglin.springboottest.domain;

import com.fenglin.springboottest.entity.GxCommission;

import java.util.*;

/**
 * 鬼域模板目录：每个副本一套场景节点 / 候选规则 / 线索 / 收容物 / 隐藏交易。
 *
 * 反背攻略机制：每局进入时随机打乱候选规则顺序、随机指定本局"真实规则"，
 * 并在规则文本上做轻微措辞微调，玩家无法死背上一局答案。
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
            .clue(new Clue("c1a", "纸条", "前台便签", "「加班请走楼梯。听到打字声时，不要回应。」", 0))
            .clue(new Clue("c1b", "痕迹", "地面水印", "一串湿脚印从电梯口延伸向走廊，没有回程。", -1)));
        office.scene(new Scene("s2", "东走廊", "normal", "▥", "日光灯管发出细微嗡鸣，尽头的安全出口指示牌忽明忽暗。", 1, 0)
            .clue(new Clue("c2a", "录音", "手机残存录音", "「……第 3 次敲击之后，它就会开始找人。」", 1)));
        office.scene(new Scene("s3", "17 层办公区", "danger", "▦", "整层工位整齐排列，每台显示器都亮着同一份空白文档。键盘声从最深处传来。", 2, 0)
            .clue(new Clue("c3a", "纸条", "贴在水杯上的便利贴", "「它数到三。你也别数到三。」", 1))
            .clue(new Clue("c3b", "物件", "倒扣的相框", "照片里所有人的脸都被裁掉了。", -1)));
        office.scene(new Scene("s4", "打印间", "normal", "▧", "打印机吞吐着空白纸，每张纸角落都印着一个相同的时刻。", 0, 1)
            .clue(new Clue("c4a", "纸条", "卡纸上的字", "「打字声停下的那一刻，才最危险。」", 2)));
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
            .clue(new Clue("c1a", "纸条", "物业告示", "「3:33 后禁止乘梯，违者后果自负。」", 0)));
        lift.scene(new Scene("s2", "电梯轿厢", "danger", "▥", "四面皆是镜面。你看见自己的倒影，慢了半拍才抬手。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "镜面指纹", "镜子上有一组不属于你的指纹，从内侧向外。", 1))
            .clue(new Clue("c2b", "录音", "轿厢内残留声", "「它学你的动作。别回头。」", 1)));
        lift.scene(new Scene("s3", "镜面走廊", "normal", "▦", "走廊两侧全是镜子，映出无穷多个自己。", 2, 0)
            .clue(new Clue("c3a", "纸条", "镜缝里的纸片", "「镜里的人先动，就说明你已经不是你。」", 2)));
        lift.scene(new Scene("s4", "监控室", "normal", "▧", "老式监控循环播放着电梯空转的画面。", 0, 1)
            .clue(new Clue("c4a", "录音", "值班录音", "「负一层没有楼层按钮，可它每次都停。」", 0)));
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
            .clue(new Clue("c1a", "纸条", "废弃车票", "「不要在站台数红衣人的数量。」", 0)));
        station.scene(new Scene("s2", "站台", "danger", "▥", "红衣人整齐地站在黄线外。风很冷，他们却冒着一白汽。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "地面水渍", "水渍在黄线内侧戛然而止，没有一个人越线。", 1))
            .clue(new Clue("c2b", "录音", "广播杂音", "「……若有人问时间，把表拨慢三分钟再答。」", 2)));
        station.scene(new Scene("s3", "长椅区", "normal", "▦", "长椅上坐着一位红衣人，手里攥着一张纸条。", 2, 0)
            .clue(new Clue("c3a", "纸条", "红衣人手里", "「它问几点时，答错的人会留下来。」", 2)));
        station.scene(new Scene("s4", "广播室", "normal", "▧", "控制台亮着，麦克风里传出自己的呼吸声。", 0, 1)
            .clue(new Clue("c4a", "录音", "广播底稿", "「念到名字时，蹲下数到十，不要应声。」", 1)));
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
            .clue(new Clue("c1a", "纸条", "值日表背面", "「晚自习别留在三楼。」", 0)));
        school.scene(new Scene("s2", "走廊", "normal", "▥", "走廊尽头的教室亮着灯，朗读声从那里溢出。", 1, 0)
            .clue(new Clue("c2a", "录音", "录音笔", "「……请翻开第八间教室的课本。」", -1)));
        school.scene(new Scene("s3", "三层教室", "danger", "▦", "讲台空着，课的朗读声整齐划一，像在等谁接话。", 2, 0)
            .clue(new Clue("c3a", "纸条", "课桌刻字", "「叫到名字，堵住耳朵，别应。」", 1))
            .clue(new Clue("c3b", "痕迹", "粉笔灰脚印", "脚印只进不出。", -1)));
        school.scene(new Scene("s4", "储物柜区", "normal", "▧", "一排储物柜，其中一扇虚掩着。", 0, 1)
            .clue(new Clue("c4a", "纸条", "柜内笔记本", "「朗读停顿时，是唯一安全的间隙。」", 2)));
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
            .clue(new Clue("c1a", "纸条", "村口告示", "「S 级封锁，非 S 级调查员禁止靠近。」", 0)));
        well.scene(new Scene("s2", "井台", "danger", "▥", "井口结着薄霜，向下望去是一片不反光的黑。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "井沿抓痕", "抓痕由内向外——有东西想爬上来。", 1))
            .clue(new Clue("c2b", "录音", "井内回声", "「别向下看超过三秒。应答即邀约。」", 2)));
        well.scene(new Scene("s3", "老屋", "normal", "▦", "屋里摆着一碗还温的水，桌上留着第七副碗筷。", 2, 0)
            .clue(new Clue("c3a", "纸条", "墙上刻痕", "「它每叫一次名字，就离地面近一米。」", 1)));
        well.scene(new Scene("s4", "井壁", "normal", "▧", "下到半途，井壁上密密麻麻刻满名字。", 0, 1)
            .clue(new Clue("c4a", "纸条", "最新刻痕", "「邀约一旦成立，名字就会被划掉。」", 0)));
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

        // 通用兜底
        Domain generic = new Domain("generic", "无名诡异", "空气里弥漫着说不出的寒意。这里的规则尚未被记录。");
        generic.scene(new Scene("s1", "入口", "entrance", "▤", "你踏入了这个地方。", 0, 0)
            .clue(new Clue("c1a", "纸条", "残缺笔记", "「活下来，记住它做的事。」", 0)));
        generic.scene(new Scene("s2", "深处", "danger", "▥", "越往里，声音越不像自己的。", 1, 0)
            .clue(new Clue("c2a", "痕迹", "墙上抓痕", "「它在数你的呼吸。」", 1)));
        generic.scene(new Scene("s3", "侧室", "normal", "▦", "一处可以喘息的角落。", 2, 0)
            .clue(new Clue("c3a", "录音", "最后录音", "「别相信你看到的一切。」", 2)));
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

    /** 按委托标题/地点推断使用哪套鬼域模板。 */
    public static String keyForCommission(GxCommission c) {
        String s = (c.getTitle() == null ? "" : c.getTitle()) + " " +
                   (c.getLocation() == null ? "" : c.getLocation()) + " " +
                   (c.getBriefing() == null ? "" : c.getBriefing());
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
