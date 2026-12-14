package com.fenglin.springboottest.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.fenglin.springboottest.entity.*;
import com.fenglin.springboottest.mapper.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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

    /** 仓库容量上限（诡物携带上限） */
    public static final int RELIC_CAPACITY = 5;
    /** 同时可驾驭的诡物上限 */
    public static final int MAX_ACTIVE_RELIC = 1;
    /** 危险等级顺序 */
    private static final List<String> RISK_ORDER = List.of("D", "C", "B", "A", "S");
    /** 档案分类 */
    private static final List<String> CODEX_CATS = List.of("诡异", "诡物", "案件", "笔记");

    private final GxCodexMapper codexMapper;
    private final GxCommissionMapper commissionMapper;
    private final GxUserCommissionMapper userCommissionMapper;
    private final GxRelicMapper relicMapper;
    private final GxSupplyMapper supplyMapper;
    private final GxInventoryMapper inventoryMapper;
    private final GxFacilityMapper facilityMapper;
    private final GxStatusMapper statusMapper;
    private final GxRecordMapper recordMapper;
    private final GxSearchHistoryMapper searchHistoryMapper;

    public GxService(GxCodexMapper codexMapper, GxCommissionMapper commissionMapper,
                     GxUserCommissionMapper userCommissionMapper, GxRelicMapper relicMapper,
                     GxSupplyMapper supplyMapper, GxInventoryMapper inventoryMapper,
                     GxFacilityMapper facilityMapper, GxStatusMapper statusMapper,
                     GxRecordMapper recordMapper, GxSearchHistoryMapper searchHistoryMapper) {
        this.codexMapper = codexMapper;
        this.commissionMapper = commissionMapper;
        this.userCommissionMapper = userCommissionMapper;
        this.relicMapper = relicMapper;
        this.supplyMapper = supplyMapper;
        this.inventoryMapper = inventoryMapper;
        this.facilityMapper = facilityMapper;
        this.statusMapper = statusMapper;
        this.recordMapper = recordMapper;
        this.searchHistoryMapper = searchHistoryMapper;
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

    /** 委托列表（按危险等级筛选），附带我的进行中状态 */
    public Map<String, Object> commissions(String username, String risk) {
        LambdaQueryWrapper<GxCommission> qw = new LambdaQueryWrapper<GxCommission>()
                .eq(GxCommission::getStatus, 1);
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
            ongoing = mine.stream().map(GxUserCommission::getCommissionId).collect(Collectors.toSet());
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("list", list);
        data.put("ongoingIds", ongoing);
        return data;
    }

    /** 危险等级计数 */
    public Map<String, Long> riskCounts() {
        Map<String, Long> counts = new LinkedHashMap<>();
        for (String r : RISK_ORDER) counts.put(r, 0L);
        List<GxCommission> rows = commissionMapper.selectList(
                new LambdaQueryWrapper<GxCommission>().eq(GxCommission::getStatus, 1));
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

    /** 我的委托历史（全部结局） */
    public List<GxUserCommission> commissionHistory(String username) {
        String name = requireUser(username);
        return userCommissionMapper.selectList(new LambdaQueryWrapper<GxUserCommission>()
                .eq(GxUserCommission::getUsername, name)
                .orderByDesc(GxUserCommission::getCreateTime)
                .orderByDesc(GxUserCommission::getId)
                .last("LIMIT 50"));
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

        boolean conflict = active.size() > MAX_ACTIVE_RELIC
                || active.stream().anyMatch(r -> r.getConflict() != null && r.getConflict() == 1);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("active", active);
        data.put("warehouse", warehouse);
        data.put("capacity", RELIC_CAPACITY);
        data.put("used", warehouse.size());
        data.put("full", warehouse.size() >= RELIC_CAPACITY);
        data.put("conflict", conflict);
        return data;
    }

    /** 驾驭切换：把目标设为驾驭，其余驾驭退回封存；仓库满时不可从仓库取 */
    @Transactional
    public Map<String, Object> switchRelic(String username, Long relicId) {
        String name = requireUser(username);
        GxRelic target = relicMapper.selectById(relicId);
        if (target == null || !name.equals(target.getUsername())) throw new IllegalArgumentException("诡物不存在");
        if ("驾驭".equals(target.getState())) throw new IllegalArgumentException("此诡物已在驾驭中");

        // 若来自仓库，检查容量（仓库数量不因取出变化的场景忽略；驾驭后仓库少一件）
        // 驾驭目标：其余驾驭 -> 封存
        List<GxRelic> active = relicMapper.selectList(new LambdaQueryWrapper<GxRelic>()
                .eq(GxRelic::getUsername, name).eq(GxRelic::getState, "驾驭"));
        for (GxRelic r : active) {
            r.setState("封存");
            relicMapper.updateById(r);
        }
        target.setState("驾驭");
        relicMapper.updateById(target);

        // 驾驭侵蚀增速高的诡物会增加侵蚀
        GxStatus st = requireStatus(name);
        int add = erosionOfRate(target.getErosionRate());
        if (add > 0) saveErosion(st, (st.getErosion() == null ? 0 : st.getErosion()) + add);
        writeRecord(name, "行动", "切换驾驭：" + target.getName(), "侵蚀增速 " + target.getErosionRate());

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("state", "驾驭");
        data.put("erosionAdd", add);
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

    /** 据点休息：小幅压制侵蚀（无法根除，最低保留 3） */
    @Transactional
    public Map<String, Object> rest(String username) {
        String name = requireUser(username);
        GxStatus st = requireStatus(name);
        int cur = st.getErosion() == null ? 0 : st.getErosion();
        if (cur <= 3) throw new IllegalArgumentException("侵蚀已处于极低水平，无需休息");
        saveErosion(st, Math.max(3, cur - 6));
        writeRecord(name, "行动", "据点休息", "侵蚀 " + cur + "% → " + st.getErosion() + "%（鬼化无法根除）");
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("erosion", st.getErosion());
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

    private String requireUser(String username) {
        if (username == null || username.isBlank()) throw new IllegalArgumentException("用户名不能为空");
        return username.trim();
    }
}
