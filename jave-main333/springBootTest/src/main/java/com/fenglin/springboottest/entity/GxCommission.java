package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 委托任务，对应 gx_commission 表。
 */
@Data
@TableName("gx_commission")
public class GxCommission {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 委托名 */
    private String title;
    /** 事发地点 */
    private String location;
    /** 危险等级 */
    private String riskLevel;
    /** 简报 */
    private String briefing;
    /** 侵蚀风险 */
    private String erosionRisk;
    /** 风险备注 */
    private String riskNotes;
    /** 报酬诡币 */
    private Integer rewardCoins;
    /** 卷宗背景 */
    private String dossier;
    /** 1可接/0下架 */
    private Integer status;
    /** 创建时间 */
    private LocalDateTime createTime;
}
