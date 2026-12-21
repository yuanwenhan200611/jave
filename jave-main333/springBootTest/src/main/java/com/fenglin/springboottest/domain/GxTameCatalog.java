package com.fenglin.springboottest.domain;

import java.util.*;

/**
 * 可驾驭诡异目录：每个鬼域在破译规则后，都有机会驾驭其本源诡异。
 *
 * 设计约定：
 * - 一只诡异对应一个鬼域 key（与 GxDomainTemplates 的 domain key 一致）。
 * - element 采用六属性：火/影/时/梦/血/雾。相对制衡对为 火↔影、时↔梦、血↔雾，
 *   同时驾驭一对中的两只即可点亮一格拼图，抵消侵蚀增速，维持灵异平衡。
 * - baseRate 为驾驭基础成功率（百分数），危险等级越高越低——"失败概率很大"。
 * - 驾驭成功后产出的 GxTamed 记录读取这里的 name/ability/passive/taboo/element/risk/icon。
 */
public final class GxTameCatalog {

    private GxTameCatalog() {}

    /** 一只可驾驭的诡异 */
    public static class Ghost {
        public final String domainKey;
        public final String name;
        public final String element;
        public final String risk;
        public final String ability;
        public final String passive;
        public final String taboo;
        public final String icon;
        /** 驾驭基础成功率（0-100），道具与拼图可加成 */
        public final int baseRate;

        public Ghost(String domainKey, String name, String element, String risk,
                     String ability, String passive, String taboo, String icon, int baseRate) {
            this.domainKey = domainKey; this.name = name; this.element = element;
            this.risk = risk; this.ability = ability; this.passive = passive;
            this.taboo = taboo; this.icon = icon; this.baseRate = baseRate;
        }
    }

    private static final Map<String, Ghost> BY_KEY = new LinkedHashMap<>();

