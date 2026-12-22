package com.fenglin.springboottest.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.fenglin.springboottest.entity.*;
import com.fenglin.springboottest.mapper.*;
import com.fenglin.springboottest.domain.GxRealmKeys;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 《诡异复苏》业务中枢：搜索 / 任务 / 诡物 / 档案 / 据点 / 状态 六大模块。
 *
 * 设计原则：各页数据互相联动，形成玩法闭环——
 *   · 接取/完成委托 -> 获得诡币、增加侵蚀；结局写入历史记录
 *   · 据点购买物资 -> 扣诡币、入仓库；休息压制侵蚀（不能根除）
 *   · 使用压制药剂/锚点耗材 -> 降侵蚀 / 补锚点
 *   · 驾驭/封存诡物 -> 影响侵蚀增速与灵异平衡
 *   · 侵蚀进度实时驱动身体状态与鬼化危机提示
 */
@Service
public class GxService {

    private static final Logger log = LoggerFactory.getLogger(GxService.class);
    private static final Random RND = new Random();

    /** 仓库容量上限（诡物携带上限） */
    public static final int RELIC_CAPACITY = 5;
    /** 同时可驾驭的诡物上限：多诡互相制衡 */
    public static final int MAX_ACTIVE_RELIC = 3;
    /** 同时可驾驭的诡异上限：凑齐三对拼图需 6 只，满则须先封存 */
    public static final int MAX_ACTIVE_TAMED = 6;
    /** 危险等级顺序 */
    private static final List<String> RISK_ORDER = List.of("D", "C", "B", "A", "S");
    /** 档案分类 */
    private static final List<String> CODEX_CATS = List.of("诡异", "诡物", "案件", "笔记");
    /** 休息达到该侵蚀值后无效 */
    public static final int REST_EROSION_LIMIT = 70;
    /** 两次有效休息的冷却时间（分钟） */
    public static final int REST_COOLDOWN_MINUTES = 10;

    /** 互相制衡的属性对（无序）：火克影 / 时制梦 / 血镇雾 */
    private static final List<Set<String>> RESTRAIN_PAIRS = List.of(
            Set.of("火", "影"), Set.of("时", "梦"), Set.of("血", "雾"));

    private final GxCodexMapper codexMapper;
    private final GxCommissionMapper commissionMapper;
    private final GxUserCommissionMapper userCommissionMapper;
    private final GxRelicMapper relicMapper;
    private final GxTamedMapper tamedMapper;
    private final GxSupplyMapper supplyMapper;
    private final GxInventoryMapper inventoryMapper;
    private final GxFacilityMapper facilityMapper;
    private final GxStatusMapper statusMapper;
    private final GxRecordMapper recordMapper;
    private final GxSearchHistoryMapper searchHistoryMapper;
    private final GxRealmMapper realmMapper;
    private final GxPawnWishMapper pawnWishMapper;
    private final GxPawnTradeMapper pawnTradeMapper;

    public GxService(GxCodexMapper codexMapper, GxCommissionMapper commissionMapper,
                     GxUserCommissionMapper userCommissionMapper, GxRelicMapper relicMapper,
                     GxTamedMapper tamedMapper,
                     GxSupplyMapper supplyMapper, GxInventoryMapper inventoryMapper,
                     GxFacilityMapper facilityMapper, GxStatusMapper statusMapper,
                     GxRecordMapper recordMapper, GxSearchHistoryMapper searchHistoryMapper,
                     GxRealmMapper realmMapper, GxPawnWishMapper pawnWishMapper,
                     GxPawnTradeMapper pawnTradeMapper) {
        this.codexMapper = codexMapper;
        this.commissionMapper = commissionMapper;
        this.userCommissionMapper = userCommissionMapper;
        this.relicMapper = relicMapper;
        this.tamedMapper = tamedMapper;
        this.supplyMapper = supplyMapper;
        this.inventoryMapper = inventoryMapper;
        this.facilityMapper = facilityMapper;
        this.statusMapper = statusMapper;
        this.recordMapper = recordMapper;
        this.searchHistoryMapper = searchHistoryMapper;
        this.realmMapper = realmMapper;
        this.pawnWishMapper = pawnWishMapper;
        this.pawnTradeMapper = pawnTradeMapper;
    }

    // ==========================================================
    //  工具：状态自愈（新用户第一次进入任意页时自动建档）
    // ==========================================================

    /** 取状态，不存在则按新调查员默认值建一条 */
    public GxStatus ensureStatus(String username) {
        String name = requireUser(username);
        GxStatus st = statusMapper.selectById(name);
        if (st == null) {
            st = new GxStatus();
            st.setUsername(name);
            st.setErosion(5);
            st.setBodyState("清醒");
            st.setAnchors(2);
            st.setCoins(300);
            st.setNote("");
            st.setSound(1);
            st.setDistortion(1);
            st.setUpdateTime(LocalDateTime.now());
            statusMapper.insert(st);
        }
        return st;
    }

    private GxStatus requireStatus(String username) {
        return ensureStatus(username);
    }

    /** 按侵蚀进度折算身体状态文案 */
    private String bodyStateOf(int erosion) {
        if (erosion < 10) return "清醒";
        if (erosion < 25) return "轻度侵蚀";
        if (erosion < 45) return "中度侵蚀";
        if (erosion < 70) return "深度侵蚀";
        if (erosion < 90) return "鬼化临界";
        return "严重鬼化";
    }

    /** 保存侵蚀并同步身体状态 */
    private void saveErosion(GxStatus st, int erosion) {
        int v = Math.max(0, Math.min(100, erosion));
        st.setErosion(v);
        st.setBodyState(bodyStateOf(v));
        st.setUpdateTime(LocalDateTime.now());
        statusMapper.updateById(st);
    }

    private void addCoin(String username, int delta) {
        GxStatus st = requireStatus(username);
        st.setCoins(Math.max(0, (st.getCoins() == null ? 0 : st.getCoins()) + delta));
        st.setUpdateTime(LocalDateTime.now());
        statusMapper.updateById(st);
    }

    private void writeRecord(String username, String type, String title, String detail) {
        try {
            GxRecord r = new GxRecord();
            r.setUsername(username);
            r.setType(type);
            r.setTitle(title);
            r.setDetail(detail == null ? "" : detail);
            r.setCreateTime(LocalDateTime.now());
            recordMapper.insert(r);
        } catch (Exception e) {
            log.warn("写个人记录失败: {}", e.getMessage());
        }
    }

    // ==========================================================
    //  一、搜索页
    // ==========================================================

