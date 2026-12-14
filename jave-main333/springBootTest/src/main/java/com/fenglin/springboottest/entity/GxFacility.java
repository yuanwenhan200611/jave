package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 据点布置，对应 gx_facility 表。
 */
@Data
@TableName("gx_facility")
public class GxFacility {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 设施名 */
    private String name;
    /** 图标 */
    private String icon;
    /** 效果 */
    private String effect;
    /** 降低污染百分点 */
    @TableField("reduce_value") private Integer reduceValue;
    /** 是否已安装 0/1 */
    private Integer installed;
}
