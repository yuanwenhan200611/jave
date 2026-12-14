package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 物资目录，对应 gx_supply 表。
 */
@Data
@TableName("gx_supply")
public class GxSupply {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 物资名 */
    private String name;
    /** 分类 */
    private String category;
    /** 单价 */
    private Integer price;
    /** 效果 */
    private String effect;
    /** 图标 */
    private String icon;
    /** 库存 */
    private Integer stock;
}
