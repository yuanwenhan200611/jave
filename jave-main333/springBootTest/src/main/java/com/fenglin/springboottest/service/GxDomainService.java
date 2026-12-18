package com.fenglin.springboottest.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fenglin.springboottest.domain.GxDomainTemplates;
import com.fenglin.springboottest.domain.GxDomainTemplates.Clue;
import com.fenglin.springboottest.domain.GxDomainTemplates.Domain;
import com.fenglin.springboottest.domain.GxDomainTemplates.Scene;
import com.fenglin.springboottest.entity.*;
import com.fenglin.springboottest.mapper.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;

/**
 * 《诡异复苏》副本引擎：进入鬼域 → 图形化场景探索 → 收集线索 → 推理杀人规则 → 分支结局。
 *
 * 反背攻略：每局进入时随机打乱候选规则顺序、随机指定本局真实规则，
 * 并对规则文本做轻微微调；玩家无法靠记忆上一局答案通关。
 * 全部状态持久化在 gx_instance.scene_state(JSON) + gx_clue 表。
 */
@Service
public class GxDomainService {

    private static final Logger log = LoggerFactory.getLogger(GxDomainService.class);
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final Random RND = new Random();
    /** 规则措辞微调：只做同义强调替换，绝不改变规则语义（保证线索与规则连贯） */
    private static final List<String> TWEAKS = List.of("立刻", "马上", "第一时间", "务必");
    /** 规则本身没有可替换词时，加一个中性前缀制造"似曾相识却不一样"的压迫感 */
    private static final List<String> NEUTRAL_PREFIX = List.of("记住：", "档案记载：", "幸存者称：");

    private final GxInstanceMapper instanceMapper;
    private final GxClueMapper clueMapper;
    private final GxCommissionMapper commissionMapper;
    private final GxUserCommissionMapper userCommissionMapper;
    private final GxService gx;

    public GxDomainService(GxInstanceMapper instanceMapper, GxClueMapper clueMapper,
                           GxCommissionMapper commissionMapper, GxUserCommissionMapper userCommissionMapper,
                           GxService gx) {
        this.instanceMapper = instanceMapper;
        this.clueMapper = clueMapper;
        this.commissionMapper = commissionMapper;
        this.userCommissionMapper = userCommissionMapper;
        this.gx = gx;
    }

    private String user(String username) {
        if (username == null || username.isBlank()) throw new IllegalArgumentException("调查员编号不能为空");
        return username.trim();
    }

    private Map<String, Object> parseState(String json) {
        if (json == null || json.isBlank()) return new LinkedHashMap<>();
        try {
            return JSON.readValue(json, new TypeReference<Map<String, Object>>() {});
        } catch (Exception e) {
            log.warn("解析副本状态失败: {}", e.getMessage());
            return new LinkedHashMap<>();
        }
    }

    private String dumpState(Map<String, Object> state) {
        try { return JSON.writeValueAsString(state); }
        catch (Exception e) { return "{}"; }
    }

    @SuppressWarnings("unchecked")
    private List<String> strList(Map<String, Object> state, String key) {
        Object v = state.get(key);
        if (v instanceof List) return new ArrayList<>((List<String>) v);
        return new ArrayList<>();
    }

    private int intOf(Map<String, Object> state, String key, int def) {
        Object v = state.get(key);
        if (v instanceof Number) return ((Number) v).intValue();
        return def;
    }

    private GxInstance activeInstance(String username) {
        return instanceMapper.selectOne(new LambdaQueryWrapper<GxInstance>()
                .eq(GxInstance::getUsername, username)
                .eq(GxInstance::getStatus, "进行中")
                .orderByDesc(GxInstance::getId).last("LIMIT 1"));
    }

    // ==========================================================
    //  进入 / 读取
    // ==========================================================