    static {
        add(new Ghost("office", "打字者", "火", "C",
                "【主动】驱使残焰短暂照亮阴影、驱散低阶诡异。",
                "残焰会记住体温，使用者逐渐畏寒。",
                "每动用一次力量，侵蚀增速上升一档；连续使用会加速鬼化。", "🔥", 34));
        add(new Ghost("lift", "镜中人", "时", "B",
                "【主动】镜面折影，替身可挡下一次致命侵蚀。",
                "镜中动作总比本体慢半拍，久了会分不清哪个是本体。",
                "不可在镜前回头；替身每挡一次，侵蚀增速上升一档。", "🪞", 27));
        add(new Ghost("station", "红衣客", "雾", "A",
                "【主动】聚雾成幕，遮蔽感应类诡异的锁定。",
                "雾里总多出一双不说话的眼睛。",
                "对视超过三秒即被记住；遮蔽一次，侵蚀增速上升一档。", "🚉", 20));
        add(new Ghost("school", "朗读者", "梦", "C",
                "【主动】入梦窥探目标近期的记忆碎片。",
                "会自动跟读，睡着后仍在低声念。",
                "听见朗读勿回应；窥梦一次，侵蚀增速上升一档。", "📖", 32));
        add(new Ghost("well", "井底来客", "血", "S",
                "【主动】唤名引魂，对单一目标造成深度侵蚀。",
                "井水声总在耳边，像有人贴着耳廓呼吸。",
                "绝不可应答呼唤；引魂一次，侵蚀增速上升两档。", "🕳️", 12));
        add(new Ghost("corridor", "门后客", "影", "C",
                "【主动】穿门移形，短距瞬移避开规则判定。",
                "走过门缝时，影子会多停留一瞬。",
                "勿开房号翻倍之门；瞬移一次，侵蚀增速上升一档。", "🚪", 33));
        add(new Ghost("subway", "空车乘员", "雾", "S",
                "【主动】令周遭声音归于寂静，短暂规避报站类规则。",
                "车厢里所有人都低着头，包括镜里的你。",
                "满车无人抬头即下一站下车；静音一次，侵蚀增速上升两档。", "🚇", 13));
        add(new Ghost("apartment", "窥灯者", "影", "B",
                "【主动】借光窥视，读取目标所在方位。",
                "被它看见的人，从此总觉背后有视线。",
                "灯灭时闭眼勿看门缝；窥视一次，侵蚀增速上升一档。", "💡", 26));
        add(new Ghost("radio", "点歌人", "雾", "A",
                "【主动】以声波诱导目标恍惚，制造脱身窗口。",
                "停播的频段里，偶尔传来自己的声音。",
                "念到名字立刻关机；诱导一次，侵蚀增速上升一档。", "📻", 21));
        add(new Ghost("morgue", "守夜人", "血", "B",
                "【主动】冻结目标行动一瞬，用于脱离高危区域。",
                "冷藏柜的寒气会跟着它走出殡仪馆。",
                "勿开第六格、勿看第七具的脸；冻结一次，侵蚀增速上升一档。", "🕯️", 25));

        // —— 10 只具名本源厉鬼（禁忌区，按《神秘复苏》原著与同人设定）——
        add(new Ghost("knocker", "敲门鬼", "影", "S",
                "【主动】借敲门声引来一段鬼域，短暂封锁目标行动。",
                "耳畔总回响着不紧不慢的敲门声，独处时愈发清晰。",
                "听见敲门不可应答『谁』；引域一次，侵蚀增速上升两档。", "🚪", 8));
        add(new Ghost("guiyan", "鬼眼", "时", "S",
                "【主动】以鬼眼窥破幻觉、冻结目标一瞬，并短暂扭曲空间。",
                "总觉后颈贴着一只眼睛，不敢回头。",
                "不可与画中眼对视、不可登第十层；冻结一次，侵蚀增速上升两档。", "👁️", 9));
        add(new Ghost("wutou", "无头鬼影", "影", "S",
                "【主动】驱使影子脱离地面擒拿目标，可吞噬低阶灵异壮大自身。",
                "自己的影子时常比身体慢半拍，日光下也淡得奇怪。",
                "不可让影子与人重合、不可久留全黑处；吞影一次，侵蚀增速上升两档。", "🌑", 8));
        add(new Ghost("guichai", "鬼差", "血", "S",
                "【主动】勾魂索命，对单一目标造成深度侵蚀，可压制其他诡异。",
                "梦里总有人在点名，像在数你身上有几只鬼。",
                "不可落单、不可让名册留下己名；勾魂一次，侵蚀增速上升两档。", "🚩", 9));
        add(new Ghost("youju", "鬼邮局", "梦", "S",
                "【主动】立契寄信，凭一封必达之信换取线索或短暂庇护。",
                "手中的信地址会自己改写，收件人偶尔是你自己。",
                "六点熄灯即停手、寄信必写清地址；立契一次，侵蚀增速上升两档。", "📮", 10));
        add(new Ghost("guihua", "鬼画", "梦", "S",
                "【主动】以画改梦，将一段现实拉入画中短暂改写。",
                "镜中与画卷里，渐渐多出一个与你重合的身影。",
                "不可久视画作、不可让画中『你』碰面；改画一次，侵蚀增速上升两档。", "🖌️", 8));
        add(new Ghost("guihu", "鬼湖", "雾", "S",
                "【主动】封存灵异、拖拽目标下沉，可暂压身上其他诡异。",
                "耳边常有水声，掌心残留湖底的寒意。",
                "不可凝视倒影、水位过膝即退；拖沉一次，侵蚀增速上升两档。", "🌊", 9));
        add(new Ghost("esi", "饿死鬼", "雾", "S",
                "【主动】以声噬灵，吞噬低阶灵异恢复自身、压低侵蚀增速。",
                "饥饿感永不止息，听见咀嚼声便想回头。",
                "不可出声被标记、不可让它吞够成型；噬灵一次，侵蚀增速上升两档。", "🌫️", 7));
        add(new Ghost("guijiao", "鬼公交", "时", "A+",
                "【主动】搭车穿行鬼域，短暂跨越空间抵达另一处场景。",
                "耳畔总有报站声，梦里在赶一趟没有站牌的车。",
                "上车需报站、不可睡着或看窗外；搭车一次，侵蚀增速上升一档。", "🚌", 16));
        add(new Ghost("banmian", "半面尸", "血", "S",
                "【主动】以半面照人，使目标能力与灵异威力减半、所驭厉鬼化为空壳。",
                "半边脸总在镜中先于自己转过来。",
                "不可与它照全脸；照面一次，侵蚀增速上升两档。", "◐", 6));

        // 通用兜底诡异（未知鬼域）
        add(new Ghost("generic", "无名诡异", "火", "D",
                "【主动】微光驱散，短暂照亮前路。",
                "没有人记得它的样子，只记得那点冷火。",
                "火焰会记住体温；每次使用，侵蚀增速上升一档。", "👁", 38));
    }

    private static void add(Ghost g) { BY_KEY.put(g.domainKey, g); }

    /** 按鬼域 key 取可驾驭诡异，未知 key 回退到 generic */
    public static Ghost get(String domainKey) {
        Ghost g = BY_KEY.get(domainKey);
        return g != null ? g : BY_KEY.get("generic");
    }

    public static Collection<Ghost> all() {
        return Collections.unmodifiableCollection(BY_KEY.values());
    }
}
