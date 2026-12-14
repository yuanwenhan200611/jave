package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxSearchHistory;
import org.apache.ibatis.annotations.Mapper;

/** 搜索历史 表访问 */
@Mapper
public interface GxSearchHistoryMapper extends BaseMapper<GxSearchHistory> {
}