    /** 进入鬼域：为已接取的委托创建副本实例（若已有进行中则续玩） */
    @Transactional
    public Map<String, Object> enter(String username, Long commissionId) {
        String name = user(username);
        if (commissionId == null) throw new IllegalArgumentException("缺少委托编号");

        // 续玩：已有进行中的副本
        GxInstance existing = activeInstance(name);
        if (existing != null) return view(existing.getId(), null);

        GxCommission c = commissionMapper.selectById(commissionId);
        if (c == null) throw new IllegalArgumentException("委托不存在");
        GxUserCommission ongoing = userCommissionMapper.selectOne(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, name)
                .eq(GxUserCommission::getCommissionId, commissionId)
                .eq(GxUserCommission::getOutcome, "进行中")
                .orderByDesc(GxUserCommission::getId).last("LIMIT 1"));
        if (ongoing == null) throw new IllegalArgumentException("请先接取该委托，再进入鬼域");

        String key = GxDomainTemplates.keyForCommission(c);
        Domain d = GxDomainTemplates.get(key);

        // --- 每局随机化：随机真实规则 + 洗牌展示顺序 + 措辞微调 ---
        // 关键：线索的 ruleIdx 指向模板 rules 的原始下标，所以先定 trueOrig（原始下标），
        // 再洗牌出一个展示顺序，trueIdx 是真实规则在展示顺序里的位置。
        // 搜证时只有 ruleIdx == trueOrig 的线索才是关键线索，保证线索与规则严格连贯。
        int trueOrig = RND.nextInt(d.rules.size());
        List<Integer> order = new ArrayList<>();
        for (int i = 0; i < d.rules.size(); i++) order.add(i);
        Collections.shuffle(order, RND);
        List<String> shuffled = new ArrayList<>();
        for (int oi : order) shuffled.add(d.rules.get(oi));
        int trueIdx = order.indexOf(trueOrig);
        String tweaked = tweak(shuffled.get(trueIdx));
        shuffled.set(trueIdx, tweaked);

        // --- 初始状态 ---
        Map<String, Object> state = new LinkedHashMap<>();
        state.put("current", "s1");
        state.put("visited", new ArrayList<>(List.of("s1")));
        state.put("searched", new ArrayList<>());
        state.put("revealed", revealFrom("s1", d));
        state.put("ruleOptions", shuffled);
        state.put("trueIdx", trueIdx);
        state.put("trueOrig", trueOrig);
        state.put("trueRule", tweaked);
        state.put("deduced", false);
        state.put("deduceTries", 0);
        state.put("traded", false);
        state.put("contained", false);
        state.put("tamed", false);
        state.put("events", new ArrayList<>(List.of("进入鬼域：" + d.intro)));

        GxInstance ins = new GxInstance();
        ins.setUsername(name);
        ins.setCommissionId(commissionId);
        ins.setTitle(c.getTitle());
        ins.setLocation(c.getLocation());
        ins.setRiskLevel(c.getRiskLevel());
        ins.setDomainKey(key);
        ins.setStatus("进行中");
        ins.setSceneState(dumpState(state));
        ins.setTrueRule(tweaked);
        ins.setDomainLevel(1);
        ins.setTimer(0);
        ins.setErosionGain(0);
        ins.setOutcomeNote("");
        ins.setCreateTime(LocalDateTime.now());
        instanceMapper.insert(ins);

        // 进入鬼域本身有侵蚀代价；叠加灵异平衡
        int add = gx.applyBalanceErosion(name) + 2;
        ins.setErosionGain(add);
        instanceMapper.updateById(ins);
        gx.logRecord(name, "历程", "进入鬼域：" + c.getTitle(), "地点 " + c.getLocation() + " · 危险 " + c.getRiskLevel());

