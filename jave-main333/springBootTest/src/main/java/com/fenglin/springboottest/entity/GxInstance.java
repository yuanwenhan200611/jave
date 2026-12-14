package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 副本实例：进入鬼域的一次探索，对应 gx_instance 表。
 */
@Data
@TableName("gx_instance")
public class GxInstance {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String username;
    private Long commissionId;
    private String title;
    private String location;
    private String riskLevel;
    /** 场景模板 key */
    private String domainKey;
    /** 进行中 / 安全撤离 / 收容成功 / 收容失败 / 全域沦陷 */
    private String status;
    /** 场景探索状态 JSON */
    private String sceneState;
    /** 本局真实杀人规则 */
    private String trueRule;
    /** 鬼域扩张等级 1-5 */
    private Integer domainLevel;
    /** 已消耗行动回合 */
    private Integer timer;
    /** 本局侵蚀增量 */
    private Integer erosionGain;
    /** 结局说明 */
    private String outcomeNote;
    private LocalDateTime createTime;
    private LocalDateTime finishTime;
}
