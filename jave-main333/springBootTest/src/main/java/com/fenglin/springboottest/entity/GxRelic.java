package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 持有诡物，对应 gx_relic 表。
 */
@Data
@TableName("gx_relic")
public class GxRelic {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 诡物名 */
    private String name;
    /** 能力 */
    private String ability;
    /** 侵蚀增速 */
    private String erosionRate;
    /** 灵异平衡状态 */
    private String balance;
    /** 规则详情 */
    private String rules;
    /** 图标 */
    private String icon;
    /** 驾驭/封存/仓库 */
    private String state;
    /** 冲突 0/1 */
    private Integer conflict;
    /** 灵异属性：影/时/火/血/雾/梦（用于多诡制衡） */
    private String element;
    /** 获得时间 */
    private LocalDateTime createTime;
}