        return view(ins.getId(), null);
    }

    /** 措辞微调：同义强调词替换 / 中性前缀，绝不反转规则语义 */
    private String tweak(String rule) {
        if (rule.contains("立刻")) {
            String w = TWEAKS.get(RND.nextInt(TWEAKS.size()));
            return rule.replace("立刻", w);
        }
        if (rule.contains("马上")) {
            String w = TWEAKS.get(RND.nextInt(TWEAKS.size()));
            return rule.replace("马上", w);
        }
        return NEUTRAL_PREFIX.get(RND.nextInt(NEUTRAL_PREFIX.size())) + rule;
    }

    private List<String> revealFrom(String current, Domain d) {
        Set<String> rev = new LinkedHashSet<>();
        Scene cur = findScene(d, current);
        if (cur == null) return new ArrayList<>(rev);
        for (Scene s : d.scenes) {
            if (s.id.equals(current) || GxDomainTemplates.adjacent(cur, s)) rev.add(s.id);
        }
        return new ArrayList<>(rev);
    }

    private Scene findScene(Domain d, String id) {
        for (Scene s : d.scenes) if (s.id.equals(id)) return s;
        return null;
    }

    /** 读取副本视图（自动结算侵蚀满值的鬼化死亡） */
    @Transactional
    public Map<String, Object> view(Long instanceId, String notice) {
        GxInstance ins = requireInstance(instanceId);
        Domain d = GxDomainTemplates.get(ins.getDomainKey());
        Map<String, Object> state = parseState(ins.getSceneState());

        // 若已在副本中鬼化（侵蚀满值），补结算并标记
        boolean ghostified = false;
        if ("进行中".equals(ins.getStatus()) && gx.currentErosion(ins.getUsername()) >= 100) {
            settleGhostify(ins, state);
            ghostified = true;
        }

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("instance", ins);
        data.put("ghostName", d.ghostName);
        data.put("intro", d.intro);
        data.put("scenes", sceneViews(d, state));
        data.put("state", compactState(state));
        data.put("clues", clueMapper.selectList(new LambdaQueryWrapper<GxClue>()
                .eq(GxClue::getInstanceId, instanceId).orderByAsc(GxClue::getId)));
        data.put("erosion", gx.currentErosion(ins.getUsername()));
        data.put("anchors", anchorsOf(ins.getUsername()));
        data.put("balance", gx.balanceOf(ins.getUsername()));
        data.put("worldLevel", worldLevelOf(ins.getUsername()));
        data.put("ghostified", ghostified);
        // 已破译且尚未驾驭时，附带可驾驭诡异预览（名称/属性/基础成功率）
        if (Boolean.TRUE.equals(state.get("deduced")) && !Boolean.TRUE.equals(state.get("tamed"))) {
            com.fenglin.springboottest.domain.GxTameCatalog.Ghost gh =
                    com.fenglin.springboottest.domain.GxTameCatalog.get(ins.getDomainKey());
            Map<String, Object> tameInfo = new LinkedHashMap<>();
            tameInfo.put("name", gh.name);
            tameInfo.put("element", gh.element);
            tameInfo.put("risk", gh.risk);
            tameInfo.put("ability", gh.ability);
            tameInfo.put("taboo", gh.taboo);
            tameInfo.put("icon", gh.icon);
            tameInfo.put("baseRate", gh.baseRate);
            data.put("tameInfo", tameInfo);
        }
        data.put("assists", gx.tamedList(ins.getUsername()).get("assists"));
        if (notice != null) data.put("notice", notice);
        return data;
    }

    private List<Map<String, Object>> sceneViews(Domain d, Map<String, Object> state) {
        List<String> revealed = strList(state, "revealed");
        List<String> searched = strList(state, "searched");
        List<String> visited = strList(state, "visited");
        String current = (String) state.get("current");
        List<Map<String, Object>> out = new ArrayList<>();
        for (Scene s : d.scenes) {
            boolean rev = revealed.contains(s.id);
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", s.id);
            m.put("x", s.x);
            m.put("y", s.y);
            m.put("type", s.type);
            m.put("revealed", rev);
            m.put("visited", visited.contains(s.id));
            m.put("current", s.id.equals(current));
            m.put("searched", searched.contains(s.id));
            m.put("name", rev ? s.name : "未知区域");
            m.put("desc", rev ? s.desc : "信号被诡域遮蔽，靠近后才能辨认。");
            m.put("icon", rev ? s.icon : "·");
            m.put("clueCount", rev ? s.clues.size() : 0);
            out.add(m);
        }
        return out;
    }

    /** 前端展示用精简状态（隐藏 trueIdx/trueRule 防作弊） */
    private Map<String, Object> compactState(Map<String, Object> state) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("current", state.get("current"));
        m.put("visited", state.get("visited"));
        m.put("searched", state.get("searched"));
        m.put("revealed", state.get("revealed"));
        m.put("ruleOptions", state.get("ruleOptions"));
        m.put("deduced", state.getOrDefault("deduced", false));
        m.put("deduceTries", state.getOrDefault("deduceTries", 0));
        m.put("traded", state.getOrDefault("traded", false));
        m.put("contained", state.getOrDefault("contained", false));
        m.put("tamed", state.getOrDefault("tamed", false));
        m.put("events", state.get("events"));
        return m;
    }

    private GxInstance requireInstance(Long id) {
        GxInstance ins = instanceMapper.selectById(id);
        if (ins == null) throw new IllegalArgumentException("副本不存在");
        return ins;
    }

    private int anchorsOf(String username) {
        Map<String, Object> s = gx.status(username, 1);
        Object st = s.get("status");
        if (st instanceof GxStatus) return ((GxStatus) st).getAnchors() == null ? 0 : ((GxStatus) st).getAnchors();
        return 0;
    }

    private int worldLevelOf(String username) {
        Map<String, Object> s = gx.status(username, 1);
        Object st = s.get("status");
        if (st instanceof GxStatus) return ((GxStatus) st).getWorldLevel() == null ? 1 : ((GxStatus) st).getWorldLevel();
        return 1;
    }

    private void pushEvent(Map<String, Object> state, String text) {
        @SuppressWarnings("unchecked")
        List<String> events = (List<String>) state.computeIfAbsent("events", k -> new ArrayList<String>());
        events.add(text);
        while (events.size() > 40) events.remove(0);
    }

    private void save(GxInstance ins, Map<String, Object> state) {
        ins.setSceneState(dumpState(state));
        instanceMapper.updateById(ins);
    }

    // ==========================================================
    //  行动：移动 / 搜证 / 推理 / 分支 / 回溯
    // ==========================================================

    /** 移动到相邻且已揭示的场景 */
    @Transactional
    public Map<String, Object> move(String username, Long instanceId, String toScene) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        Domain d = GxDomainTemplates.get(ins.getDomainKey());
        Scene cur = findScene(d, (String) state.get("current"));
        Scene target = findScene(d, toScene);
        List<String> revealed = strList(state, "revealed");
        if (cur == null || target == null) throw new IllegalArgumentException("场景不存在");
        if (!revealed.contains(toScene)) throw new IllegalArgumentException("该区域尚未被揭示");
        if (!GxDomainTemplates.adjacent(cur, target)) throw new IllegalArgumentException("无法直达，只能移动到相邻区域");

        state.put("current", toScene);
        List<String> visited = strList(state, "visited");
        if (!visited.contains(toScene)) visited.add(toScene);
        state.put("visited", visited);
        List<String> rev = revealFrom(toScene, d);
        for (String r : rev) if (!revealed.contains(r)) revealed.add(r);
        state.put("revealed", revealed);

        int timer = intOf(state, "timer", 0) + 1;
        state.put("timer", timer);
        int domainLevel = Math.min(5, 1 + timer / 2);
        ins.setTimer(timer);
        ins.setDomainLevel(domainLevel);

        // 时间流逝：鬼域扩张 + 灵异平衡侵蚀
        int add = gx.applyBalanceErosion(ins.getUsername()) + (domainLevel >= 3 ? 1 : 0);
        String event = "移动至「" + target.name + "」· 鬼域等级 " + domainLevel + " · 侵蚀 +" + add;

        // 危险区域：未破译规则时踏入会触发袭击
        if ("danger".equals(target.type) && !Boolean.TRUE.equals(state.get("deduced"))) {
            int hazard = 5 + domainLevel * 2;
            add += gx.applyErosion(ins.getUsername(), hazard);
            event += "；触动「" + d.ghostName + "」的领域，侵蚀额外 +" + hazard + "（先破译规则可安全通过）";
            pushEvent(state, "⚠ " + d.ghostName + "就在附近。");
        }
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + add);
        pushEvent(state, event);
        save(ins, state);

        boolean died = gx.currentErosion(ins.getUsername()) >= 100;
        if (died) settleGhostify(ins, state);
        return view(instanceId, event + (died ? "；侵蚀满值，意识正在消散……" : ""));
    }

    /** 在当前场景搜证，收集线索（每处仅一次） */
    @Transactional
    public Map<String, Object> search(String username, Long instanceId) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        Domain d = GxDomainTemplates.get(ins.getDomainKey());
        Scene cur = findScene(d, (String) state.get("current"));
        List<String> searched = strList(state, "searched");
        if (searched.contains(cur.id)) throw new IllegalArgumentException("此处已被搜查过");

        searched.add(cur.id);
        state.put("searched", searched);
        int found = 0;
        // 本局真实规则的模板原始下标；只有指向它的线索才是关键线索（线索跟规则连贯）
        int trueOrig = intOf(state, "trueOrig", -1);
        for (Clue clue : cur.clues) {
            GxClue row = new GxClue();
            row.setUsername(ins.getUsername());
            row.setInstanceId(instanceId);
            row.setCode(clue.code);
            row.setKind(clue.kind);
            row.setTitle(clue.title);
            row.setContent(clue.content);
            row.setKeyClue(trueOrig >= 0 && clue.ruleIdx == trueOrig ? 1 : 0);
            row.setCreateTime(LocalDateTime.now());
            try {
                clueMapper.insert(row);
                found++;
            } catch (Exception dup) { /* 幂等：重复线索忽略 */ }
        }
        int add = gx.applyBalanceErosion(ins.getUsername()) + 1;
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + add);
        String event = "在「" + cur.name + "」找到 " + found + " 条线索 · 侵蚀 +" + add;
        pushEvent(state, event);
        save(ins, state);
        boolean died = gx.currentErosion(ins.getUsername()) >= 100;
        if (died) settleGhostify(ins, state);
        return view(instanceId, event + (died ? "；侵蚀满值，意识正在消散……" : ""));
    }

    /** 推理杀人规则：choice 为规则选项下标（0..n-1） */
    @Transactional
    public Map<String, Object> deduce(String username, Long instanceId, int choice) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        @SuppressWarnings("unchecked")
        List<String> options = (List<String>) state.get("ruleOptions");
        if (options == null || choice < 0 || choice >= options.size()) throw new IllegalArgumentException("无效的推理选项");

        int trueIdx = intOf(state, "trueIdx", -1);
        boolean correct = choice == trueIdx;
        int tries = intOf(state, "deduceTries", 0) + 1;
        state.put("deduceTries", tries);

        String event;
        int add = 0;
        if (correct) {
            state.put("deduced", true);
            event = "规则破译成功：「" + options.get(choice) + "」——收容窗口已开启。";
            gx.logRecord(ins.getUsername(), "历程", "破译规则：" + ins.getTitle(), options.get(choice));
            gx.unlockRuleCodex(ins.getUsername(), nameOf(ins) + " · 杀人规则（本人破译）",
                    options.get(choice) + "　【地点】" + ins.getLocation(), ins.getRiskLevel());
        } else {
            add = gx.applyErosion(ins.getUsername(), 12);
            event = "推理错误：「" + options.get(choice) + "」并不成立。诡异被惊动，侵蚀 +12。";
            pushEvent(state, "✕ 推理偏离真相，" + nameOf(ins) + "的规则仍在暗处。");
            gx.logRecord(ins.getUsername(), "危机", "推理失误：" + ins.getTitle(), "误判规则，侵蚀大幅上升");
        }
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + add);
        pushEvent(state, event);
        save(ins, state);
        boolean died = gx.currentErosion(ins.getUsername()) >= 100;
        if (died) settleGhostify(ins, state);
        return view(instanceId, event + (died ? "；侵蚀满值，意识正在消散……" : ""));
    }

    private String nameOf(GxInstance ins) { return GxDomainTemplates.get(ins.getDomainKey()).ghostName; }

    /** 意识锚点回溯：消耗 1 枚锚点，回到入口，侵蚀大幅回落，保留线索与推理成果 */
    @Transactional
    public Map<String, Object> rewind(String username, Long instanceId) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        if (!gx.consumeAnchor(ins.getUsername())) throw new IllegalArgumentException("没有可用的意识锚点，无法回溯");

        int cur = gx.currentErosion(ins.getUsername());
        gx.setErosion(ins.getUsername(), Math.max(3, cur - 40));
        Map<String, Object> state = parseState(ins.getSceneState());
        Domain d = GxDomainTemplates.get(ins.getDomainKey());
        state.put("current", "s1");
        state.put("visited", new ArrayList<>(List.of("s1")));
        state.put("revealed", revealFrom("s1", d));
        state.put("timer", 0);
        ins.setTimer(0);
        ins.setDomainLevel(1);
        ins.setErosionGain(0);
        String event = "意识锚点回溯：回到鬼域入口，侵蚀 " + cur + "% → " + gx.currentErosion(ins.getUsername()) + "%（线索与推理成果保留）";
        pushEvent(state, "⟲ " + event);
        save(ins, state);
        gx.logRecord(ins.getUsername(), "危机", "锚点回溯：" + ins.getTitle(), "以意识为代价，从鬼化边缘折返");
        return view(instanceId, event);
    }

    /** 隐藏交易：消耗 1 枚锚点换取诡异力量（诡物），但侵蚀反噬极高 */
    @Transactional
    public Map<String, Object> trade(String username, Long instanceId) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        if (Boolean.TRUE.equals(state.get("traded"))) throw new IllegalArgumentException("此次探索已经完成过交易");
        if (!gx.consumeAnchor(ins.getUsername())) throw new IllegalArgumentException("没有锚点可供交易");

        Domain d = GxDomainTemplates.get(ins.getDomainKey());
        gx.grantRelic(ins.getUsername(), d.relicName + "·残片", d.relicAbility, d.relicElement,
                "交易的产物，来路不明，代价由持有者自行承担。", d.relicIcon);
        int add = gx.applyErosion(ins.getUsername(), 18);
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + add);
        state.put("traded", true);
        String event = "与「" + d.tradeName + "」达成交易：获得「" + d.relicName + "·残片」，锚点 -1，侵蚀 +18（反噬）。";
        pushEvent(state, event);
        save(ins, state);
        gx.logRecord(ins.getUsername(), "危机", "诡异交易：" + ins.getTitle(), d.tradeDesc);
        boolean died = gx.currentErosion(ins.getUsername()) >= 100;
        if (died) settleGhostify(ins, state);
        return view(instanceId, event + (died ? "；交易反噬吞没了意识……" : ""));
    }

    /** 收容分支：需要已破译规则；利用诡物制衡完成封印 */
    @Transactional
    public Map<String, Object> contain(String username, Long instanceId) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        if (!Boolean.TRUE.equals(state.get("deduced"))) throw new IllegalArgumentException("尚未破译杀人规则，无法安全收容");

        // 破译后利用鬼域内诡物制衡：仍需付出侵蚀代价，但有对价
        int add = gx.applyBalanceErosion(ins.getUsername()) + 4;
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + add);
        state.put("contained", true);
        save(ins, state);

        GxCommission c = commissionMapper.selectById(ins.getCommissionId());
        int reward = c != null && c.getRewardCoins() != null ? c.getRewardCoins() : 100;
        gx.applyCoins(ins.getUsername(), reward);
        Domain d = GxDomainTemplates.get(ins.getDomainKey());
        gx.grantRelic(ins.getUsername(), d.relicName, d.relicAbility, d.relicElement, d.relicRules, d.relicIcon);
        settleCommission(ins, "收容成功", "收容成功：破译规则并封印诡物，获得 " + reward + " 诡币与一件诡物。");

        boolean died = gx.currentErosion(ins.getUsername()) >= 100;
        if (died) settleGhostify(ins, state);
        return view(instanceId, "收容成功：获得 " + reward + " 诡币与「" + d.relicName + "」。" + (died ? " 但侵蚀已满，意识消散……" : ""));
    }

    /** 驾驭诡异：破译规则后的一次独立豪赌，成功率低、失败反噬凶猛。
     *  可消耗仓库中的王小明稳定器 / 鬼当铺鬼墨提升成功率；成功产出驾驭诡异。 */
    @Transactional
    @SuppressWarnings("unchecked")
    public Map<String, Object> tame(String username, Long instanceId, List<Long> assistIds) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        if (!Boolean.TRUE.equals(state.get("deduced"))) {
            throw new IllegalArgumentException("尚未破译杀人规则，无法驾驭本源诡异");
        }
        if (Boolean.TRUE.equals(state.get("tamed"))) {
            throw new IllegalArgumentException("本次探索已经尝试过驾驭");
        }

        Map<String, Object> result = gx.tameGhost(ins.getUsername(), ins.getDomainKey(), assistIds);
        boolean success = Boolean.TRUE.equals(result.get("success"));
        boolean ghostified = Boolean.TRUE.equals(result.get("ghostified"));
        int erosionDelta = (Integer) result.get("erosionDelta");
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + erosionDelta);
        state.put("tamed", true);

        String event = (String) result.get("message");
        if (ghostified) {
            settleGhostify(ins, state);
            event += "；侵蚀满值，意识消散……";
        } else if (success) {
            GxCommission c = commissionMapper.selectById(ins.getCommissionId());
            int reward = c != null && c.getRewardCoins() != null ? Math.max(40, c.getRewardCoins() / 2) : 60;
            gx.applyCoins(ins.getUsername(), reward);
            settleCommission(ins, "驾驭成功",
                    event + " 获得 " + reward + " 诡币。真实规则：" + ins.getTrueRule());
            event += " 获得 " + reward + " 诡币。";
        } else {
            settleCommission(ins, "驾驭失败",
                    event + " 侵蚀 +" + erosionDelta + "%。真实规则：" + ins.getTrueRule());
        }
        pushEvent(state, event);
        save(ins, state);
        return view(instanceId, event);
    }

    /** 安全撤离：避开规则直接离开，少量档案奖励 */
    @Transactional
    public Map<String, Object> evacuate(String username, Long instanceId) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        int add = gx.applyBalanceErosion(ins.getUsername()) + 1;
        ins.setErosionGain((ins.getErosionGain() == null ? 0 : ins.getErosionGain()) + add);
        save(ins, state);

        GxCommission c = commissionMapper.selectById(ins.getCommissionId());
        int reward = c != null && c.getRewardCoins() != null ? Math.max(10, c.getRewardCoins() / 4) : 20;
        gx.applyCoins(ins.getUsername(), reward);
        settleCommission(ins, "撤离", "安全撤离：避开规则离开鬼域，获得少量档案奖励 " + reward + " 诡币。");
        return view(instanceId, "已安全撤离，获得 " + reward + " 诡币。真实规则：" + ins.getTrueRule());
    }

    /** 直接暴露于规则导致死亡：成为该鬼域的次级诡异，本局以沦陷结算 */
    @Transactional
    public Map<String, Object> surrenderToRule(String username, Long instanceId) {
        GxInstance ins = requireInstance(instanceId);
        ensureOwned(ins, username);
        ensurePlaying(ins);
        Map<String, Object> state = parseState(ins.getSceneState());
        gx.applyErosion(ins.getUsername(), 30);
        settleGhostify(ins, state);
        return view(instanceId, "你触碰了禁忌，" + nameOf(ins) + "将你留在了这片鬼域。");
    }

    // ==========================================================
    //  结算
    // ==========================================================

    private void ensureOwned(GxInstance ins, String username) {
        if (!user(username).equals(ins.getUsername())) throw new IllegalArgumentException("无权操作此副本");
    }

    private void ensurePlaying(GxInstance ins) {
        if (!"进行中".equals(ins.getStatus())) throw new IllegalArgumentException("该副本已结束");
    }

    /** 收容成功/撤离：同步用户委托记录结局 */
    private void settleCommission(GxInstance ins, String outcome, String note) {
        GxUserCommission rec = userCommissionMapper.selectOne(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, ins.getUsername())
                .eq(GxUserCommission::getCommissionId, ins.getCommissionId())
                .eq(GxUserCommission::getOutcome, "进行中")
                .orderByDesc(GxUserCommission::getId).last("LIMIT 1"));
        if (rec != null) {
            rec.setOutcome(outcome);
            rec.setFinishTime(LocalDateTime.now());
            userCommissionMapper.updateById(rec);
        }
        ins.setStatus(outcome);
        ins.setOutcomeNote(note);
        ins.setFinishTime(LocalDateTime.now());
        instanceMapper.updateById(ins);
        gx.logRecord(ins.getUsername(), "行动", "委托结局：" + outcome + " · " + ins.getTitle(), note);
    }

    /** 鬼化 / 沦陷：侵蚀满值或主动触犯规则——收录为新诡异，世界难度永久提高 */
    private void settleGhostify(GxInstance ins, Map<String, Object> state) {
        if (!"进行中".equals(ins.getStatus())) return;
        gx.setErosion(ins.getUsername(), 100);
        // 收录为新诡异（个人档案）
        gx.logRecord(ins.getUsername(), "危机", "鬼化：" + ins.getTitle(),
                "侵蚀满值，成为「" + nameOf(ins) + "」的次级诡异；意识锚点是最后的退路。");

        int worldLv = gx.raiseWorldLevel(ins.getUsername());
        GxUserCommission rec = userCommissionMapper.selectOne(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, ins.getUsername())
                .eq(GxUserCommission::getCommissionId, ins.getCommissionId())
                .eq(GxUserCommission::getOutcome, "进行中")
                .orderByDesc(GxUserCommission::getId).last("LIMIT 1"));
        if (rec != null) {
            rec.setOutcome("沦陷");
            rec.setFinishTime(LocalDateTime.now());
            userCommissionMapper.updateById(rec);
        }
        ins.setStatus("全域沦陷");
        ins.setOutcomeNote("全域沦陷：调查员鬼化，被录入图鉴。全域污染等级升至 " + worldLv + "。");
        ins.setFinishTime(LocalDateTime.now());
        pushEvent(state, "☠ 全域沦陷——你的名字被刻进了鬼域的墙里。");
        save(ins, state);
    }

    /** 我的副本履历 */
    public List<GxInstance> history(String username) {
        return instanceMapper.selectList(new LambdaQueryWrapper<GxInstance>()
                .eq(GxInstance::getUsername, user(username))
                .orderByDesc(GxInstance::getId).last("LIMIT 50"));
    }
}
