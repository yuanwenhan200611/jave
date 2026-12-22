package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 探索鬼域，对应 gx_realm 表。
 *
 * 三个分区：explore 可探索（低阶诡异、破解规则契约收服、风险较低）、
 *          pawn 中立特殊（鬼当铺，只做交易，不进入副本）、
 *          taboo 禁忌高危（不建议进入、风险极高、高额回报）。
 * explore/taboo 关联 commission_id，可进入既有副本引擎。
 */
@Data
@TableName("gx_realm")
public class GxRealm {
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 鬼域代号 */
    private String code;
    /** 鬼域名称 */
    private String name;
    /** 分区：explore/pawn/taboo */
    private String zone;
    /** 危险等级 D/C/B/A/S（鬼当铺为"特"） */
    private String riskLevel;
    /** 图标 */
    private String icon;
    /** 坐标/地点 */
    private String location;
    /** 游荡诡异描述 */
    private String ghostDesc;
    /** 诡异规模 */
    private String ghostCount;
    /** 鬼域简介 */
    private String intro;
    /** 杀人规则提示 */
    private String ruleHint;
    /** 契约收服说明 */
    private String contractHint;
    /** 回报说明 */
    private String rewardDesc;
    /** 别名 / 俗称 */
    private String alias;
    /** 类别（如：民俗类 · 废弃纺织仓库） */
    private String category;
    /** 已登记生还率（禁忌区展示，如 0.3%） */
    private String survivalRate;
    /** 高额回报条目，用 | 分隔（禁忌区展示） */
    private String rewards;
    /** 危险度 0-100（进度条） */
    private Integer danger;
    /** 关联委托 id（进入副本用） */
    private Long commissionId;
    /** 排序 */
    private Integer sort;
    /** 1 开放 / 0 关闭 */
    private Integer status;
    private LocalDateTime createTime;
}
