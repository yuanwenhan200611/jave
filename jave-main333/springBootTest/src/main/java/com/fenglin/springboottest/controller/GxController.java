package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.entity.*;
import com.fenglin.springboottest.service.GxService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 《诡异复苏》六大主页 REST 接口，统一挂载 /api/gx 下。
 *
 *   搜索页  GET  /api/gx/search              档案检索（keyword/category/sort）
 *           GET  /api/gx/search/categories   分类计数
 *           GET  /api/gx/search/history      搜索历史
 *           DELETE /api/gx/search/history    清除历史（?id= 可单条）
 *           GET  /api/gx/codex/{id}          档案详情
 *   任务页  GET  /api/gx/commissions         委托列表（risk 筛选）
 *           GET  /api/gx/commission/risk-counts 危险等级计数
 *           GET  /api/gx/commission/{id}     卷宗详情
 *           POST /api/gx/commission/accept   接取
 *           POST /api/gx/commission/finish   完成/放弃（outcome）
 *           GET  /api/gx/commission/history  我的委托历史
 *   诡物页  GET  /api/gx/relics              我的诡物（驾驭/仓库）
 *           POST /api/gx/relic/switch        切换驾驭
 *           POST /api/gx/relic/store         封存/入库
 *           GET  /api/gx/relic/{id}          规则详情
 *   档案页  GET  /api/gx/archives            档案列表（category/flag）
 *           POST /api/gx/archive/note        新增笔记
 *           POST /api/gx/archive/mark        重点/归档标记
 *   据点页  GET  /api/gx/base                物资/仓库/设施/污染
 *           POST /api/gx/base/buy            购买物资
 *           POST /api/gx/base/facility       安装/拆除设施
 *           POST /api/gx/base/rest           休息压制侵蚀
 *           POST /api/gx/base/use            使用仓库物资
 *   状态页  GET  /api/gx/status              侵蚀/身体/锚点/记录/统计
 *           POST /api/gx/status/note         更新备注
 *           POST /api/gx/status/settings     音效/画面失真设置
 *   探索页  GET  /api/gx/realms              三分区鬼域目录+鬼当铺所求+我的交易
 *           POST /api/gx/pawn/request        提出所求（生成对等任务单）
 *           POST /api/gx/pawn/settle         履约/违约结算
 */
@RestController
@RequestMapping("/api/gx")
public class GxController {

    private final GxService gxService;

    public GxController(GxService gxService) {
        this.gxService = gxService;
    }

    // ========== 搜索页 ==========
    @GetMapping("/search")
    public Result<Map<String, Object>> search(@RequestParam(required = false) String username,
                                              @RequestParam(required = false) String keyword,
                                              @RequestParam(required = false) String category,
                                              @RequestParam(required = false) String sort) {
        return Result.ok(gxService.search(username, keyword, category, sort));
    }

    @GetMapping("/search/categories")
    public Result<Map<String, Long>> searchCategories(@RequestParam(required = false) String username) {
        return Result.ok(gxService.categoryCounts(username));
    }

    @GetMapping("/search/history")
    public Result<List<GxSearchHistory>> searchHistory(@RequestParam String username,
                                                       @RequestParam(required = false, defaultValue = "20") int limit) {
        return Result.ok(gxService.searchHistory(username, limit));
    }

    @DeleteMapping("/search/history")
    public Result<Void> clearHistory(@RequestParam String username,
                                     @RequestParam(required = false) Long id) {
        gxService.clearSearchHistory(username, id);
        return Result.ok();
    }