    /** 档案搜索：关键词 + 分类过滤，记录搜索历史 */
    public Map<String, Object> search(String username, String keyword, String category, String sort) {
        LambdaQueryWrapper<GxCodex> qw = new LambdaQueryWrapper<>();
        // 仅上架/未归档的全局档案 + 当前用户的个人笔记
        qw.eq(GxCodex::getArchived, 0);
        qw.and(w -> w.isNull(GxCodex::getOwner)
                .or().eq(username != null && !username.isBlank(), GxCodex::getOwner, username));
        if (category != null && !category.isBlank() && CODEX_CATS.contains(category)) {
            qw.eq(GxCodex::getCategory, category);
        }
        if (keyword != null && !keyword.isBlank()) {
            String kw = keyword.trim();
            qw.and(w -> w.like(GxCodex::getTitle, kw)
                    .or().like(GxCodex::getCode, kw)
                    .or().like(GxCodex::getSummary, kw)
                    .or().like(GxCodex::getTags, kw));
        }
        String s = sort == null ? "" : sort.trim();
        if ("new".equals(s)) {
            qw.orderByDesc(GxCodex::getCreateTime).orderByDesc(GxCodex::getId);
        } else if ("risk".equals(s)) {
            qw.last("ORDER BY FIELD(risk_level,'S','A','B','C','D') ASC, view_count DESC, id DESC");
        } else {
            qw.orderByDesc(GxCodex::getViewCount).orderByAsc(GxCodex::getId);
        }
        List<GxCodex> list = codexMapper.selectList(qw);
        // 记录搜索历史（带真实结果数），失败不影响主流程
        if (username != null && !username.isBlank() && keyword != null && !keyword.isBlank()) {
            try {
                GxSearchHistory h = new GxSearchHistory();
                h.setUsername(username.trim());
                h.setKeyword(keyword.trim());
                h.setCategory(category == null ? "" : category);
                h.setResultCount(list.size());
                h.setCreateTime(LocalDateTime.now());
                searchHistoryMapper.insert(h);
            } catch (Exception e) {
                log.warn("记录搜索历史失败: {}", e.getMessage());
            }
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("list", list);
        data.put("total", list.size());
        return data;
    }

    /** 分类计数（搜索页快捷标签角标） */
    public Map<String, Long> categoryCounts(String username) {
        Map<String, Long> counts = new LinkedHashMap<>();
        for (String c : CODEX_CATS) counts.put(c, 0L);
        List<GxCodex> rows = codexMapper.selectList(new LambdaQueryWrapper<GxCodex>()
                .eq(GxCodex::getArchived, 0)
                .isNull(GxCodex::getOwner));
        for (GxCodex r : rows) {
            if (r.getCategory() != null) counts.merge(r.getCategory(), 1L, Long::sum);
        }
        if (username != null && !username.isBlank()) {
            List<GxCodex> mine = codexMapper.selectList(new LambdaQueryWrapper<GxCodex>()
                    .eq(GxCodex::getArchived, 0).eq(GxCodex::getOwner, username));
            for (GxCodex r : mine) {
                if (r.getCategory() != null) counts.merge(r.getCategory(), 1L, Long::sum);
            }
        }
        return counts;
    }

    /** 搜索历史 */
    public List<GxSearchHistory> searchHistory(String username, int limit) {
        String name = requireUser(username);
        return searchHistoryMapper.selectList(new LambdaQueryWrapper<GxSearchHistory>()
                .eq(GxSearchHistory::getUsername, name)
                .orderByDesc(GxSearchHistory::getCreateTime)
                .orderByDesc(GxSearchHistory::getId)
                .last("LIMIT " + Math.max(1, Math.min(limit, 50))));
    }

    /** 清除搜索历史（全部 或 单条） */
    @Transactional
    public void clearSearchHistory(String username, Long id) {
        String name = requireUser(username);
        LambdaQueryWrapper<GxSearchHistory> qw = new LambdaQueryWrapper<GxSearchHistory>()
                .eq(GxSearchHistory::getUsername, name);
        if (id != null) qw.eq(GxSearchHistory::getId, id);
        searchHistoryMapper.delete(qw);
    }

    /** 档案详情（浏览量 +1） */
    public GxCodex codexDetail(Long id) {
        GxCodex item = codexMapper.selectById(id);
        if (item == null) throw new IllegalArgumentException("档案不存在");
        codexMapper.update(null, new UpdateWrapper<GxCodex>()
                .setSql("view_count = view_count + 1").eq("id", id));
        item.setViewCount((item.getViewCount() == null ? 0L : item.getViewCount()) + 1);
        return item;
    }

    // ==========================================================
    //  二、任务页
    // ==========================================================

    /**
     * 探索页（gx_realm）关联的委托 id 集合。
     * 这些委托只是「探索鬼域」进入副本的载体（gx_realm.commission_id 指向它们），
     * 属于探索页的事件，**不在委托页展示**：委托列表 / 等级计数 / 委托历史都要排除。
     */
    private Set<Long> realmLinkedCommissionIds() {
        return realmMapper.selectList(new LambdaQueryWrapper<GxRealm>()
                        .select(GxRealm::getCommissionId)
                        .isNotNull(GxRealm::getCommissionId)).stream()
                .map(GxRealm::getCommissionId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
    }

    /** 委托列表（按危险等级筛选），附带我的进行中状态；探索鬼域事件不计入委托 */
    public Map<String, Object> commissions(String username, String risk) {
        Set<Long> exploreIds = realmLinkedCommissionIds();
        LambdaQueryWrapper<GxCommission> qw = new LambdaQueryWrapper<GxCommission>()
                .eq(GxCommission::getStatus, 1);
        if (!exploreIds.isEmpty()) qw.notIn(GxCommission::getId, exploreIds);
        if (risk != null && !risk.isBlank() && RISK_ORDER.contains(risk)) {
            qw.eq(GxCommission::getRiskLevel, risk);
        }
        qw.last("ORDER BY FIELD(risk_level,'S','A','B','C','D') ASC, id DESC");
        List<GxCommission> list = commissionMapper.selectList(qw);

        Set<Long> ongoing = new HashSet<>();
        if (username != null && !username.isBlank()) {
            List<GxUserCommission> mine = userCommissionMapper.selectList(
                    new LambdaQueryWrapper<GxUserCommission>()
                            .eq(GxUserCommission::getUsername, username)
                            .eq(GxUserCommission::getOutcome, "进行中"));
            ongoing = mine.stream().map(GxUserCommission::getCommissionId)
                    .filter(id -> id != null && !exploreIds.contains(id))
                    .collect(Collectors.toSet());
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("list", list);
        data.put("ongoingIds", ongoing);
        return data;
    }

    /** 危险等级计数（只统计真正的委托，排除探索鬼域关联的委托） */
    public Map<String, Long> riskCounts() {
        Map<String, Long> counts = new LinkedHashMap<>();
        for (String r : RISK_ORDER) counts.put(r, 0L);
        Set<Long> exploreIds = realmLinkedCommissionIds();
        LambdaQueryWrapper<GxCommission> qw = new LambdaQueryWrapper<GxCommission>()
                .eq(GxCommission::getStatus, 1);
        if (!exploreIds.isEmpty()) qw.notIn(GxCommission::getId, exploreIds);
        List<GxCommission> rows = commissionMapper.selectList(qw);
        for (GxCommission c : rows) {
            if (c.getRiskLevel() != null) counts.merge(c.getRiskLevel(), 1L, Long::sum);
        }
        return counts;
    }

    /** 委托卷宗详情 */
    public GxCommission commissionDetail(Long id) {
        GxCommission c = commissionMapper.selectById(id);
        if (c == null) throw new IllegalArgumentException("委托不存在");
        return c;
    }

    /** 接取委托：写入进行中记录，小幅增加侵蚀（ tentative  exposures ） */
    @Transactional
    public Map<String, Object> acceptCommission(String username, Long commissionId) {
        String name = requireUser(username);
        GxCommission c = commissionMapper.selectById(commissionId);
        if (c == null || (c.getStatus() != null && c.getStatus() != 1)) {
            throw new IllegalArgumentException("委托不存在或已下架");
        }
        Long dup = userCommissionMapper.selectCount(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, name)
                .eq(GxUserCommission::getCommissionId, commissionId)
                .eq(GxUserCommission::getOutcome, "进行中"));
        if (dup != null && dup > 0) throw new IllegalArgumentException("此委托已在手");

        GxUserCommission rec = new GxUserCommission();
        rec.setUsername(name);
        rec.setCommissionId(commissionId);
        rec.setTitle(c.getTitle());
        rec.setLocation(c.getLocation());
        rec.setRiskLevel(c.getRiskLevel());
        rec.setOutcome("进行中");
        rec.setCreateTime(LocalDateTime.now());
        userCommissionMapper.insert(rec);

        writeRecord(name, "行动", "接取委托：" + c.getTitle(), c.getLocation() + " · 危险等级 " + c.getRiskLevel());
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("recordId", rec.getId());
        data.put("outcome", "进行中");
        return data;
    }

    /** 完成/放弃委托：写入结局，结算侵蚀与诡币 */
    @Transactional
    public Map<String, Object> finishCommission(String username, Long commissionId, String outcome) {
        String name = requireUser(username);
        if (!List.of("收容成功", "撤离", "沦陷").contains(outcome)) {
            throw new IllegalArgumentException("结局不合法");
        }
        GxUserCommission rec = userCommissionMapper.selectOne(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, name)
                .eq(GxUserCommission::getCommissionId, commissionId)
                .eq(GxUserCommission::getOutcome, "进行中")
                .orderByDesc(GxUserCommission::getId).last("LIMIT 1"));
        if (rec == null) throw new IllegalArgumentException("没有进行中的此委托");
        GxCommission c = commissionMapper.selectById(commissionId);

        rec.setOutcome(outcome);
        rec.setFinishTime(LocalDateTime.now());
        userCommissionMapper.updateById(rec);

        GxStatus st = requireStatus(name);
        int deltaErosion = switch (outcome) {
            case "收容成功" -> 4;
            case "撤离" -> 2;
            default -> 18; // 沦陷：侵蚀大幅上升
        };
        saveErosion(st, (st.getErosion() == null ? 0 : st.getErosion()) + deltaErosion);

        int coinDelta = 0;
        if ("收容成功".equals(outcome) && c != null && c.getRewardCoins() != null) {
            coinDelta = c.getRewardCoins();
            addCoin(name, coinDelta);
        }
        writeRecord(name, "行动", "委托结局：" + outcome + " · " + rec.getTitle(),
                outcome.equals("沦陷") ? "侵蚀大幅上升，需立即压制" : "任务已归档");

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("outcome", outcome);
        data.put("erosionDelta", deltaErosion);
        data.put("coinDelta", coinDelta);
        data.put("erosion", st.getErosion());
        return data;
    }

    /** 我的委托历史（全部结局）：排除探索鬼域事件（探索记录只在探索页体现） */
    public List<GxUserCommission> commissionHistory(String username) {
        String name = requireUser(username);
        Set<Long> exploreIds = realmLinkedCommissionIds();
        List<GxUserCommission> rows = userCommissionMapper.selectList(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, name)
                .orderByDesc(GxUserCommission::getCreateTime)
                .orderByDesc(GxUserCommission::getId)
                .last("LIMIT 200"));
        return rows.stream()
                .filter(r -> r.getCommissionId() == null || !exploreIds.contains(r.getCommissionId()))
                .limit(50)
                .collect(Collectors.toList());
    }

