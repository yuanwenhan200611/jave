package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 个人状态，对应 gx_status 表。
 */
@Data
@TableName("gx_status")
public class GxStatus {
    /** 用户(主键) */
    @TableId(type = IdType.INPUT)
    private String username;
    /** 侵蚀进度 0-100 */
    private Integer erosion;
    /** 身体状态 */
    private String bodyState;
    /** 意识锚点 */
    private Integer anchors;
    /** 诡币余额 */
    private Integer coins;
    /** 个人备注 */
    private String note;
    /** 音效设置 */
    private Integer sound;
    /** 画面失真设置 */
    private Integer distortion;
    /** 上次有效据点休息时间，用于 10 分钟冷却 */
    private LocalDateTime lastRestTime;
    /** 全域污染等级：收容失败永久提高，世界难度递增 */
    private Integer worldLevel;
    /** 更新时间 */
    private LocalDateTime updateTime;
}
