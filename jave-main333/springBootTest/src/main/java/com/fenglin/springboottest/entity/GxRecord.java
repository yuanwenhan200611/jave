package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 个人记录，对应 gx_record 表。
 */
@Data
@TableName("gx_record")
public class GxRecord {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 历程/行动/危机 */
    private String type;
    /** 标题 */
    private String title;
    /** 详情 */
    private String detail;
    /** 时间 */
    private LocalDateTime createTime;
}