    // ==========================================================
    //  三、诡物页
    // ==========================================================

    public Map<String, Object> relics(String username) {
        String name = requireUser(username);
        List<GxRelic> all = relicMapper.selectList(new LambdaQueryWrapper<GxRelic>()
                .eq(GxRelic::getUsername, name).orderByDesc(GxRelic::getId));
        List<GxRelic> active = all.stream().filter(r -> "驾驭".equals(r.getState())).collect(Collectors.toList());
        List<GxRelic> warehouse = all.stream().filter(r -> !"驾驭".equals(r.getState())).collect(Collectors.toList());

        Map<String, Object> balance = balanceOf(name);
        String balState = (String) balance.get("state");
        boolean danger = "失控".equals(balState) || "临界".equals(balState);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("active", active);
        data.put("warehouse", warehouse);
        data.put("capacity", RELIC_CAPACITY);
        data.put("used", warehouse.size());
        data.put("full", warehouse.size() >= RELIC_CAPACITY);
        data.put("maxActive", MAX_ACTIVE_RELIC);
        data.put("balance", balance);
        data.put("conflict", danger);
        return data;
    }

    /** 驾驭切换：新增一件驾驭（多诡制衡），最多 MAX_ACTIVE_RELIC 件；已满时最旧的一件自动封存 */
    @Transactional
    public Map<String, Object> switchRelic(String username, Long relicId) {
        String name = requireUser(username);
        GxRelic target = relicMapper.selectById(relicId);
        if (target == null || !name.equals(target.getUsername())) throw new IllegalArgumentException("诡物不存在");
        if ("驾驭".equals(target.getState())) throw new IllegalArgumentException("此诡物已在驾驭中");

        List<GxRelic> active = relicMapper.selectList(new LambdaQueryWrapper<GxRelic>()
                .eq(GxRelic::getUsername, name).eq(GxRelic::getState, "驾驭")
                .orderByAsc(GxRelic::getId));
        int evicted = 0;
        if (active.size() >= MAX_ACTIVE_RELIC) {
            GxRelic oldest = active.get(0);
            oldest.setState("封存");
            relicMapper.updateById(oldest);
            evicted = 1;
        }
        target.setState("驾驭");
        relicMapper.updateById(target);

        // 驾驭后按新的灵异平衡结算一次侵蚀增速
        Map<String, Object> bal = balanceOf(name);
        int add = (Integer) bal.get("growthPerTurn");
        if (add > 0) applyErosion(name, add);
        writeRecord(name, "行动", "驾驭：" + target.getName(),
                "平衡 " + bal.get("state") + " · 侵蚀 +" + add + (evicted > 0 ? "（最旧诡物自动封存）" : ""));

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("state", "驾驭");
        data.put("erosionAdd", add);
        data.put("balance", bal.get("state"));
        return data;
    }

    /** 临时封存 / 存入仓库 */
    @Transactional
    public Map<String, Object> storeRelic(String username, Long relicId, String state) {
        String name = requireUser(username);
        if (!List.of("封存", "仓库").contains(state)) throw new IllegalArgumentException("状态不合法");
        GxRelic r = relicMapper.selectById(relicId);
        if (r == null || !name.equals(r.getUsername())) throw new IllegalArgumentException("诡物不存在");
        if ("仓库".equals(state) && !"仓库".equals(r.getState())) {
            long cnt = relicMapper.selectCount(new LambdaQueryWrapper<GxRelic>()
                    .eq(GxRelic::getUsername, name).eq(GxRelic::getState, "仓库"));
            if (cnt >= RELIC_CAPACITY) throw new IllegalArgumentException("仓库已满（" + cnt + "/" + RELIC_CAPACITY + "）");
        }
        r.setState(state);
        relicMapper.updateById(r);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("state", state);
        return data;
    }

    /** 诡物规则详情 */
    public GxRelic relicDetail(String username, Long relicId) {
        GxRelic r = relicMapper.selectById(relicId);
        if (r == null || !username.equals(r.getUsername())) throw new IllegalArgumentException("诡物不存在");
        return r;
    }

    private int erosionOfRate(String rate) {
        if (rate == null) return 0;
        return switch (rate) {
            case "极高" -> 5;
            case "高" -> 3;
            case "中" -> 1;
            default -> 0;
        };
    }

    // ==========================================================
    //  三·附 探索鬼域：三分区目录 / 鬼当铺交易
    // ==========================================================

    /**
     * 探索页总览：按三个分区返回鬼域目录、鬼当铺所求清单、我的交易记录。
     * 每个鬼域附带 attempt/cleared（是否曾进入/契约收服），由委托历史推导。
     */
    public Map<String, Object> realmsOverview(String username) {
        String name = requireUser(username);
        GxStatus st = ensureStatus(name);

        List<GxRealm> all = realmMapper.selectList(new LambdaQueryWrapper<GxRealm>()
                .eq(GxRealm::getStatus, 1)
                .orderByAsc(GxRealm::getZone).orderByAsc(GxRealm::getSort).orderByAsc(GxRealm::getId));

        // 已完成/进行中的委托标题集合：用于标记"已探索/已契约收服"
        List<GxUserCommission> ucs = userCommissionMapper.selectList(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, name));
        Map<Long, String> commissionOutcome = new HashMap<>();
        for (GxUserCommission uc : ucs) {
            if (uc.getCommissionId() != null) {
                String prev = commissionOutcome.get(uc.getCommissionId());
                // 优先级：收容成功/驾驭成功 > 进行中 > 撤离/沦陷
                if (prev == null || "撤离".equals(prev) || "沦陷".equals(prev)) {
                    commissionOutcome.put(uc.getCommissionId(), uc.getOutcome());
                }
            }
        }
        // 已驾驭诡异对应的鬼域（契约已收服）
        Set<String> tamedKeys = tamedMapper.selectList(new LambdaQueryWrapper<GxTamed>()
                        .eq(GxTamed::getUsername, name)).stream()
                .map(GxTamed::getGhostKey).filter(k -> k != null && !k.isBlank())
                .collect(Collectors.toSet());

        // 为鬼域补充展示字段（code 映射 domain key 前缀）
        List<Map<String, Object>> explore = new ArrayList<>();
        List<Map<String, Object>> pawn = new ArrayList<>();
        List<Map<String, Object>> taboo = new ArrayList<>();
        for (GxRealm r : all) {
            Map<String, Object> m = realmToMap(r);
            String outcome = r.getCommissionId() == null ? null : commissionOutcome.get(r.getCommissionId());
            m.put("attempted", outcome != null && !"沦陷".equals(outcome));
            m.put("cleared", "收容成功".equals(outcome) || "驾驭成功".equals(outcome));
            // 契约收服状态：由对应 domain key（委托映射）判定
            String key = GxRealmKeys.keyForRealm(r);
            m.put("contracted", tamedKeys.contains(key));
            if ("pawn".equals(r.getZone())) pawn.add(m);
            else if ("taboo".equals(r.getZone())) taboo.add(m);
            else explore.add(m);
        }

        // 鬼当铺所求清单（含"任务难度随价值匹配"提示）
        List<GxPawnWish> wishes = pawnWishMapper.selectList(new LambdaQueryWrapper<GxPawnWish>()
                .orderByAsc(GxPawnWish::getSort).orderByAsc(GxPawnWish::getId));
        List<Map<String, Object>> wishList = wishes.stream().map(this::wishToMap).collect(Collectors.toList());

