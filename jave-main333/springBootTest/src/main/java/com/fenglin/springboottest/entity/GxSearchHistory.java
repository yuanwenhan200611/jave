package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 搜索历史，对应 gx_search_history 表。
 */
@Data
@TableName("gx_search_history")
public class GxSearchHistory {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 用户 */
    private String username;
    /** 关键词 */
    private String keyword;
    /** 分类 */
    private String category;
    /** 结果数 */
    private Integer resultCount;
    /** 时间 */
    private LocalDateTime createTime;
}