    @GetMapping("/codex/{id}")
    public Result<GxCodex> codexDetail(@PathVariable Long id) {
        try {
            return Result.ok(gxService.codexDetail(id));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    // ========== 任务页 ==========
    @GetMapping("/commissions")
    public Result<Map<String, Object>> commissions(@RequestParam(required = false) String username,
                                                   @RequestParam(required = false) String risk) {
        return Result.ok(gxService.commissions(username, risk));
    }

    @GetMapping("/commission/risk-counts")
    public Result<Map<String, Long>> riskCounts() {
        return Result.ok(gxService.riskCounts());
    }

    @GetMapping("/commission/{id}")
    public Result<GxCommission> commissionDetail(@PathVariable Long id) {
        try {
            return Result.ok(gxService.commissionDetail(id));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/commission/accept")
    public Result<Map<String, Object>> acceptCommission(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.acceptCommission(str(body.get("username")), longVal(body.get("commissionId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/commission/finish")
    public Result<Map<String, Object>> finishCommission(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.finishCommission(str(body.get("username")),
                    longVal(body.get("commissionId")), str(body.get("outcome"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @GetMapping("/commission/history")
    public Result<List<GxUserCommission>> commissionHistory(@RequestParam String username) {
        return Result.ok(gxService.commissionHistory(username));
    }

    // ========== 诡物页 ==========
    @GetMapping("/relics")
    public Result<Map<String, Object>> relics(@RequestParam String username) {
        return Result.ok(gxService.relics(username));
    }

    @PostMapping("/relic/switch")
    public Result<Map<String, Object>> switchRelic(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.switchRelic(str(body.get("username")), longVal(body.get("relicId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/relic/store")
    public Result<Map<String, Object>> storeRelic(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.storeRelic(str(body.get("username")),
                    longVal(body.get("relicId")), str(body.get("state"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @GetMapping("/relic/{id}")
    public Result<GxRelic> relicDetail(@RequestParam String username, @PathVariable Long id) {
        try {
            return Result.ok(gxService.relicDetail(username, id));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    // ========== 驭诡页 ==========
    @GetMapping("/tamed")
    public Result<Map<String, Object>> tamed(@RequestParam String username) {
        return Result.ok(gxService.tamedList(username));
    }

    @GetMapping("/tamed/puzzle")
    public Result<Map<String, Object>> puzzle(@RequestParam String username) {
        return Result.ok(gxService.puzzleOf(username));
    }

    @PostMapping("/tamed/seal")
    public Result<Map<String, Object>> sealGhost(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.sealGhost(str(body.get("username")),
                    longVal(body.get("tamedId")), str(body.get("state"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/tamed/exert")
    public Result<Map<String, Object>> exertGhost(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.exertGhost(str(body.get("username")), longVal(body.get("tamedId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    // ========== 档案页 ==========
    @GetMapping("/archives")
    public Result<Map<String, Object>> archives(@RequestParam String username,
                                                @RequestParam(required = false) String category,
                                                @RequestParam(required = false) String flag) {
        return Result.ok(gxService.archives(username, category, flag));
    }

    @PostMapping("/archive/note")
    public Result<GxCodex> addNote(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.addNote(str(body.get("username")), str(body.get("title")),
                    str(body.get("content")), str(body.get("tags")), str(body.get("riskLevel"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/archive/mark")
    public Result<Void> markCodex(@RequestBody Map<String, Object> body) {
        try {
            Integer value = body.get("value") == null ? 1 : Integer.parseInt(String.valueOf(body.get("value")));
            gxService.markCodex(str(body.get("username")), longVal(body.get("id")),
                    str(body.get("field")), value);
            return Result.ok();
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    // ========== 据点页 ==========
    @GetMapping("/base")
    public Result<Map<String, Object>> base(@RequestParam String username) {
        return Result.ok(gxService.base(username));
    }

    @PostMapping("/base/buy")
    public Result<Map<String, Object>> buySupply(@RequestBody Map<String, Object> body) {
        try {
            int qty = body.get("qty") == null ? 1 : Integer.parseInt(String.valueOf(body.get("qty")));
            return Result.ok(gxService.buySupply(str(body.get("username")), longVal(body.get("supplyId")), qty));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/base/facility")
    public Result<Map<String, Object>> toggleFacility(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.toggleFacility(str(body.get("username")), longVal(body.get("facilityId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/base/rest")
    public Result<Map<String, Object>> rest(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.rest(str(body.get("username"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/base/use")
    public Result<Map<String, Object>> useSupply(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.useSupply(str(body.get("username")), longVal(body.get("inventoryId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    // ========== 状态页 ==========
    @GetMapping("/status")
    public Result<Map<String, Object>> status(@RequestParam String username,
                                              @RequestParam(required = false, defaultValue = "20") int limit) {
        return Result.ok(gxService.status(username, limit));
    }

    @PostMapping("/status/note")
    public Result<Void> updateNote(@RequestBody Map<String, Object> body) {
        gxService.updateNote(str(body.get("username")), str(body.get("note")));
        return Result.ok();
    }

    @PostMapping("/status/settings")
    public Result<Void> updateSettings(@RequestBody Map<String, Object> body) {
        Integer sound = body.get("sound") == null ? null : Integer.parseInt(String.valueOf(body.get("sound")));
        Integer distortion = body.get("distortion") == null ? null : Integer.parseInt(String.valueOf(body.get("distortion")));
        gxService.updateSettings(str(body.get("username")), sound, distortion);
        return Result.ok();
    }

    // ========== 探索页 ==========
    @GetMapping("/realms")
    public Result<Map<String, Object>> realms(@RequestParam String username) {
        return Result.ok(gxService.realmsOverview(username));
    }

    @PostMapping("/pawn/request")
    public Result<Map<String, Object>> pawnRequest(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(gxService.pawnRequest(str(body.get("username")), str(body.get("wishCode"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/pawn/settle")
    public Result<Map<String, Object>> pawnSettle(@RequestBody Map<String, Object> body) {
        try {
            Long tradeId = body.get("tradeId") == null ? null : Long.valueOf(String.valueOf(body.get("tradeId")));
            boolean complete = Boolean.parseBoolean(String.valueOf(body.get("complete")));
            return Result.ok(gxService.pawnSettle(str(body.get("username")), tradeId, complete));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    // ========== 工具 ==========
    private String str(Object v) {
        return v == null ? null : String.valueOf(v);
    }

    private Long longVal(Object v) {
        if (v == null) return null;
        try {
            return Long.parseLong(String.valueOf(v));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("id 不合法");
        }
    }
}
