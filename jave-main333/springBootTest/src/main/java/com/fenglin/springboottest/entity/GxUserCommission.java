package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 我的委托记录，对应 gx_user_commission 表。
 */
@Data
@TableName("gx_user_commission")
public class GxUserCommission {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 委托id */
    private Long commissionId;
    /** 委托名 */
    private String title;
    /** 地点 */
    private String location;
    /** 危险等级 */
    private String riskLevel;
    /** 结局：进行中/收容成功/撤离/沦陷 */
    private String outcome;
    /** 接取时间 */
    private LocalDateTime createTime;
    /** 结束时间 */
    private LocalDateTime finishTime;
}
