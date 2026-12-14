package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxCodex;
import org.apache.ibatis.annotations.Mapper;

/** 档案总表（诡异/诡物/案件/笔记） 表访问 */
@Mapper
public interface GxCodexMapper extends BaseMapper<GxCodex> {
}