        // 我的交易记录
        List<GxPawnTrade> trades = pawnTradeMapper.selectList(new LambdaQueryWrapper<GxPawnTrade>()
                .eq(GxPawnTrade::getUsername, name)
                .orderByDesc(GxPawnTrade::getId));
        List<Map<String, Object>> tradeList = trades.stream().map(this::tradeToMap).collect(Collectors.toList());

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("explore", explore);
        data.put("pawn", pawn);
        data.put("taboo", taboo);
        data.put("wishes", wishList);
        data.put("trades", tradeList);
        // 进行中的委托 id：前端"进入探索"时据此判断是否需要先接取
        List<Long> ongoingIds = ucs.stream()
                .filter(uc -> "进行中".equals(uc.getOutcome()) && uc.getCommissionId() != null)
                .map(GxUserCommission::getCommissionId).distinct().collect(Collectors.toList());
        data.put("ongoingCommissionIds", ongoingIds);
        data.put("coins", st.getCoins() == null ? 0 : st.getCoins());
        data.put("erosion", st.getErosion() == null ? 0 : st.getErosion());
        return data;
    }

    /** 提出所求：按所求之物的价值开出对等难度的任务，生成一张待履约交易单 */
    @Transactional
    public Map<String, Object> pawnRequest(String username, String wishCode) {
        String name = requireUser(username);
        if (wishCode == null || wishCode.isBlank()) throw new IllegalArgumentException("请选择所求之物");
        GxPawnWish wish = pawnWishMapper.selectOne(new LambdaQueryWrapper<GxPawnWish>()
                .eq(GxPawnWish::getCode, wishCode));
        if (wish == null) throw new IllegalArgumentException("鬼当铺没有这件东西");

        // 同一所求不可同时存在多张待履约单
        Long dup = pawnTradeMapper.selectCount(new LambdaQueryWrapper<GxPawnTrade>()
                .eq(GxPawnTrade::getUsername, name)
                .eq(GxPawnTrade::getWishCode, wishCode)
                .eq(GxPawnTrade::getStatus, "待履约"));
        if (dup != null && dup > 0) throw new IllegalArgumentException("这笔交易尚待履约，先完成后再提所求");

        GxStatus st = ensureStatus(name);
        int coins = st.getCoins() == null ? 0 : st.getCoins();
        int cost = wish.getCoinCost() == null ? 0 : wish.getCoinCost();
        if (coins < cost) throw new IllegalArgumentException("诡币不足：这笔交易需先付 " + cost + " 诡币定金");

        GxPawnTrade t = new GxPawnTrade();
        t.setUsername(name);
        t.setWishCode(wish.getCode());
        t.setWishName(wish.getName());
        t.setCategory(wish.getCategory());
        t.setValueLevel(wish.getValueLevel());
        t.setIcon(wish.getIcon());
        t.setTaskTitle(wish.getTaskTitle());
        t.setTaskDesc(wish.getTaskDesc());
        t.setTaskRisk(wish.getTaskRisk());
        t.setCoinCost(cost);
        t.setErosionCost(wish.getErosionCost());
        t.setDefaultErosion(wish.getDefaultErosion());
        t.setReward(wish.getReward());
        t.setStatus("待履约");
        t.setCreateTime(LocalDateTime.now());
        pawnTradeMapper.insert(t);

        // 支付定金（鬼当铺先收钱，不存在善意）
        addCoin(name, -cost);
        writeRecord(name, "行动", "与鬼当铺达成交易：" + wish.getName(),
                "对等任务「" + wish.getTaskTitle() + "」· 难度 " + wish.getTaskRisk() + " · 付定金 " + cost + " 诡币");

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("trade", tradeToMap(t));
        data.put("coins", requireStatus(name).getCoins());
        return data;
    }

    /** 履约结算：完成则付侵蚀代价换所求；违约则承受更重的侵蚀反噬 */
    @Transactional
    public Map<String, Object> pawnSettle(String username, Long tradeId, boolean complete) {
        String name = requireUser(username);
        if (tradeId == null) throw new IllegalArgumentException("缺少交易编号");
        GxPawnTrade t = pawnTradeMapper.selectById(tradeId);
        if (t == null || !name.equals(t.getUsername())) throw new IllegalArgumentException("交易记录不存在");
        if (!"待履约".equals(t.getStatus())) throw new IllegalArgumentException("这笔交易已经结算过了");

        int erosionDelta;
        String status;
        String detail;
        String granted = "";
        if (complete) {
            erosionDelta = t.getErosionCost() == null ? 2 : t.getErosionCost();
            status = "已完成";
            // 价值越高回报越丰厚：完成返还一笔诡币（含定金补偿），并给所求
            int payback = (t.getCoinCost() == null ? 0 : t.getCoinCost()) * 2;
            if (payback > 0) addCoin(name, payback);
            // 关键：把所求之物真实入库/写入档案，效用此后在驾驭、侵蚀、档案中真实生效
            granted = grantPawnReward(name, t);
            detail = "履约完成，取得「" + t.getWishName() + "」：" + granted
                    + "；侵蚀 +" + erosionDelta + "%。鬼当铺从不吃亏，你也付出了代价。";
            writeRecord(name, "历程", "完成鬼当铺交易：" + t.getWishName(),
                    "任务「" + t.getTaskTitle() + "」完成 · " + granted + " · 侵蚀 +" + erosionDelta + "%");
        } else {
            erosionDelta = t.getDefaultErosion() == null ? 10 : t.getDefaultErosion();
            status = "已违约";
            detail = "违约反噬：侵蚀大幅上升 +" + erosionDelta + "%，定金不退。与鬼交易，逃不掉。";
            writeRecord(name, "危机", "鬼当铺交易违约：" + t.getWishName(),
                    "侵蚀 +" + erosionDelta + "%（违约）· 定金 " + (t.getCoinCost() == null ? 0 : t.getCoinCost()) + " 诡币损失");
        }
        int after = applyErosion(name, erosionDelta);
        t.setStatus(status);
        t.setFinishTime(LocalDateTime.now());
        pawnTradeMapper.updateById(t);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("status", status);
        data.put("detail", detail);
        data.put("erosionDelta", erosionDelta);
        data.put("erosion", after);
        data.put("coins", requireStatus(name).getCoins());
        data.put("trade", tradeToMap(t));
        if (!granted.isEmpty()) data.put("granted", granted);
        return data;
    }

    /**
     * 鬼当铺履约：把所求之物真实入库/写入，效用此后在玩法中真实生效。
     * W-01 鬼墨 -> 驭鬼辅助道具（驾驭 +25% 成功率 / 反噬 -12）
     * W-02 线索 -> 个人档案（案件类）
     * W-03 契约契机 -> 驭鬼辅助道具（一次性 +40% 成功率）
     * W-04 研究手稿 -> 永久增益道具（侵蚀增速 -2/回合）
     * 返回一段"实际获得了什么"的文案。
     */
    private String grantPawnReward(String username, GxPawnTrade t) {
        String code = t.getWishCode() == null ? "" : t.getWishCode();
        switch (code) {
            case "W-01": {
                grantSupplyItem(username, "鬼当铺·镇魂鬼墨", "驭鬼辅助", 1);
                return "仓库 +镇魂鬼墨×1（驾驭时成功率 +25%、反噬 -12）";
            }
            case "W-02": {
                grantClueCodex(username, t);
                return "档案 +失踪者线索（已归档到你的案件档案）";
            }
            case "W-03": {
                grantSupplyItem(username, "驭鬼契机", "驭鬼辅助", 1);
                return "仓库 +驭鬼契机×1（下次驾驭一次性成功率 +40%）";
            }
            case "W-04": {
                grantSupplyItem(username, "王小明·研究手稿", "永久增益", 1);
                return "仓库 +王小明手稿（永久压制侵蚀增速，每回合 -2）";
            }
            default:
                return t.getReward() == null ? "所求已入账" : t.getReward();
        }
    }

    /** 按物资名发放到仓库（幂等累加），优先复用 gx_supply 中的 id，找不到则用负数 id 独立存放 */
    private void grantSupplyItem(String username, String itemName, String category, int qty) {
        GxSupply supply = supplyMapper.selectOne(new LambdaQueryWrapper<GxSupply>()
                .eq(GxSupply::getName, itemName));
        long supplyId = supply != null ? supply.getId() : -Math.abs(itemName.hashCode());
        String icon = supply != null ? supply.getIcon() : "📦";
        GxInventory inv = inventoryMapper.selectOne(new LambdaQueryWrapper<GxInventory>()
                .eq(GxInventory::getUsername, username).eq(GxInventory::getSupplyId, supplyId));
        if (inv == null) {
            inv = new GxInventory();
            inv.setUsername(username);
            inv.setSupplyId(supplyId);
            inv.setName(itemName);
            inv.setCategory(category);
            inv.setIcon(icon);
            inv.setQuantity(qty);
            inventoryMapper.insert(inv);
        } else {
            inv.setCategory(category);
            inv.setQuantity((inv.getQuantity() == null ? 0 : inv.getQuantity()) + qty);
            inventoryMapper.updateById(inv);
        }
    }

    /** 把失踪者线索写入个人档案（幂等，按 owner+code 判重） */
    private void grantClueCodex(String username, GxPawnTrade t) {
        String code = "GX-CLUE-" + username;
        if (codexMapper.selectCount(new LambdaQueryWrapper<GxCodex>()
                .eq(GxCodex::getOwner, username).eq(GxCodex::getCode, code)) > 0) return;
        GxCodex c = new GxCodex();
        c.setCode(code);
        c.setTitle("失踪者下落 · 鬼当铺情报");
        c.setCategory("案件");
        c.setRiskLevel("C");
        c.setIcon(t.getIcon() == null ? "🔎" : t.getIcon());
        c.setSummary("鬼当铺交易所得：某位失踪住户最后出现的时间与地点。");
        c.setContent("线索来源：鬼当铺，以对等任务换来。\n" + t.getTaskDesc()
                + "\n\n这是鬼当铺交付的情报，真假需自行甄别——与鬼交易，从不附带善意。");
        c.setTags("鬼当铺,线索,失踪者");
        c.setStarred(1);
        c.setArchived(0);
        c.setOwner(username);
        c.setViewCount(0L);
        c.setCreateTime(LocalDateTime.now());
        c.setUpdateTime(LocalDateTime.now());
        codexMapper.insert(c);
    }

    private Map<String, Object> realmToMap(GxRealm r) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", r.getId());
        m.put("code", r.getCode());
        m.put("name", r.getName());
        m.put("zone", r.getZone());
        m.put("riskLevel", r.getRiskLevel());
        m.put("icon", r.getIcon());
        m.put("location", r.getLocation());
        m.put("ghostDesc", r.getGhostDesc());
        m.put("ghostCount", r.getGhostCount());
        m.put("intro", r.getIntro());
        m.put("ruleHint", r.getRuleHint());
        m.put("contractHint", r.getContractHint());
        m.put("rewardDesc", r.getRewardDesc());
        m.put("alias", r.getAlias());
        m.put("category", r.getCategory());
        m.put("survivalRate", r.getSurvivalRate());
        m.put("rewards", r.getRewards());
        m.put("danger", r.getDanger());
        m.put("commissionId", r.getCommissionId());
        m.put("sort", r.getSort());
        return m;
    }

    private Map<String, Object> wishToMap(GxPawnWish w) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("code", w.getCode());
        m.put("name", w.getName());
        m.put("category", w.getCategory());
        m.put("valueLevel", w.getValueLevel());
        m.put("icon", w.getIcon());
        m.put("description", w.getDescription());
        m.put("taskTitle", w.getTaskTitle());
        m.put("taskDesc", w.getTaskDesc());
        m.put("taskRisk", w.getTaskRisk());
        m.put("coinCost", w.getCoinCost());
        m.put("erosionCost", w.getErosionCost());
        m.put("defaultErosion", w.getDefaultErosion());
        m.put("reward", w.getReward());
        m.put("effectDesc", pawnEffectDesc(w.getCode()));
        return m;
    }

    /** 所求之物的真实效用说明（与 grantPawnReward / 驾驭逻辑保持一致），供前端展示 */
    public static String pawnEffectDesc(String code) {
        if (code == null) return "";
        switch (code) {
            case "W-01": return "仓库获得驭鬼辅助「镇魂鬼墨」；驾驭时消耗 1 锭，成功率 +25%、失败反噬减免 12 点。";
            case "W-02": return "写入个人案件档案「失踪者下落」（GX-CLUE），记录最后出现的时间与地点，可随时查阅。";
            case "W-03": return "仓库获得驭鬼辅助「驭鬼契机」；下次驾驭消耗，成功率 +40%、反噬减免 18 点，仅此一次（封顶 90%）。";
            case "W-04": return "仓库常驻「王小明·研究手稿」（不消耗）；灵异平衡每回合侵蚀增速 -2 点，永久生效。";
            default: return "";
        }
    }

    private Map<String, Object> tradeToMap(GxPawnTrade t) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", t.getId());
        m.put("wishCode", t.getWishCode());
        m.put("wishName", t.getWishName());
        m.put("category", t.getCategory());
        m.put("valueLevel", t.getValueLevel());
        m.put("icon", t.getIcon());
        m.put("taskTitle", t.getTaskTitle());
        m.put("taskDesc", t.getTaskDesc());
        m.put("taskRisk", t.getTaskRisk());
        m.put("coinCost", t.getCoinCost());
        m.put("erosionCost", t.getErosionCost());
        m.put("defaultErosion", t.getDefaultErosion());
        m.put("reward", t.getReward());
        m.put("status", t.getStatus());
        m.put("createTime", t.getCreateTime());
        m.put("finishTime", t.getFinishTime());
        return m;
    }

    // ==========================================================
    //  三·补 驭诡：驾驭诡异 / 使用力量 / 拼图制衡
    // ==========================================================

    /** 驾驭成功率上限：无论多少加成，永远保留失败的可能 */
    private static final int TAME_RATE_CAP = 90;
    /** 侵蚀增速档位（由低到高），使用力量会逐档升级 */
    private static final List<String> RATE_LADDER = List.of("极低", "低", "中", "高", "极高");
    /** 相对属性拼图对：凑齐一对中的两属性即可点亮一格，抵消侵蚀增速 */
    private static final List<Set<String>> PUZZLE_PAIRS = List.of(
            Set.of("火", "影"), Set.of("时", "梦"), Set.of("血", "雾"));

    /** 驾驭诡异的侵蚀增速折算值（比诡物更凶） */
    private int tamedErosionOfRate(String rate) {
        if (rate == null) return 0;
        return switch (rate) {
            case "极高" -> 6;
            case "高" -> 4;
            case "中" -> 2;
            case "低" -> 1;
            default -> 0;
        };
    }

    /** 危险等级 -> 驾驭失败反噬 / 成功代价基数 */
    private int riskWeight(String risk) {
        if (risk == null) return 14;
        return switch (risk) {
            case "S" -> 30;
            case "A+" -> 27;
            case "A" -> 24;
            case "B" -> 18;
            case "C" -> 14;
            default -> 10;
        };
    }

    /** 下一侵蚀增速档位（封顶"极高"） */
    private String nextRate(String rate) {
        int i = RATE_LADDER.indexOf(rate);
        if (i < 0) i = 0;
        return RATE_LADDER.get(Math.min(RATE_LADDER.size() - 1, i + 1));
    }

    /** 当前已点亮的拼图数（0-3）与每对明细，基于"驾驭中"的诡异属性 */
    @SuppressWarnings("unchecked")
    public Map<String, Object> puzzleOf(String username) {
        String name = requireUser(username);
        List<GxTamed> active = tamedMapper.selectList(new LambdaQueryWrapper<GxTamed>()
                .eq(GxTamed::getUsername, name).eq(GxTamed::getState, "驾驭中"));
        Set<String> elements = active.stream().map(GxTamed::getElement)
                .filter(e -> e != null && !e.isBlank()).collect(Collectors.toSet());
        List<Map<String, Object>> pairs = new ArrayList<>();
        int done = 0;
        for (Set<String> p : PUZZLE_PAIRS) {
            boolean lit = elements.containsAll(p);
            if (lit) done++;
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("a", p.iterator().next());
            List<String> pl = new ArrayList<>(p);
            m.put("b", pl.get(1));
            m.put("elements", new ArrayList<>(p));
            m.put("lit", lit);
            pairs.add(m);
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("done", done);
        data.put("total", PUZZLE_PAIRS.size());
        data.put("pairs", pairs);
        data.put("complete", done == PUZZLE_PAIRS.size());
        return data;
    }

    /** 驭诡页数据：驾驭列表、拼图、可消耗辅助道具、成功率预览 */
    public Map<String, Object> tamedList(String username) {
        String name = requireUser(username);
        List<GxTamed> all = tamedMapper.selectList(new LambdaQueryWrapper<GxTamed>()
                .eq(GxTamed::getUsername, name).orderByDesc(GxTamed::getId));
        List<GxTamed> active = all.stream().filter(t -> "驾驭中".equals(t.getState())).collect(Collectors.toList());
        List<GxTamed> sealed = all.stream().filter(t -> !"驾驭中".equals(t.getState())).collect(Collectors.toList());

        // 仓库里的驭鬼辅助道具（驾驭时可消耗）
        List<GxInventory> assists = inventoryMapper.selectList(new LambdaQueryWrapper<GxInventory>()
                .eq(GxInventory::getUsername, name).eq(GxInventory::getCategory, "驭鬼辅助")
                .orderByAsc(GxInventory::getId));

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("active", active);
        data.put("sealed", sealed);
        data.put("puzzle", puzzleOf(name));
        data.put("assists", assists);
        data.put("maxActive", MAX_ACTIVE_TAMED);
        Map<String, Object> balance = balanceOf(name);
        data.put("balance", balance);
        return data;
    }

    /**
     * 驾驭判定：破译规则后的一次独立豪赌。
     * 成功率 = 目录基础率 + 辅助道具加成 + 拼图加成 - 高侵蚀惩罚，封顶 TAME_RATE_CAP。
     * 成功产出驾驭诡异；失败则按危险等级反噬侵蚀，可被镇魂道具削减。
     *
     * @param assistIds 仓库中"驭鬼辅助"道具的 inventory id 列表，可为空
     */
    @Transactional
    @SuppressWarnings("unchecked")
    public Map<String, Object> tameGhost(String username, String domainKey, List<Long> assistIds) {
        String name = requireUser(username);
        com.fenglin.springboottest.domain.GxTameCatalog.Ghost ghost =
                com.fenglin.springboottest.domain.GxTameCatalog.get(domainKey);

        // 防止重复驾驭同一只诡异
        Long dup = tamedMapper.selectCount(new LambdaQueryWrapper<GxTamed>()
                .eq(GxTamed::getUsername, name).eq(GxTamed::getName, ghost.name));
        if (dup != null && dup > 0) throw new IllegalArgumentException("这只诡异已被你驾驭，不可重复驾驭");

        // 同时驾驭上限（驾驭中状态），达到上限须先封存
        Long activeCnt = tamedMapper.selectCount(new LambdaQueryWrapper<GxTamed>()
                .eq(GxTamed::getUsername, name).eq(GxTamed::getState, "驾驭中"));
        if (activeCnt != null && activeCnt >= MAX_ACTIVE_TAMED) {
            throw new IllegalArgumentException("同时驾驭的诡异已达上限（" + MAX_ACTIVE_TAMED + " 只），请先封存一只再驾驭新的诡异");
        }

        // 消耗辅助道具，累计成功率加成与反噬减免
        int assistBonus = 0, mitigation = 0;
        StringBuilder used = new StringBuilder();
        if (assistIds != null) {
            for (Long id : assistIds) {
                if (id == null) continue;
                GxInventory inv = inventoryMapper.selectById(id);
                if (inv == null || !name.equals(inv.getUsername())) continue;
                if (!"驭鬼辅助".equals(inv.getCategory()) || inv.getQuantity() == null || inv.getQuantity() <= 0) continue;
                String nm = inv.getName() == null ? "" : inv.getName();
                if (nm.contains("稳定器")) { assistBonus += 18; mitigation += 8; }
                else if (nm.contains("鬼墨")) { assistBonus += 25; mitigation += 12; }
                else if (nm.contains("契机")) { assistBonus += 40; mitigation += 18; }
                else continue;
                inv.setQuantity(inv.getQuantity() - 1);
                inventoryMapper.updateById(inv);
                if (used.length() > 0) used.append("、");
                used.append(nm);
            }
        }

        Map<String, Object> puzzle = puzzleOf(name);
        int puzzleDone = (Integer) puzzle.get("done");
        int erosion = currentErosion(name);
        int penalty = erosion >= 70 ? 12 : (erosion >= 45 ? 6 : 0);
        int rate = Math.max(5, Math.min(TAME_RATE_CAP,
                ghost.baseRate + assistBonus + puzzleDone * 5 - penalty));

        boolean success = RND.nextInt(100) < rate;
        int erosionDelta;
        String detail;
        if (success) {
            erosionDelta = Math.max(2, riskWeight(ghost.risk) / 3); // 成功也要付代价
            GxTamed t = new GxTamed();
            t.setUsername(name); t.setGhostKey(ghost.domainKey); t.setName(ghost.name);
            t.setElement(ghost.element); t.setRiskLevel(ghost.risk); t.setAbility(ghost.ability);
            t.setPassive(ghost.passive); t.setTaboo(ghost.taboo); t.setIcon(ghost.icon);
            t.setState("驾驭中"); t.setUseCount(0); t.setPowerLevel(1); t.setErosionRate("极低");
            t.setCreateTime(LocalDateTime.now());
            tamedMapper.insert(t);
            detail = "驾驭成功：诡异「" + ghost.name + "」（" + ghost.element + "）已归你驱使"
                    + (used.length() > 0 ? "，消耗「" + used + "」" : "") + "。";
            writeRecord(name, "历程", "驾驭诡异：" + ghost.name,
                    "成功率 " + rate + "% · 侵蚀 +" + erosionDelta + "%");
        } else {
            erosionDelta = Math.max(4, riskWeight(ghost.risk) - mitigation); // 失败反噬凶猛
            detail = "驾驭失败：诡异「" + ghost.name + "」反噬，侵蚀大幅上升"
                    + (used.length() > 0 ? "（「" + used + "」削减了部分反噬）" : "") + "。";
            writeRecord(name, "危机", "驾驭失控：" + ghost.name,
                    "成功率 " + rate + "% · 侵蚀 +" + erosionDelta + "%（失败）");
        }
        int after = applyErosion(name, erosionDelta);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("success", success);
        data.put("rate", rate);
        data.put("baseRate", ghost.baseRate);
        data.put("assistBonus", assistBonus);
        data.put("puzzleBonus", puzzleDone * 5);
        data.put("penalty", penalty);
        data.put("erosionDelta", erosionDelta);
        data.put("erosion", after);
        data.put("ghostName", ghost.name);
        data.put("message", detail);
        data.put("ghostified", after >= 100);
        return data;
    }

    /** 动用诡异力量：立即侵蚀 + 使用次数/熟练度上升 + 侵蚀增速升档（越用越快） */
    @Transactional
    public Map<String, Object> exertGhost(String username, Long tamedId) {
        String name = requireUser(username);
        GxTamed t = tamedMapper.selectById(tamedId);
        if (t == null || !name.equals(t.getUsername())) throw new IllegalArgumentException("诡异不存在");
        if (!"驾驭中".equals(t.getState())) throw new IllegalArgumentException("该诡异已被封存，无法动用力量");
        int uc = (t.getUseCount() == null ? 0 : t.getUseCount()) + 1;
        int lv = 1 + uc / 3;
        String prev = t.getErosionRate();
        String next = nextRate(prev);
        // 立即侵蚀随当前增速升级，形成"越用越快"的螺旋
        int immediate = 2 + tamedErosionOfRate(next);
        t.setUseCount(uc);
        t.setPowerLevel(lv);
        t.setErosionRate(next);
        tamedMapper.updateById(t);
        int after = applyErosion(name, immediate);
        String detail = "动用「" + t.getName() + "」的力量：侵蚀 +" + immediate
                + "%，侵蚀增速 " + prev + " → " + next + "（熟练度 " + lv + "）。";
        writeRecord(name, "危机", "动用诡异力量：" + t.getName(), detail);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("useCount", uc);
        data.put("powerLevel", lv);
        data.put("erosionRate", next);
        data.put("erosionDelta", immediate);
        data.put("erosion", after);
        data.put("message", detail);
        data.put("ghostified", after >= 100);
        return data;
    }

    /** 封存 / 唤醒已驾驭的诡异 */
    @Transactional
    public Map<String, Object> sealGhost(String username, Long tamedId, String state) {
        String name = requireUser(username);
        if (!List.of("驾驭中", "封存").contains(state)) throw new IllegalArgumentException("状态不合法");
        GxTamed t = tamedMapper.selectById(tamedId);
        if (t == null || !name.equals(t.getUsername())) throw new IllegalArgumentException("诡异不存在");
        t.setState(state);
        tamedMapper.updateById(t);
        writeRecord(name, "行动", (state.equals("封存") ? "封存" : "唤醒") + "诡异：" + t.getName(),
                "当前状态 " + state);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("state", state);
        data.put("balance", balanceOf(name));
        return data;
    }

    // ==========================================================
    //  四、档案页
    // ==========================================================

    /** 档案列表（按分类），含全局与我的 */
    public Map<String, Object> archives(String username, String category, String flag) {
        String name = requireUser(username);
        LambdaQueryWrapper<GxCodex> qw = new LambdaQueryWrapper<>();
        qw.and(w -> w.isNull(GxCodex::getOwner).or().eq(GxCodex::getOwner, name));
        if (category != null && !category.isBlank() && CODEX_CATS.contains(category)) {
            qw.eq(GxCodex::getCategory, category);
        }
        if ("starred".equals(flag)) qw.eq(GxCodex::getStarred, 1);
        else if ("archived".equals(flag)) qw.eq(GxCodex::getArchived, 1);
        else qw.eq(GxCodex::getArchived, 0);
        qw.orderByDesc(GxCodex::getStarred).orderByDesc(GxCodex::getId);
        List<GxCodex> list = codexMapper.selectList(qw);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("list", list);
        data.put("total", list.size());
        return data;
    }

    /** 新增笔记（归属当前用户） */
    public GxCodex addNote(String username, String title, String content, String tags, String riskLevel) {
        String name = requireUser(username);
        if (title == null || title.isBlank()) throw new IllegalArgumentException("笔记标题不能为空");
        GxCodex c = new GxCodex();
        c.setCode("BJ-" + System.currentTimeMillis());
        c.setTitle(title.trim());
        c.setCategory("笔记");
        c.setRiskLevel(riskLevel == null || riskLevel.isBlank() ? "D" : riskLevel);
        c.setIcon("📝");
        c.setSummary(content == null || content.length() <= 60 ? content : content.substring(0, 60));
        c.setContent(content);
        c.setTags(tags);
        c.setStarred(0);
        c.setArchived(0);
        c.setOwner(name);
        c.setViewCount(0L);
        c.setCreateTime(LocalDateTime.now());
        codexMapper.insert(c);
        return c;
    }

    /** 更新重点 / 归档标记 */
    public void markCodex(String username, Long id, String field, Integer value) {
        String name = requireUser(username);
        GxCodex c = codexMapper.selectById(id);
        if (c == null) throw new IllegalArgumentException("档案不存在");
        // 全局档案只允许标记重点，不允许归档（归档属个人整理）
        if ("archived".equals(field) && c.getOwner() != null && !name.equals(c.getOwner())) {
            throw new IllegalArgumentException("无权归档他人档案");
        }
        GxCodex upd = new GxCodex();
        upd.setId(id);
        if ("starred".equals(field)) upd.setStarred(value);
        else if ("archived".equals(field)) upd.setArchived(value);
        else throw new IllegalArgumentException("字段不合法");
        codexMapper.updateById(upd);
    }

    // ==========================================================
    //  五、据点页
    // ==========================================================

    public Map<String, Object> base(String username) {
        String name = requireUser(username);
        List<GxSupply> supplies = supplyMapper.selectList(new LambdaQueryWrapper<GxSupply>().orderByAsc(GxSupply::getId));
        List<GxInventory> inventory = inventoryMapper.selectList(new LambdaQueryWrapper<GxInventory>()
                .eq(GxInventory::getUsername, name).orderByAsc(GxInventory::getId));
        List<GxFacility> facilities = facilityMapper.selectList(new LambdaQueryWrapper<GxFacility>()
                .eq(GxFacility::getUsername, name).orderByAsc(GxFacility::getId));
        int reduce = facilities.stream().filter(f -> f.getInstalled() != null && f.getInstalled() == 1)
                .mapToInt(f -> f.getReduceValue() == null ? 0 : f.getReduceValue()).sum();
        int pollutionRisk = Math.max(0, 45 - reduce);
        GxStatus st = requireStatus(name);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("supplies", supplies);
        data.put("inventory", inventory);
        data.put("facilities", facilities);
        data.put("pollutionRisk", pollutionRisk);
        data.put("coins", st.getCoins());
        data.put("rest", restState(st));
        return data;
    }

    /** 购买物资：扣诡币、入仓库 */
    @Transactional
    public Map<String, Object> buySupply(String username, Long supplyId, int qty) {
        String name = requireUser(username);
        if (qty < 1 || qty > 99) throw new IllegalArgumentException("数量需在 1-99 之间");
        GxSupply s = supplyMapper.selectById(supplyId);
        if (s == null) throw new IllegalArgumentException("物资不存在");
        GxStatus st = requireStatus(name);
        int cost = (s.getPrice() == null ? 0 : s.getPrice()) * qty;
        if ((st.getCoins() == null ? 0 : st.getCoins()) < cost) throw new IllegalArgumentException("诡币不足");

        GxInventory inv = inventoryMapper.selectOne(new LambdaQueryWrapper<GxInventory>()
                .eq(GxInventory::getUsername, name).eq(GxInventory::getSupplyId, supplyId));
        if (inv == null) {
            inv = new GxInventory();
            inv.setUsername(name);
            inv.setSupplyId(supplyId);
            inv.setName(s.getName());
            inv.setCategory(s.getCategory());
            inv.setIcon(s.getIcon());
            inv.setQuantity(qty);
            inventoryMapper.insert(inv);
        } else {
            inv.setQuantity((inv.getQuantity() == null ? 0 : inv.getQuantity()) + qty);
            inventoryMapper.updateById(inv);
        }
        addCoin(name, -cost);
        writeRecord(name, "行动", "购买物资：" + s.getName() + " ×" + qty, "花费 " + cost + " 诡币");

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("cost", cost);
        data.put("coins", requireStatus(name).getCoins());
        return data;
    }

    /** 安装 / 拆除设施 */
    @Transactional
    public Map<String, Object> toggleFacility(String username, Long facilityId) {
        String name = requireUser(username);
        GxFacility f = facilityMapper.selectById(facilityId);
        if (f == null || !name.equals(f.getUsername())) throw new IllegalArgumentException("设施不存在");
        int next = (f.getInstalled() != null && f.getInstalled() == 1) ? 0 : 1;
        facilityMapper.update(null, new UpdateWrapper<GxFacility>()
                .set("installed", next).eq("id", facilityId));
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("installed", next);
        return data;
    }

    /** 休息状态：冷却由后端时间计算，前端只负责倒计时展示 */
    private Map<String, Object> restState(GxStatus st) {
        int cur = st.getErosion() == null ? 0 : st.getErosion();
        LocalDateTime now = LocalDateTime.now();
        long cooldownSeconds = 0;
        if (st.getLastRestTime() != null) {
            cooldownSeconds = Math.max(0, java.time.Duration.between(st.getLastRestTime(), now).toSeconds());
            cooldownSeconds = Math.max(0, REST_COOLDOWN_MINUTES * 60L - cooldownSeconds);
        }
        String reason = "可休息";
        if (cur >= REST_EROSION_LIMIT) reason = "侵蚀过高，休息无效";
        else if (cur <= 3) reason = "侵蚀处于极低水平";
        else if (cooldownSeconds > 0) reason = "休息冷却中";
        Map<String, Object> state = new LinkedHashMap<>();
        state.put("available", "可休息".equals(reason));
        state.put("reason", reason);
        state.put("erosionLimit", REST_EROSION_LIMIT);
        state.put("cooldownMinutes", REST_COOLDOWN_MINUTES);
        state.put("cooldownSeconds", cooldownSeconds);
        state.put("lastRestTime", st.getLastRestTime());
        state.put("erosionReduction", 6);
        return state;
    }

    /** 据点休息：仅能在侵蚀低于 70% 时使用，每次压制 6%，冷却 10 分钟 */
    @Transactional
    public Map<String, Object> rest(String username) {
        String name = requireUser(username);
        GxStatus st = requireStatus(name);
        int cur = st.getErosion() == null ? 0 : st.getErosion();
        if (cur >= REST_EROSION_LIMIT) throw new IllegalArgumentException("侵蚀过高（达到 70%），据点休息无效，请先使用压制药剂");
        if (cur <= 3) throw new IllegalArgumentException("侵蚀已处于极低水平，无需休息");
        if (st.getLastRestTime() != null && st.getLastRestTime().plusMinutes(REST_COOLDOWN_MINUTES).isAfter(LocalDateTime.now())) {
            throw new IllegalArgumentException("据点休息冷却中，请等待 10 分钟");
        }
        LocalDateTime now = LocalDateTime.now();
        st.setLastRestTime(now);
        saveErosion(st, Math.max(3, cur - 6));
        writeRecord(name, "行动", "据点休息", "侵蚀 " + cur + "% → " + st.getErosion() + "%（冷却 10 分钟，鬼化无法根除）");
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("erosion", st.getErosion());
        data.put("cooldownSeconds", REST_COOLDOWN_MINUTES * 60L);
        data.put("rest", restState(st));
        return data;
    }

    /** 使用仓库物资：药剂降侵蚀 / 锚点耗材补锚点 */
    @Transactional
    public Map<String, Object> useSupply(String username, Long inventoryId) {
        String name = requireUser(username);
        GxInventory inv = inventoryMapper.selectById(inventoryId);
        if (inv == null || !name.equals(inv.getUsername())) throw new IllegalArgumentException("物资不存在");
        if (inv.getQuantity() == null || inv.getQuantity() <= 0) throw new IllegalArgumentException("物资已用尽");
        GxStatus st = requireStatus(name);
        String category = inv.getCategory();
        String msg;
        if ("压制药剂".equals(category)) {
            int cut = inv.getName() != null && inv.getName().contains("强效") ? 12 : 5;
            saveErosion(st, (st.getErosion() == null ? 0 : st.getErosion()) - cut);
            msg = "压制侵蚀 -" + cut + "%";
        } else if ("意识锚点耗材".equals(category)) {
            st.setAnchors((st.getAnchors() == null ? 0 : st.getAnchors()) + 1);
            st.setUpdateTime(LocalDateTime.now());
            statusMapper.updateById(st);
            msg = "意识锚点 +1";
        } else {
            throw new IllegalArgumentException("该物资无需使用");
        }
        inv.setQuantity(inv.getQuantity() - 1);
        inventoryMapper.updateById(inv);
        writeRecord(name, "行动", "使用物资：" + inv.getName(), msg);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("msg", msg);
        data.put("erosion", st.getErosion());
        data.put("anchors", st.getAnchors());
        data.put("remain", inv.getQuantity());
        return data;
    }

    // ==========================================================
    //  六、状态页
    // ==========================================================

    public Map<String, Object> status(String username, int statLimit) {
        String name = requireUser(username);
        GxStatus st = ensureStatus(name);
        long activeRelics = relicMapper.selectCount(new LambdaQueryWrapper<GxRelic>()
                .eq(GxRelic::getUsername, name).eq(GxRelic::getState, "驾驭"));
        List<GxRecord> records = recordMapper.selectList(new LambdaQueryWrapper<GxRecord>()
                .eq(GxRecord::getUsername, name)
                .orderByDesc(GxRecord::getCreateTime).orderByDesc(GxRecord::getId)
                .last("LIMIT " + Math.max(1, Math.min(statLimit, 100))));
        Map<String, List<GxRecord>> byType = records.stream().collect(Collectors.groupingBy(GxRecord::getType));

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("status", st);
        data.put("activeRelics", activeRelics);
        data.put("journey", byType.getOrDefault("历程", List.of()));
        data.put("actions", byType.getOrDefault("行动", List.of()));
        data.put("crises", byType.getOrDefault("危机", List.of()));
        // 本次行动统计
        Map<String, Object> actionStat = new LinkedHashMap<>();
        actionStat.put("actionCount", byType.getOrDefault("行动", List.of()).size());
        actionStat.put("crisisCount", byType.getOrDefault("危机", List.of()).size());
        actionStat.put("journeyCount", byType.getOrDefault("历程", List.of()).size());
        data.put("actionStat", actionStat);
        return data;
    }

    public void updateNote(String username, String note) {
        String name = requireUser(username);
        GxStatus st = requireStatus(name);
        st.setNote(note == null ? "" : note.length() > 500 ? note.substring(0, 500) : note);
        st.setUpdateTime(LocalDateTime.now());
        statusMapper.updateById(st);
    }

    public void updateSettings(String username, Integer sound, Integer distortion) {
        String name = requireUser(username);
        GxStatus st = requireStatus(name);
        if (sound != null) st.setSound(sound == 1 ? 1 : 0);
        if (distortion != null) st.setDistortion(distortion == 1 ? 1 : 0);
        st.setUpdateTime(LocalDateTime.now());
        statusMapper.updateById(st);
    }

    // ==========================================================
    //  供副本引擎复用的公开能力（侵蚀 / 诡币 / 记录 / 诡物 / 平衡）
    // ==========================================================

    /** 当前侵蚀值（自愈建档） */
    public int currentErosion(String username) {
        GxStatus st = requireStatus(requireUser(username));
        return st.getErosion() == null ? 0 : st.getErosion();
    }

    /** 调整侵蚀并同步身体状态，返回调整后的值 */
    public int applyErosion(String username, int delta) {
        GxStatus st = requireStatus(requireUser(username));
        int next = Math.max(0, Math.min(100, (st.getErosion() == null ? 0 : st.getErosion()) + delta));
        saveErosion(st, next);
        return next;
    }

    /** 直接设置侵蚀值（回溯用） */
    public int setErosion(String username, int value) {
        GxStatus st = requireStatus(requireUser(username));
        saveErosion(st, value);
        return st.getErosion();
    }

    /** 调整诡币，返回余额 */
    public int applyCoins(String username, int delta) {
        addCoin(requireUser(username), delta);
        return requireStatus(requireUser(username)).getCoins() == null ? 0
                : requireStatus(requireUser(username)).getCoins();
    }

    /** 消耗一枚意识锚点，成功返回 true */
    public boolean consumeAnchor(String username) {
        GxStatus st = requireStatus(requireUser(username));
        int a = st.getAnchors() == null ? 0 : st.getAnchors();
        if (a <= 0) return false;
        st.setAnchors(a - 1);
        st.setUpdateTime(LocalDateTime.now());
        statusMapper.updateById(st);
        return true;
    }

    /** 全域污染等级 +1（收容失败后世界难度永久提高） */
    public int raiseWorldLevel(String username) {
        GxStatus st = requireStatus(requireUser(username));
        int lv = st.getWorldLevel() == null ? 1 : st.getWorldLevel();
        st.setWorldLevel(lv + 1);
        st.setUpdateTime(LocalDateTime.now());
        statusMapper.updateById(st);
        return st.getWorldLevel();
    }

    /** 公开写记录（副本事件用） */
    public void logRecord(String username, String type, String title, String detail) {
        writeRecord(requireUser(username), type, title, detail);
    }

    /** 破译规则后解锁一份个人卷宗笔记（幂等：同标题不重复） */
    public void unlockRuleCodex(String username, String title, String content, String riskLevel) {
        String name = requireUser(username);
        Long dup = codexMapper.selectCount(new LambdaQueryWrapper<GxCodex>()
                .eq(GxCodex::getOwner, name).eq(GxCodex::getTitle, title));
        if (dup != null && dup > 0) return;
        GxCodex c = new GxCodex();
        c.setCode("PD-" + System.currentTimeMillis());
        c.setTitle(title);
        c.setCategory("诡异");
        c.setRiskLevel(riskLevel == null ? "D" : riskLevel);
        c.setIcon("👁");
        String safe = content == null ? "" : content;
        c.setSummary(safe.length() > 60 ? safe.substring(0, 60) : safe);
        c.setContent("本人在鬼域中亲手破译的杀人规则：\n" + safe + "\n\n（个人笔记可能与官方卷宗有出入，请交叉核对。）");
        c.setTags("破译,副本,个人发现");
        c.setStarred(1);
        c.setArchived(0);
        c.setOwner(name);
        c.setViewCount(0L);
        c.setCreateTime(LocalDateTime.now());
        codexMapper.insert(c);
    }

    /** 副本收容成功：把诡物加入用户仓库 */
    public GxRelic grantRelic(String username, String name, String ability, String element, String rules, String icon) {
        String name2 = requireUser(username);
        GxRelic r = new GxRelic();
        r.setUsername(name2);
        r.setName(name);
        r.setAbility(ability);
        r.setElement(element == null ? "" : element);
        r.setErosionRate(element != null && Set.of("血", "影").contains(element) ? "高" : "中");
        r.setBalance("波动");
        r.setRules(rules);
        r.setIcon(icon);
        r.setState("仓库");
        r.setConflict(0);
        r.setCreateTime(LocalDateTime.now());
        relicMapper.insert(r);
        return r;
    }

    /** 灵异平衡计算：多诡互相制衡降低侵蚀增速，属性冲突则爆发。
     *  返回 state(稳定/波动/临界/失控) 与每回合侵蚀增速。 */
    public Map<String, Object> balanceOf(String username) {
        String name = requireUser(username);
        List<GxRelic> active = relicMapper.selectList(new LambdaQueryWrapper<GxRelic>()
                .eq(GxRelic::getUsername, name).eq(GxRelic::getState, "驾驭"));
        List<GxTamed> tamed = tamedMapper.selectList(new LambdaQueryWrapper<GxTamed>()
                .eq(GxTamed::getUsername, name).eq(GxTamed::getState, "驾驭中"));
        // 元素来源：驾驭中的诡物 + 驾驭中的诡异，统一参与制衡/冲突判定
        List<String> elements = new ArrayList<>();
        active.stream().map(GxRelic::getElement).filter(e -> e != null && !e.isBlank()).forEach(elements::add);
        tamed.stream().map(GxTamed::getElement).filter(e -> e != null && !e.isBlank()).forEach(elements::add);
        int restrain = 0, conflict = 0;
        for (int i = 0; i < elements.size(); i++) {
            for (int j = i + 1; j < elements.size(); j++) {
                String a = elements.get(i), b = elements.get(j);
                if (a.equals(b)) { conflict++; continue; }
                boolean isRestrain = RESTRAIN_PAIRS.stream().anyMatch(p -> p.contains(a) && p.contains(b));
                if (isRestrain) restrain++; else conflict++;
            }
        }
        // 拼图加成：相对属性凑齐一对，额外折算一次制衡（鼓励完善拼图维持平衡）
        @SuppressWarnings("unchecked")
        Map<String, Object> puzzle = puzzleOf(name);
        int puzzleDone = (Integer) puzzle.get("done");
        int restrainTotal = restrain + puzzleDone;
        int base = active.stream().mapToInt(r -> erosionOfRate(r.getErosionRate())).sum()
                + tamed.stream().mapToInt(t -> tamedErosionOfRate(t.getErosionRate())).sum();
        // 王小明手稿：永久增益道具，每回合侵蚀增速 -2（手稿常驻仓库即生效，不消耗）
        long manuscripts = inventoryMapper.selectCount(new LambdaQueryWrapper<GxInventory>()
                .eq(GxInventory::getUsername, name).like(GxInventory::getName, "手稿")
                .gt(GxInventory::getQuantity, 0));
        int manuscriptCut = manuscripts > 0 ? 2 : 0;
        int growth = Math.max(0, base - restrainTotal * 2 + conflict * 3 - manuscriptCut);
        String state;
        if (conflict >= 2 || growth >= 8) state = "失控";
        else if (conflict >= 1 || growth >= 5) state = "临界";
        else if (restrainTotal >= 1 || (active.size() + tamed.size()) >= 2) state = "稳定";
        else state = active.isEmpty() && tamed.isEmpty() ? "稳定" : "波动";
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("state", state);
        m.put("activeCount", active.size() + tamed.size());
        m.put("tamedCount", tamed.size());
        m.put("baseGrowth", base);
        m.put("restrainPairs", restrainTotal);
        m.put("conflictPairs", conflict);
        m.put("puzzleDone", puzzleDone);
        m.put("manuscriptCut", manuscriptCut);
        m.put("growthPerTurn", growth);
        return m;
    }

    /** 每回合（副本行动）按当前灵异平衡施加侵蚀 */
    public int applyBalanceErosion(String username) {
        @SuppressWarnings("unchecked")
        Map<String, Object> b = balanceOf(username);
        int growth = (Integer) b.get("growthPerTurn");
        if (growth <= 0) return 0;
        return applyErosion(username, growth);
    }

    private String requireUser(String username) {
        if (username == null || username.isBlank()) throw new IllegalArgumentException("用户名不能为空");
        return username.trim();
    }
}
