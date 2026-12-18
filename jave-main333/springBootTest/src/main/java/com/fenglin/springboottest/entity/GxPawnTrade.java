package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 鬼当铺交易记录，对应 gx_pawn_trade 表。
 * 玩家提出所求后生成的任务单，status: 待履约 / 已完成 / 已违约。
 */
@Data
@TableName("gx_pawn_trade")
public class GxPawnTrade {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String username;
    /** 所求代号 */
    private String wishCode;
    /** 所求之物 */
    private String wishName;
    /** 类别 */
    private String category;
    /** 价值 */
    private String valueLevel;
    /** 图标 */
    private String icon;
    /** 对等任务名 */
    private String taskTitle;
    /** 任务内容 */
    private String taskDesc;
    /** 任务难度 */
    private String taskRisk;
    /** 索取的诡币 */
    private Integer coinCost;
    /** 完成侵蚀代价 */
    private Integer erosionCost;
    /** 违约侵蚀 */
    private Integer defaultErosion;
    /** 交易所得 */
    private String reward;
    /** 待履约/已完成/已违约 */
    private String status;
    private LocalDateTime createTime;
    private LocalDateTime finishTime;
}
