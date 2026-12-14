package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 我的仓库物资，对应 gx_inventory 表。
 */
@Data
@TableName("gx_inventory")
public class GxInventory {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 物资id */
    private Long supplyId;
    /** 物资名 */
    private String name;
    /** 分类 */
    private String category;
    /** 图标 */
    private String icon;
    /** 数量 */
    private Integer quantity;
}
