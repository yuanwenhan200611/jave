package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 已驾驭的诡异，对应 gx_tamed 表。
 *
 * 与 GxRelic(诡物) 的区别：诡物是封存后的"物"，诡异是被驾驭的"活鬼"——
 * 驾驭风险极高，动用力量会持续加速侵蚀，需用相对属性的诡异凑齐拼图维持平衡。
 */
@Data
@TableName("gx_tamed")
public class GxTamed {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 来源鬼域 key */
    private String ghostKey;
    /** 诡异名 */
    private String name;
    /** 灵异属性：火/影/时/梦/血/雾（用于相对属性拼图制衡） */
    private String element;
    /** 危险等级 */
    private String riskLevel;
    /** 主动能力 */
    private String ability;
    /** 被动特性 */
    private String passive;
    /** 使用禁忌/代价 */
    private String taboo;
    /** 图标 */
    private String icon;
    /** 驾驭中 / 封存 */
    private String state;
    /** 力量使用次数 */
    private Integer useCount;
    /** 力量熟练度 */
    private Integer powerLevel;
    /** 侵蚀增速：极低/低/中/高/极高（随使用次数升级） */
    private String erosionRate;
    /** 获得时间 */
    private LocalDateTime createTime;
}
