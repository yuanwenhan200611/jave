package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

/**
 * 鬼当铺·所求清单，对应 gx_pawn_wish 表。
 * 玩家提出想要的线索/契机/灵异物品，鬼当铺按价值开出对等难度的任务：
 * 价值越高，任务越难，完成代价与违约反噬越重——只有生死博弈，没有善意。
 */
@Data
@TableName("gx_pawn_wish")
public class GxPawnWish {
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 所求代号 */
    private String code;
    /** 所求之物名称 */
    private String name;
    /** 类别：线索/契机/灵异物品 */
    private String category;
    /** 价值：低/中/高/极高 */
    private String valueLevel;
    /** 图标 */
    private String icon;
    /** 所求描述 */
    private String description;
    /** 对等任务名 */
    private String taskTitle;
    /** 任务内容 */
    private String taskDesc;
    /** 对等任务难度 D/C/B/A/S */
    private String taskRisk;
    /** 索取的诡币 */
    private Integer coinCost;
    /** 完成交易的侵蚀代价 */
    private Integer erosionCost;
    /** 违约反噬侵蚀 */
    private Integer defaultErosion;
    /** 交易所得 */
    private String reward;
    /** 排序 */
    private Integer sort;
}
