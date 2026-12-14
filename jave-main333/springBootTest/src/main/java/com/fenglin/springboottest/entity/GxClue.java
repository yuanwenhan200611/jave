package com.fenglin.springboottest.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 副本线索：玩家在鬼域中收集的纸条/录音/痕迹，对应 gx_clue 表。
 */
@Data
@TableName("gx_clue")
public class GxClue {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String username;
    private Long instanceId;
    /** 场景内线索编号 */
    private String code;
    /** 纸条 / 录音 / 痕迹 / 物件 */
    private String kind;
    private String title;
    private String content;
    /** 是否指向真实规则的关键线索 */
    private Integer keyClue;
    private LocalDateTime createTime;
}
