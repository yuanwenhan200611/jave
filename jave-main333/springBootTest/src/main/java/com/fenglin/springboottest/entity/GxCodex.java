package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 档案总表（诡异/诡物/案件/笔记），对应 gx_codex 表。
 */
@Data
@TableName("gx_codex")
public class GxCodex {
    /** 主键 */
    @TableId(type = IdType.AUTO)
    private Long id;
    /** 档案代号 */
    private String code;
    /** 名称 */
    private String title;
    /** 分类：诡异/诡物/案件/笔记 */
    private String category;
    /** 危险等级 D/C/B/A/S */
    private String riskLevel;
    /** 图标 */
    private String icon;
    /** 简介 */
    private String summary;
    /** 详细内容/规则 */
    private String content;
    /** 标签 */
    private String tags;
    /** 重点 0/1 */
    private Integer starred;
    /** 归档 0/1 */
    private Integer archived;
    /** 归属用户，NULL=全局 */
    private String owner;
    /** 浏览量 */
    private Long viewCount;
    /** 创建时间 */
    private LocalDateTime createTime;
    /** 更新时间 */
    private LocalDateTime updateTime;
}
