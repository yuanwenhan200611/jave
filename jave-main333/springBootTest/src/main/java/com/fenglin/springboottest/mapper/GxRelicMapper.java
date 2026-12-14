package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxRelic;
import org.apache.ibatis.annotations.Mapper;

/** 持有诡物 表访问 */
@Mapper
public interface GxRelicMapper extends BaseMapper<GxRelic> {
}
