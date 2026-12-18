package com.fenglin.springboottest.controller;

import com.fenglin.springboottest.common.Result;
import com.fenglin.springboottest.entity.GxInstance;
import com.fenglin.springboottest.service.GxDomainService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 《诡异复苏》副本引擎接口，挂载 /api/gx/domain/**。
 *
 *   POST /api/gx/domain/enter       进入鬼域（commissionId）
 *   GET  /api/gx/domain/view        读取副本视图（instanceId）
 *   POST /api/gx/domain/move        移动到相邻场景（instanceId, toScene）
 *   POST /api/gx/domain/search      在当前场景搜证
 *   POST /api/gx/domain/deduce      推理杀人规则（choice 选项下标）
 *   POST /api/gx/domain/rewind      意识锚点回溯
 *   POST /api/gx/domain/trade       隐藏诡异交易
 *   POST /api/gx/domain/contain     收容诡物（需先破译）
 *   POST /api/gx/domain/tame        驾驭本源诡异（需先破译，可用驭鬼辅助道具）
 *   POST /api/gx/domain/evacuate    安全撤离
 *   POST /api/gx/domain/surrender   主动触犯规则（死亡判定）
 *   GET  /api/gx/domain/history     我的副本履历
 */
@RestController
@RequestMapping("/api/gx/domain")
public class GxDomainController {

    private final GxDomainService service;

    public GxDomainController(GxDomainService service) {
        this.service = service;
    }

    @PostMapping("/enter")
    public Result<Map<String, Object>> enter(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.enter(str(body.get("username")), longVal(body.get("commissionId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @GetMapping("/view")
    public Result<Map<String, Object>> view(@RequestParam String username,
                                            @RequestParam Long instanceId) {
        try {
            return Result.ok(service.view(instanceId, null));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/move")
    public Result<Map<String, Object>> move(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.move(str(body.get("username")), longVal(body.get("instanceId")),
                    str(body.get("toScene"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/search")
    public Result<Map<String, Object>> search(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.search(str(body.get("username")), longVal(body.get("instanceId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/deduce")
    public Result<Map<String, Object>> deduce(@RequestBody Map<String, Object> body) {
        try {
            int choice = body.get("choice") == null ? -1 : Integer.parseInt(String.valueOf(body.get("choice")));
            return Result.ok(service.deduce(str(body.get("username")), longVal(body.get("instanceId")), choice));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/rewind")
    public Result<Map<String, Object>> rewind(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.rewind(str(body.get("username")), longVal(body.get("instanceId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/trade")
    public Result<Map<String, Object>> trade(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.trade(str(body.get("username")), longVal(body.get("instanceId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/contain")
    public Result<Map<String, Object>> contain(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.contain(str(body.get("username")), longVal(body.get("instanceId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/tame")
    public Result<Map<String, Object>> tame(@RequestBody Map<String, Object> body) {
        try {
            Object raw = body.get("assistIds");
            java.util.List<Long> assistIds = new java.util.ArrayList<>();
            if (raw instanceof java.util.List) {
                for (Object o : (java.util.List<?>) raw) {
                    try { assistIds.add(Long.valueOf(String.valueOf(o))); } catch (NumberFormatException ignored) { }
                }
            }
            return Result.ok(service.tame(str(body.get("username")),
                    longVal(body.get("instanceId")), assistIds));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/evacuate")
    public Result<Map<String, Object>> evacuate(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.evacuate(str(body.get("username")), longVal(body.get("instanceId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @PostMapping("/surrender")
    public Result<Map<String, Object>> surrender(@RequestBody Map<String, Object> body) {
        try {
            return Result.ok(service.surrenderToRule(str(body.get("username")), longVal(body.get("instanceId"))));
        } catch (IllegalArgumentException e) {
            return Result.error(e.getMessage());
        }
    }

    @GetMapping("/history")
    public Result<List<GxInstance>> history(@RequestParam String username) {
        return Result.ok(service.history(username));
    }

    private String str(Object v) { return v == null ? null : String.valueOf(v); }

    private Long longVal(Object v) {
        if (v == null) return null;
        try { return Long.parseLong(String.valueOf(v)); }
        catch (NumberFormatException e) { throw new IllegalArgumentException("id 不合法"); }
    }
}
